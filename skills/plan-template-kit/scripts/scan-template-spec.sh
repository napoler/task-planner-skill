#!/usr/bin/env bash
set -euo pipefail

# scan-template-spec.sh
# [2026-11-25 task-json-template P5 → 2026-12-08 task-kit-align-spec2 B2 口径更新] JSON 模板为遍历权威源：
#   每个逻辑模板以 templates/json/<type>.template.json 为入口，从 meta.lineage 读 spec_version/pruned（输出 pruned_len）；
#   MD 降为教学映射，不再作为扫描入口/计数口径（历史「无 JSON 回退旧 MD / 一 MD 对应一 JSON / 44 项」旧口径已退役，见下方 B2 注释）。
# [2026-12-08 task-kit-align-spec2-20261208] B2 遍历权威源对齐：
#   以 templates/json/*.template.json 为遍历入口（JSON-only 模板如 rule-clause-cascade 不再漏扫；
#   decision-point/dirty-worktree 不再因 root-aux 豁免被静默跳过）。MD 降为教学映射，不再作为扫描入口。
#   mini-lite/l0-lite 豁免显式读注册表 EXEMPT_VARIANTS（缺注册表时回退显式常量，均非静默跳过）。
# [2026-12-08 task-kit-align-spec2-20261208] B1 Rule 130.1a 断言落地：
#   每个受管模板须含 sec-research-local/sec-research-net（或等价 anchor「## 🔍 本地调研」「## 🌐 网络调研」），
#   且 note 文本含执行载体三要素字面（**规格**/**执行体**；local 另须 **产出落点**，net 另须 **轮子检查**/**不可用兜底**）。
#   缺失清单化输出（research=MISSING(...) + RESEARCH-MISSING 汇总）并使 rc=1。
# Scan plan templates for spec_version lineage compliance + research-block coverage against kit authority.
# Outputs: CURRENT-SPEC, per-template status lines, OUTDATED/RESEARCH-MISSING summary.
# Exit: 0 if OUTDATED=0 and RESEARCH-MISSING=0, else 1.
#
# Usage:
#   scan-template-spec.sh [--target-spec <N>]
#   --target-spec <N> : compare against N; if N > current spec, simulate upgrade
#                       (all scanned templates reported OUTDATED). Default: current.

TARGET_SPEC=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target-spec)
      [[ $# -ge 2 ]] || { echo "error: --target-spec requires a value" >&2; exit 2; }
      TARGET_SPEC="$2"; shift 2 ;;
    -h|--help)
      # [2026-12-08 task-kit-align-spec2 fix-wave] 原 sed -n '1,27p' 把 24-27 行代码（TARGET_SPEC 赋值/while 循环）也打印出；
      #   收窄为只打印连续注释头（首个 `# ` 行起、遇非注释行止），不输出 shebang/set/代码行。
      awk '/^# /{f=1} f && /^#/{print; next} f{exit}' "$0"; exit 0 ;;
    *)
      echo "error: unknown arg: $1" >&2; exit 2 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
KIT_SKILL="$ROOT/skills/plan-template-kit/SKILL.md"
TPL_DIR="$ROOT/skills/task-planner/templates"
JSON_DIR="$TPL_DIR/json"
REGISTRY="$ROOT/skills/plan-template-kit/references/principle-template-registry.md"

[[ -f "$KIT_SKILL" ]] || { echo "error: kit SKILL.md not found: $KIT_SKILL" >&2; exit 2; }
[[ -d "$JSON_DIR" ]] || { echo "error: JSON template dir not found: $JSON_DIR" >&2; exit 2; }

CURRENT_SPEC="$(grep -Eo 'spec_version=[0-9]+' "$KIT_SKILL" | head -n1 | cut -d= -f2 || true)"
[[ -n "$CURRENT_SPEC" ]] || { echo "error: cannot parse spec_version from $KIT_SKILL" >&2; exit 2; }

if [[ -n "$TARGET_SPEC" ]]; then
  [[ "$TARGET_SPEC" =~ ^[0-9]+$ ]] || { echo "error: --target-spec must be integer" >&2; exit 2; }
  TARGET="$TARGET_SPEC"
else
  TARGET="$CURRENT_SPEC"
fi

SIMULATE=0
if [[ "$TARGET" -gt "$CURRENT_SPEC" ]]; then
  SIMULATE=1
fi

