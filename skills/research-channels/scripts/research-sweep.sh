#!/usr/bin/env bash
# research-sweep.sh — 调研一键兜底编排器（本地 / Git 历史 / 网络 / 本地语料 四层）
#
# What: 给定关键词，依次执行四层检索，输出统一 TSV（layer/kind/locator/title/ts），
#       并为每层写一行 META（命令 + rc + 耗时 + 命中数）。空结果同样留 META 证据。
# Why:  事故形态=目标文件当前被删除后，以"文件不存在"为由中止调研。现有 L1-L5 只覆盖
#       当前文件系统，无历史层；本工具把三层编排成一次可复现调用，产物可直接喂
#       check-availability-claims(A9) / check-research-footing(F4/F5/F6)。
# 边界: 发现层兜底，不替代 L4 语义阅读；命中≠结论；网络未配置必须显式 unconfigured，禁假称已查。
#
# Usage:
#   research-sweep.sh --keywords "a,b" [--root DIR] [--path P] [--corpus DIR]...
#     [--network auto|off|CMD] [--limit 20] [--timeout 30] [--plan-dir DIR]
#     [--emit-planctl] [--json FILE] [--out FILE] [--brief] [--dry-run]
#   --brief: stdout 只打四层摘要+top3+verdict（≤10 行），全量另存 --out；
#            子代理执行形态专用（主进程只回收简报，避免大输出占用主上下文）。
# Exit: 0=完成（含空结果）；1=某层环境失败但已降级；2=用法错误
# 依赖: bash + coreutils；git（历史层，缺失则降级）；rg 可选（缺失回退 grep）
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

die() { printf '[sweep] ERROR: %s\n' "$*" >&2; exit 2; }
now_iso() { date -u +%Y-%m-%dT%H:%M:%SZ; }
# 毫秒时钟（GNU date 支持 %3N；否则回退到秒*1000，保证单位仍是 ms）
now_ms() { date +%s%3N 2>/dev/null || echo $(( $(date +%s) * 1000 )); }

KWS_RAW=""; ROOT=""; PATH_ARG=""; NETWORK="auto"; LIMIT=20; TIMEOUT=30
PLAN_DIR=""; EMIT=0; JSON_OUT=""; OUT_FILE=""; BRIEF=0; DRY=0
CORPUS_DIRS=()

while [ $# -gt 0 ]; do
  case "$1" in
    --keywords) KWS_RAW="${2:-}"; shift 2 ;;
    --root)     ROOT="${2:-}"; shift 2 ;;
    --path)     PATH_ARG="${2:-}"; shift 2 ;;
    --corpus)   CORPUS_DIRS+=("${2:-}"); shift 2 ;;
    --network)  NETWORK="${2:-}"; shift 2 ;;
    --limit)    LIMIT="${2:-}"; shift 2 ;;
    --timeout)  TIMEOUT="${2:-}"; shift 2 ;;
    --plan-dir) PLAN_DIR="${2:-}"; shift 2 ;;
    --emit-planctl) EMIT=1; shift ;;
    --json)     JSON_OUT="${2:-}"; shift 2 ;;
    --out)      OUT_FILE="${2:-}"; shift 2 ;;
    --brief)    BRIEF=1; shift ;;
    --dry-run)  DRY=1; shift ;;
    -h|--help)  sed -n '2,23p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) die "未知参数: $1" ;;
  esac
done

[ -n "$KWS_RAW" ] || die "缺少 --keywords \"a,b\""
[ -n "$ROOT" ] || ROOT="$PWD"
[ -d "$ROOT" ] || die "--root 不是目录: $ROOT"
case "$LIMIT" in ''|*[!0-9]*) die "--limit 须为正整数" ;; esac
case "$TIMEOUT" in ''|*[!0-9]*) die "--timeout 须为正整数" ;; esac

IFS=',' read -r -a KWS <<< "$KWS_RAW"
# 去首尾空白（"a, b" 这类写法常见；空白关键词会让 grep 变昂贵且零意义）
for _i in "${!KWS[@]}"; do
  KWS[_i]="$(printf '%s' "${KWS[_i]}" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
done
# 丢弃空关键词（"a,,b" 形态）
_tmp_kws=(); for _k in "${KWS[@]}"; do [ -n "$_k" ] && _tmp_kws+=("$_k"); done
KWS=("${_tmp_kws[@]}")
[ "${#KWS[@]}" -gt 0 ] || die "--keywords 为空"