# [2026-12-08 B2] 豁免档显式登记：优先注册表机读块 EXEMPT_VARIANTS=...；缺注册表回退显式常量。
# Why: 旧实现按 MD 文件名豁免，JSON-only 模板一旦纳管就因文件名不匹配而失去豁免语义或被静默略过。
EXEMPT_VARIANTS_CSV="mini-lite-type.md,l0-lite-type.md"
if [[ -f "$REGISTRY" ]]; then
  reg_line="$(grep -E '^EXEMPT_VARIANTS=' "$REGISTRY" | head -n1 || true)"
  if [[ -n "$reg_line" ]]; then
    EXEMPT_VARIANTS_CSV="${reg_line#EXEMPT_VARIANTS=}"
  fi
fi

is_exempt_template() { # json basename -> 0 若命中注册表豁免档
  local jbase="$1" entry t
  local IFS=','
  for entry in $EXEMPT_VARIANTS_CSV; do
    t="${entry%-type.md}"
    t="${t%.template.json}"
    t="${t%.json}"
    if [[ -n "$t" && "$jbase" == "$t.template.json" ]]; then
      return 0
    fi
  done
  return 1
}

extract_spec_version() {
  local file="$1"
  # Parse spec_version from template-lineage header (scan header region).
  local line
  line="$(grep -m1 'template-lineage:' "$file" || true)"
  if [[ -z "$line" ]]; then
    echo ""
    return 0
  fi
  echo "$line" | grep -Eo 'spec_version=[0-9]+' | head -n1 | cut -d= -f2 || true
}

# [2026-11-25 P5] JSON 模板读取：meta.lineage.spec_version / pruned（字段边界由正则限定）。
# [2026-12-08 B2] 容忍 pretty 格式的 `"key": value` 空白（兼容历史存量与审查用 pretty 副本；生产 JSON 模板现统一紧凑单行）。
extract_spec_version_json() {
  local file="$1"
  grep -Eo '"spec_version"[[:space:]]*:[[:space:]]*[0-9]+' "$file" | head -n1 | grep -Eo '[0-9]+$' || true
}

json_pruned_len() {
  local file="$1" arr items=()
  arr="$(grep -Eo '"pruned"[[:space:]]*:[[:space:]]*\[[^]]*\]' "$file" \
    | sed -E 's/^"pruned"[[:space:]]*:[[:space:]]*\[//;s/\]$//;s/"//g;s/[[:space:]]//g' || true)"
  if [[ -n "$arr" ]]; then
    IFS=',' read -r -a items <<< "$arr"
  fi
  echo "${#items[@]}"
}