LAYER_FAIL=0
TMP_TSV="$(mktemp "${TMPDIR:-/tmp}/sweep.XXXXXX")"
META_TSV="$(mktemp "${TMPDIR:-/tmp}/sweepmeta.XXXXXX")"
trap 'rm -f "$TMP_TSV" "$META_TSV"' EXIT

emit_row() { printf '%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" "$(now_iso)" >> "$TMP_TSV"; }
emit_meta() { printf 'META\t%s\t%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" "$5" "${6:-0}" >> "$META_TSV"; }
clip() { printf '%s' "$1" | cut -c1-160 | tr -d '\r\n\t'; }

# ─── L-local：当前文件系统 ───────────────────────────────────────────────
sweep_local() {
  local t0 hits=0 bytes=0 k out loc rem ln txt tool
  t0=$(now_ms)
  tool="grep"
  command -v rg >/dev/null 2>&1 && tool="rg"
  for k in "${KWS[@]}"; do
    if [ "$tool" = "rg" ]; then
      out="$(rg -n --no-heading --fixed-strings --max-count "$LIMIT" \
        -g '!.git' -g '!node_modules' -g '!tmp' -g '!.zcode' -g '!*.log' \
        -- "$k" "$ROOT" 2>/dev/null | head -n "$LIMIT")"
    else
      out="$(grep -rnI --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=tmp \
        --exclude-dir=.zcode --fixed-strings -m "$LIMIT" -- "$k" "$ROOT" 2>/dev/null | head -n "$LIMIT")"
    fi
    while IFS= read -r ln; do
      [ -n "$ln" ] || continue
      loc="${ln%%:*}"; rem="${ln#*:}"; rem="${rem%%:*}"; txt="${ln#*:*:}"
      hits=$((hits+1)); bytes=$((bytes+${#txt}))
      emit_row local match "${loc}:${rem}" "[$k] $(clip "$txt")"
    done <<< "$out"
  done
  LOCAL_HITS=$hits; LOCAL_BYTES=$bytes; LOCAL_MS=$(( $(now_ms) - t0 ))
  emit_meta local "$tool -n -F <keywords> $ROOT" 0 "$LOCAL_MS" "$hits" "$bytes"
}

# ─── L-history：Git 历史（含删除面与 pickaxe）───────────────────────────
sweep_history() {
  local t0 hits=0 bytes=0 k sha ln subj
  t0=$(now_ms)
  if ! git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
    HISTORY_HITS=0; HISTORY_BYTES=0; HISTORY_MS=$(( $(now_ms) - t0 ))
    emit_meta history "git-unavailable" 1 "$HISTORY_MS" 0 0
    printf '[sweep] WARN history:git-unavailable — %s 不是 git 工作树，历史层未执行\n' "$ROOT" >&2
    LAYER_FAIL=1; return 0
  fi
  for k in "${KWS[@]}"; do
    # 提交信息面
    while IFS= read -r ln; do
      [ -n "$ln" ] || continue
      sha="${ln%% *}"; subj="${ln#* }"; hits=$((hits+1)); bytes=$((bytes+${#ln}))
      emit_row history commit "$sha" "[$k] $(clip "$subj")"
    done < <(git -C "$ROOT" log --all --full-history --oneline --grep="$k" -n "$LIMIT" 2>/dev/null)
    # pickaxe：内容引入/删除点
    while IFS= read -r ln; do
      [ -n "$ln" ] || continue
      sha="${ln%% *}"; subj="${ln#* }"; hits=$((hits+1)); bytes=$((bytes+${#ln}))
      emit_row history pickaxe "$sha" "[$k] $(clip "$subj")"
    done < <(git -C "$ROOT" log --all -S"$k" --oneline -n "$LIMIT" 2>/dev/null)
    # 删除面：只扫一次（放在关键词循环内会重复 emit）；文件名命中任一关键词即取证
  done
  local decln dsha kk hit
  while IFS= read -r decln; do
    case "$decln" in
      D:*) dsha="${decln#D:}" ;;
      "") : ;;
      *) hit=""
         for kk in "${KWS[@]}"; do
           case "$(basename "$decln")" in *"$kk"*) hit="$kk"; break ;; esac
         done
         [ -n "$hit" ] && { hits=$((hits+1)); bytes=$((bytes+${#decln})); emit_row history deleted "$dsha:$decln" "[$hit] $(clip "$decln")"; } ;;
    esac
  done < <(git -C "$ROOT" log --all --diff-filter=D --name-only --format='D:%h' -n 200 2>/dev/null)
  # 指定路径：路径当前缺失时，历史取证（并调用专用 probe 落结构化证据，若在位）
  if [ -n "$PATH_ARG" ]; then
    while IFS= read -r ln; do
      [ -n "$ln" ] || continue
      sha="${ln%% *}"; subj="${ln#* }"; hits=$((hits+1)); bytes=$((bytes+${#ln}))
      emit_row history path "$sha:$PATH_ARG" "[path] $(clip "$subj")"
    done < <(git -C "$ROOT" log --all --full-history --oneline -n "$LIMIT" -- "$PATH_ARG" 2>/dev/null)
    if [ ! -e "$ROOT/$PATH_ARG" ] && [ ! -e "$PATH_ARG" ]; then
      local probe="$SCRIPT_DIR/../../task-planner/scripts/git-history-probe.sh"
      if [ -x "$probe" ] && [ "$DRY" -eq 0 ] && [ -n "$PLAN_DIR" ]; then
        pout="$(bash "$probe" --path "$PATH_ARG" --repo "$ROOT" --plan-dir "$PLAN_DIR" 2>&1)"; prc=$?
        pstate="$(printf '%s' "$pout" | sed -n 's/.*state=\([A-Z]*\).*/\1/p' | head -1)"
        case "$prc" in
          0) emit_row history probe "$PATH_ARG" "probe=${pstate:-REACHABLE}" ;;
          1) emit_row history probe "$PATH_ARG" "probe=WRITE_FAIL"; LAYER_FAIL=1 ;;
          *) emit_row history probe "$PATH_ARG" "probe=ERROR(rc=$prc)"; LAYER_FAIL=1 ;;
        esac
      elif [ "$DRY" -eq 1 ]; then
        printf '[sweep] DRY would run: git-history-probe.sh --path %s --repo %s --plan-dir %s\n' "$PATH_ARG" "$ROOT" "$PLAN_DIR" >&2
      fi
    fi
  fi
  HISTORY_HITS=$hits; HISTORY_BYTES=$bytes; HISTORY_MS=$(( $(now_ms) - t0 ))
  emit_meta history "git log --all --full-history|--diff-filter=D|-S<kw>" 0 "$HISTORY_MS" "$hits" "$bytes"
}

# ─── L-network：外部检索（命令可插拔，不硬编码搜索引擎）─────────────────
sweep_network() {
  local t0 cmd out rc hits=0 bytes=0 k
  t0=$(now_ms)
  case "$NETWORK" in
    off) NETWORK_HITS=0; NETWORK_BYTES=0; NETWORK_MS=0; emit_meta network "skipped(--network off)" 0 0 0 0; return 0 ;;
    auto) cmd="${RESEARCH_NET_CMD:-}"
          if [ -z "$cmd" ] && [ -f "$ROOT/.research-sources.tsv" ]; then
            cmd="$(awk -F'\t' '$1=="net_cmd"{print $2; exit}' "$ROOT/.research-sources.tsv" 2>/dev/null)"
            [ -n "$cmd" ] && printf '[sweep] WARN network:net_cmd 来自项目配置 %s（等同执行本地脚本，属受信配置）\n' "$ROOT/.research-sources.tsv" >&2
          fi ;;
    *) cmd="$NETWORK" ;;
  esac
  if [ -z "$cmd" ]; then
    NETWORK_HITS=0; NETWORK_BYTES=0; NETWORK_MS=$(( $(now_ms) - t0 ))
    emit_meta network "unconfigured" 0 "$NETWORK_MS" 0 0
    printf '[sweep] WARN network:unconfigured — 网络层未执行（勿在交付中称"已查网络"）。启用：--network "<cmd>" / RESEARCH_NET_CMD / 项目 .research-sources.tsv 的 net_cmd 行；约定输出 "URL<TAB>TITLE"\n' >&2
    return 0
  fi
  if [ "$DRY" -eq 1 ]; then
    NETWORK_HITS=0; NETWORK_BYTES=0; NETWORK_MS=0; emit_meta network "DRY: $cmd" 0 0 0 0; return 0
  fi
  for k in "${KWS[@]}"; do
    out="$(timeout "$TIMEOUT" bash -c "$cmd" _ "$k" 2>/dev/null)"; rc=$?
    bytes=$((bytes+$(printf '%s' "$out" | wc -c)))
    [ "$rc" -eq 0 ] || { printf '[sweep] WARN network rc=%s kw=%s\n' "$rc" "$k" >&2; LAYER_FAIL=1; }
    while IFS= read -r line; do
      [ -n "$line" ] || continue
      hits=$((hits+1))
      emit_row network url "$(printf '%s' "$line" | cut -f1)" "[$k] $(clip "$(printf '%s' "$line" | cut -f2)")"
    done <<< "$out"
  done
  NETWORK_HITS=$hits; NETWORK_BYTES=$bytes; NETWORK_MS=$(( $(now_ms) - t0 ))
  emit_meta network "$cmd" 0 "$NETWORK_MS" "$hits" "$bytes"
}

# ─── L-corpus：项目声明语料 ─────────────────────────────────────────────
sweep_corpus() {
  local t0 hits=0 bytes=0 d k ln loc rem
  t0=$(now_ms)
  if [ "${#CORPUS_DIRS[@]}" -eq 0 ]; then
    CORPUS_HITS=0; CORPUS_BYTES=0; CORPUS_MS=0; emit_meta corpus "skipped(no --corpus)" 0 0 0 0; return 0
  fi
  for d in "${CORPUS_DIRS[@]}"; do
    [ -d "$d" ] || { printf '[sweep] WARN corpus 目录不存在: %s\n' "$d" >&2; LAYER_FAIL=1; continue; }
    for k in "${KWS[@]}"; do
      while IFS= read -r ln; do
        [ -n "$ln" ] || continue
        loc="${ln%%:*}"; rem="${ln#*:}"; rem="${rem%%:*}"
        hits=$((hits+1)); bytes=$((bytes+${#ln})); emit_row corpus match "${loc}:${rem}" "[$k] $(clip "${ln#*:*:}")"
      done < <(grep -rnI --fixed-strings -m "$LIMIT" -- "$k" "$d" 2>/dev/null | head -n "$LIMIT")
    done
  done
  CORPUS_HITS=$hits; CORPUS_BYTES=$bytes; CORPUS_MS=$(( $(now_ms) - t0 ))
  emit_meta corpus "grep -rnF <keywords> <corpus>" 0 "$CORPUS_MS" "$hits" "$bytes"
}

sweep_local
sweep_history
sweep_network
sweep_corpus

# 数据量 sidecar（机器实测，供 F4 硬门；与 META 同源，不可自报）
if [ -n "$PLAN_DIR" ] && [ "$DRY" -eq 0 ]; then
  VJSON="$PLAN_DIR/research-volume.json"
  printf '{"local":{"hits":%s,"bytes":%s,"ms":%s},"history":{"hits":%s,"bytes":%s,"ms":%s},"network":{"hits":%s,"bytes":%s,"ms":%s},"corpus":{"hits":%s,"bytes":%s,"ms":%s},"ts":"%s"}\n' \
    "${LOCAL_HITS:-0}" "${LOCAL_BYTES:-0}" "${LOCAL_MS:-0}" \
    "${HISTORY_HITS:-0}" "${HISTORY_BYTES:-0}" "${HISTORY_MS:-0}" \
    "${NETWORK_HITS:-0}" "${NETWORK_BYTES:-0}" "${NETWORK_MS:-0}" \
    "${CORPUS_HITS:-0}" "${CORPUS_BYTES:-0}" "${CORPUS_MS:-0}" \
    "$(now_iso)" > "$VJSON"
  printf '[sweep] volume -> %s\n' "$VJSON" >&2
fi

# ─── 输出 ───────────────────────────────────────────────────────────────
if [ -n "$OUT_FILE" ]; then
  cat "$META_TSV" "$TMP_TSV" > "$OUT_FILE"
  printf '[sweep] full rows -> %s\n' "$OUT_FILE" >&2
fi

if [ "$BRIEF" -eq 1 ]; then
  _t=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  printf '[sweep-brief] root=%s keywords=%s limit=%s ts=%s\n' "$ROOT" "${#KWS[@]}" "$LIMIT" "$_t"
  printf 'local    hits=%-4s bytes=%-8s ms=%s\n' "${LOCAL_HITS:-0}" "${LOCAL_BYTES:-0}" "${LOCAL_MS:-0}"
  printf 'history  hits=%-4s bytes=%-8s ms=%s\n' "${HISTORY_HITS:-0}" "${HISTORY_BYTES:-0}" "${HISTORY_MS:-0}"
  printf 'network  hits=%-4s bytes=%-8s ms=%s\n' "${NETWORK_HITS:-0}" "${NETWORK_BYTES:-0}" "${NETWORK_MS:-0}"
  printf 'corpus   hits=%-4s bytes=%-8s ms=%s\n' "${CORPUS_HITS:-0}" "${CORPUS_BYTES:-0}" "${CORPUS_MS:-0}"
  printf 'top3: '
  awk -F'\t' '$1!="META"{printf "%s:%s ", $1, $3; c++; if(c>=3) exit}' "$TMP_TSV"
  printf '\n'
  if [ -n "$OUT_FILE" ]; then printf 'full: %s\n' "$OUT_FILE"; else printf 'full: (未落盘；建议 --out <file>)\n'; fi
else
  cat "$META_TSV" "$TMP_TSV"
fi

if [ -n "$JSON_OUT" ]; then
  [ -L "$JSON_OUT" ] && die "--json 目标为符号链接，拒绝写入: $JSON_OUT"
  # Why 整组重定向: 只给 awk 加重定向会截断文件、把已写的 '[' 冲掉（实测 Extra data 解析失败）。
  {
    printf '[\n'
    awk -F'\t' 'BEGIN{first=1} {
      gsub(/[\001-\037]/,"");
      gsub(/\\/,"\\\\"); gsub(/"/,"\\\"");
      if(!first) printf ",\n"; first=0;
      printf "  {\"layer\":\"%s\",\"kind\":\"%s\",\"locator\":\"%s\",\"title\":\"%s\",\"ts\":\"%s\"}", $1,$2,$3,$4,$5
    } END{ printf "\n]\n" }' "$TMP_TSV"
  } > "$JSON_OUT"
  printf '[sweep] json -> %s\n' "$JSON_OUT" >&2
fi

if [ "$EMIT" -eq 1 ] && [ "$DRY" -eq 0 ]; then
  [ -n "$PLAN_DIR" ] || die "--emit-planctl 需要 --plan-dir"
  PLANCTL="$SCRIPT_DIR/../../task-planner/scripts/planctl.py"
  [ -f "$PLANCTL" ] || die "找不到 planctl.py: $PLANCTL"
  n=0; emit_fail=0
  while IFS=$'\t' read -r layer kind loc title ts; do
    [ "$layer" = "META" ] && continue
    [ "$n" -lt 100 ] || break
    case "$layer" in
      local) src="local:$loc" ;; history) src="history:$loc" ;;
      network) src="net:$loc" ;;  corpus) src="corpus:$loc" ;;
      *) src="$layer:$loc" ;;
    esac
    c="$(printf '%s' "[sweep:$kind] $title" | tr -d '\r\n\t' | sed 's/\\/\\\\/g; s/"/\\"/g')"
    s="$(printf '%s' "$src" | tr -d '\r\n\t' | sed 's/\\/\\\\/g; s/"/\\"/g')"
    # research 段要求 id（planctl 契约）：<layer>-<n>-<UTC秒>-<pid>，同批可区分。
    rid="sweep-${layer}-${n}-$(date -u +%Y%m%dT%H%M%SZ)-$$"
    if python3 "$PLANCTL" add --plan-dir "$PLAN_DIR" --section research \
      --json "{\"id\":\"$rid\",\"claim\":\"$c\",\"source\":\"$s\"}" >/dev/null 2>&1; then
      n=$((n+1))
    else
      # 禁静默吞错：写盘失败必须可见并影响退出码（否则"以为记了"=假证据）
      printf '[sweep] WARN emit-planctl 写入失败（id=%s layer=%s）\n' "$rid" "$layer" >&2
      emit_fail=$((emit_fail+1)); LAYER_FAIL=1
    fi
  done < "$TMP_TSV"
  printf '[sweep] emit-planctl: %s 条已写入, %s 条失败 -> %s\n' "$n" "$emit_fail" "$PLAN_DIR" >&2
fi

[ "$LAYER_FAIL" -eq 0 ] && exit 0 || exit 1