# [2026-12-08 B1] 提取指定 section（以 "id":"sec-*" 为段界），兼容紧凑单行与 pretty 多行 JSON。
# Why: Rule 130.1a 要求校验 note 文本，不能只在全文件里撞关键词（会把别处文本误当标注）。
json_section_chunk() { # file section-id
  local file="$1" id="$2"
  awk -v want="\"id\":\"$id\"" -v want2="\"id\": \"$id\"" '
    {
      gsub(/"id":[[:space:]]*"sec-/, "\n&")
      n = split($0, parts, "\n")
      for (i = 1; i <= n; i++) {
        seg = parts[i]
        if (index(seg, want) > 0 || index(seg, want2) > 0) {
          on = 1
        } else if (index(seg, "\"id\":\"sec-") > 0 || index(seg, "\"id\": \"sec-") > 0) {
          on = 0
        }
        if (on) print seg
      }
    }' "$file" 2>/dev/null || true
}

# [2026-12-08 fix-wave I1] 提取 section chunk 内的 anchor 字段值（承重字段：planctl_render.py 按 anchor 渲染章节标题）。
# 只取锚字段本身（不搜整 chunk），避免 blocks/note 内出现的同名文本造成假绿。
json_anchor_of() { # chunk -> anchor 值（无则空）
  printf '%s' "$1" | grep -Eo '"anchor"[[:space:]]*:[[:space:]]*"[^"]*"' \
    | head -n1 | sed -E 's/^"anchor"[[:space:]]*:[[:space:]]*"//; s/"$//' || true
}

# [2026-12-08 B1] Rule 130.1a 断言：两块在位 + 执行载体三要素字面在位。
# 输出 OK 或 MISSING(项1 项2 ...)，供逐模板行与汇总计数使用。
research_status() { # file -> OK | MISSING(...)
  local f="$1" lchunk nchunk miss="" lanc nanc
  lchunk="$(json_section_chunk "$f" sec-research-local)"
  nchunk="$(json_section_chunk "$f" sec-research-net)"

  # [2026-12-08 fix-wave I1] section id 命中后仍须校验 anchor：仅凭 id 命中放行会假绿——
  #   anchor 空/写成「## 随便写的标题」时，planctl_render 渲染标题丢失（本地/网络调研两块在渲染视图消失）。
  #   缺/错锚计入 MISSING。无 id 时退回全文件标题锚检查（等价 anchor 形态）。
  if [[ -z "$lchunk" ]]; then
    if ! grep -Fq -- '## 🔍 本地调研' "$f"; then
      miss+=" local-section"
    else
      # 等价 anchor 形态（无 section id 但有标题锚）：标注可在锚附近，放宽为整模板检查
      lchunk="$(cat "$f")"
    fi
  else
    lanc="$(json_anchor_of "$lchunk")"
    [[ "$lanc" == *'## 🔍 本地调研'* ]] || miss+=" local-anchor"
  fi
  if [[ -z "$nchunk" ]]; then
    if ! grep -Fq -- '## 🌐 网络调研' "$f"; then
      miss+=" net-section"
    else
      nchunk="$(cat "$f")"
    fi
  else
    nanc="$(json_anchor_of "$nchunk")"
    [[ "$nanc" == *'## 🌐 网络调研'* ]] || miss+=" net-anchor"
  fi

  if [[ -n "$lchunk" ]]; then
    [[ "$lchunk" == *'**规格**'* ]] || miss+=" local-规格"
    [[ "$lchunk" == *'**执行体**'* ]] || miss+=" local-执行体"
    [[ "$lchunk" == *'**产出落点**'* ]] || miss+=" local-产出落点"
  fi
  if [[ -n "$nchunk" ]]; then
    [[ "$nchunk" == *'**规格**'* ]] || miss+=" net-规格"
    [[ "$nchunk" == *'**执行体**'* ]] || miss+=" net-执行体"
    [[ "$nchunk" == *'**轮子检查**'* ]] || miss+=" net-轮子检查"
    [[ "$nchunk" == *'**不可用兜底**'* ]] || miss+=" net-不可用兜底"
  fi

  if [[ -z "$miss" ]]; then
    echo "OK"
  else
    echo "MISSING(${miss# })"
  fi
}

echo "CURRENT-SPEC: $CURRENT_SPEC"

OUTDATED_COUNT=0
RESEARCH_MISSING_COUNT=0
# [2026-12-08 B2] 遍历权威源=JSON 模板库（find 稳定排序）；MD 仅作教学映射，不参与扫描。
mapfile -t FILES < <(find "$JSON_DIR" -maxdepth 1 -type f -name '*.template.json' | sort)
[[ ${#FILES[@]} -gt 0 ]] || { echo "error: no JSON templates found under $JSON_DIR" >&2; exit 2; }

for jf in "${FILES[@]}"; do
  jbase="$(basename "$jf")"
  rel="${jf#"$ROOT"/}"
  sv="$(extract_spec_version_json "$jf")"
  detail=" [json] pruned_len=$(json_pruned_len "$jf")"
  rstatus="$(research_status "$jf")"
  if [[ "$rstatus" != "OK" ]]; then
    RESEARCH_MISSING_COUNT=$((RESEARCH_MISSING_COUNT + 1))
  fi

  if [[ $SIMULATE -eq 1 ]]; then
    # Upgrade simulation: all scanned templates listed as OUTDATED.
    vdisp="${sv:-missing}"
    echo "$rel spec_version=$vdisp OUTDATED$detail research=$rstatus"
    OUTDATED_COUNT=$((OUTDATED_COUNT + 1))
    continue
  fi

  # [2026-12-08 B2] 豁免档=注册表显式登记（不是静默跳过）：仍输出 SKIPPED-EXEMPT 并做 Rule 130.1a 断言。
  if is_exempt_template "$jbase"; then
    vdisp="${sv:-exempt}"
    echo "$rel spec_version=$vdisp SKIPPED-EXEMPT$detail research=$rstatus"
    continue
  fi

  if [[ -z "$sv" ]]; then
    echo "$rel spec_version=missing MISSING$detail research=$rstatus"
    OUTDATED_COUNT=$((OUTDATED_COUNT + 1))
  elif [[ "$sv" -lt "$TARGET" ]]; then
    echo "$rel spec_version=$sv OUTDATED$detail research=$rstatus"
    OUTDATED_COUNT=$((OUTDATED_COUNT + 1))
  else
    echo "$rel spec_version=$sv OK$detail research=$rstatus"
  fi
done

echo "OUTDATED: $OUTDATED_COUNT"
echo "RESEARCH-MISSING: $RESEARCH_MISSING_COUNT"
if [[ "$OUTDATED_COUNT" -eq 0 && "$RESEARCH_MISSING_COUNT" -eq 0 ]]; then
  exit 0
else
  exit 1
fi
