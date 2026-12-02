#!/usr/bin/env bash
# tier-upgrade-lib.sh — mini→standard 升级链共享库（单一事实源）
# [task-tier-deadzone-fix-20261125]（R1 初版）/ [R2 返工 2026-11-25]
# What: 将 tier 升级链从 zcode-posttooluse.sh 抽为共享库，供 zcode hook（JSON additionalContext 宿主）与
#       非 zcode 通用检查脚本 tier-upgrade-check.sh（plain text 宿主）共用；单一事实源，禁双份逻辑。
# Why: 三死角修复——#1 跨工具（claude/cursor/opencode PostToolUse 无 tier 逻辑，计划永留 mini）；
#      #2 幂等粒度（旧 state 按 sid 单键 → 同会话第二个 mini 永不升级）改为 <sid>_<taskkey>.state；
#      #3 半升级静默（旧链 set/add/render/mkdir/mv 每步 || return 0 无痕）改为 state-first + repair 分支
#      + tier_emit FAIL 显性曝光（fail-open 不阻塞）；#5 完结守卫对象兼容（outcome 可为对象 {result:...}）。
# 不变语义：mini ∧（>15min ∧ 步骤门[phase complete ∨ findings/research 落盘 ∨ delegations 非空] ∨ >45min 硬兜底）
#   → set standard + TU-1 + render + stale 锁删除 + state + tier_emit；emit 文案保持原文（提案 #11 待批不动）。
# fail-open 哲学：缺依赖/步骤失败 → 曝光 FAIL + return 0，不阻塞工具调用；但**禁止假成功**（见 R2 ①）。
# init-standard 不归本链管：无 state 且 tier 非 mini → return 0，禁对 init 即 standard 的计划伪造 TU-1。
# 宿主契约：可预定义 tier_emit() 覆盖默认输出；升级成功设 TIER_UPGRADED=1；本轮有 tier 文案时 TIER_EMITTED=1
#   （宿主据此 exit 0 守 F9 单轮单 JSON）；一轮至多调用 tier_emit 一次（出口 tier_flush 统一发）。
#
# [R2 返工 2026-11-25] 按 critic R1 复检结论（1 CRITICAL + 3 IMPORTANT 实测复现）修四类缺陷：
# ① 【F1/C-1】repair 分支三条件门：仅 [tier==standard] ∧ [render rc=0] ∧ [TU-1 在位] 才删旧锁 +
#    写 upgraded=1 + 发「半升级自愈完成」；否则保持 upgrading=1（下轮续跑）、只发 FAIL。
#    原实现三步全 FAIL 仍写 upgraded=1 + 发成功文案 → 次轮静默永久 mini（#3 在 repair 分支复活）。
#    fresh 分支同理加「set 后档位回读」门：rc=0 但未真正落盘也不得发成功文案。
# ② 【F2】repair 入口收紧：仅 '^upgrading=1' 才进 repair；state 存在但既不 upgraded 也不 upgrading
#    （空文件/坏行/未知内容）→ rm -f 视为脏键，回落 fresh 判定（init-standard 依旧静默）。
#    原实现任何非 upgraded=1 内容都进 repair → 空 state + standard 计划伪造 TU-1 并谎报「自愈完成」（实测）。
# ③ 【F3】消息全部经 tier_note 入 TIER_MSGS 缓冲，tier_upgrade_check 尾部唯一出口 tier_flush 一次性 emit；
#    原实现 repair 三分支 + 成功文案各 emit 一次 → zcode 宿主单轮 4 行 JSON（违反自身 F9 约束，实测）。
# ④ 【F4】state 写恢复 tmp+mv 原子写（旧链「防并发半写」范式，R1 曾被降级为直接 `>`）；planctl 缺失
#    改为 FAIL 曝光（与 jq/python3 口径一致，原为静默 return 0）；$p 形参由悬空改为 plan-dir 兜底来源。

declare -F tier_emit >/dev/null 2>&1 || tier_emit() { printf '%s\n' "$1"; }

# 消息缓冲：累加所有待发文案（多行以换行连接），由 tier_flush 一次性交给 tier_emit。
# 为什么缓冲而不是直发：宿主对 hook stdout 做严格 JSON 校验（F9 单轮单 JSON），
# 一次 emit 内嵌 \n 合法，多次 emit 多行非法——缓冲是唯一能保证「任意路径至多一次」的形态。
TIER_MSGS=""
TIER_EMITTED=0

tier_note() {
  if [ -z "${TIER_MSGS:-}" ]; then
    TIER_MSGS="$1"
  else
    TIER_MSGS="${TIER_MSGS}
$1"
  fi
  return 0
}

# 唯一出口：非空才 emit 一次，并置 TIER_EMITTED 供宿主判定（空缓冲=本轮静默）
tier_flush() {
  if [ -n "${TIER_MSGS:-}" ]; then
    tier_emit "$TIER_MSGS"
    TIER_EMITTED=1
    TIER_MSGS=""
  fi
  return 0
}

# state 原子写（tmp+mv）：崩溃/并发半写不会留下半行被 repair 误读；失败返回 1 由调用方决定文案
tier_write_state() {
  local target="$1" content="$2" tmp
  [ -n "$target" ] || return 1
  mkdir -p "$(dirname "$target")" 2>/dev/null || return 1
  tmp="${target}.tmp.$$"
  printf '%s\n' "$content" > "$tmp" 2>/dev/null || { rm -f "$tmp" 2>/dev/null || true; return 1; }
  mv -f "$tmp" "$target" 2>/dev/null || { rm -f "$tmp" 2>/dev/null || true; return 1; }
  return 0
}

# [2026-12-02 task-tpi-p0-fixes] 可解析锚：供 TU-1 rationale / migration action 使用，避免 DECISION-EVIDENCE GATE 失败。
# 优先使用本脚本 repo-relative 路径 + :1（稳定存在）；若无法解析则回落 plan-state.json 相对路径。
tier_anchor() {
  local pdir="${1:-}" script_dir_tu repo_root anchor
  script_dir_tu="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" 2>/dev/null || true
  repo_root="$(git -C "${pdir:-$PWD}" rev-parse --show-toplevel 2>/dev/null || true)"
  if [ -n "$repo_root" ] && [ -n "$script_dir_tu" ] && [ -f "$script_dir_tu/tier-upgrade-lib.sh" ]; then
    anchor="${script_dir_tu}/tier-upgrade-lib.sh"
    case "$anchor" in
      "$repo_root"/*) anchor="${anchor#$repo_root/}" ;;
    esac
    printf '%s:1' "$anchor"
    return 0
  fi
  if [ -n "$pdir" ] && [ -f "$pdir/plan-state.json" ]; then
    printf '%s:1' "$pdir/plan-state.json"
    return 0
  fi
  printf 'skills/task-planner/scripts/lib/tier-upgrade-lib.sh:1'
}

# [2026-12-02 task-tpi-p0-fixes] 标准模板定位：mini/l0-lite 升级到 standard 时迁移 template_ref/template_doc/template_type。
tier_standard_template_json() {
  local script_dir_tu json_dir
  script_dir_tu="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" 2>/dev/null || return 1
  json_dir="$script_dir_tu/../../templates/json"
  if [ -f "$json_dir/task_plan.template.json" ]; then
    printf '%s' "$json_dir/task_plan.template.json"
    return 0
  fi
  if [ -f "$json_dir/general.template.json" ]; then
    printf '%s' "$json_dir/general.template.json"
    return 0
  fi
  return 1
}

# [2026-12-02 task-tpi-p0-fixes] 读取 tier/template/lane 一致性快照（stdout: tier|lane|tpl_type|tpl_ref）
tier_snapshot() {
  local pdir="$1"
  python3 - "$pdir/plan-state.json" <<'PY' 2>/dev/null || printf '|||'
import json, sys
p = sys.argv[1]
try:
    d = json.load(open(p, encoding='utf-8'))
except Exception:
    print('|||')
    raise SystemExit(0)
tpl = d.get('template_doc') if isinstance(d.get('template_doc'), dict) else {}
meta = tpl.get('meta') if isinstance(tpl.get('meta'), dict) else {}
tpl_type = meta.get('template_type') or d.get('template_type') or ''
print('|'.join([
    str(d.get('plan_tier') or ''),
    str(d.get('execution_lane') or ''),
    str(tpl_type or ''),
    str(d.get('template_ref') or ''),
]))
PY
}

# [2026-12-02 task-tpi-p0-fixes] 校验 standard 升级后的三者一致性：tier=standard, lane=L1(或按 scope 复算后非L0? 这里要求 L1), template 非 lite。
# 返回 0=一致, 1=不一致；stdout 输出 reason。
tier_check_standard_consistency() {
  local pdir="$1" tier lane tpl_type tpl_ref
  IFS='|' read -r tier lane tpl_type tpl_ref < <(tier_snapshot "$pdir")
  if [ "$tier" != "standard" ]; then
    printf 'tier=%s' "${tier:-<empty>}"
    return 1
  fi
  case "$lane" in L1|L2) : ;; *)
    printf 'lane=%s' "${lane:-<empty>}"
    return 1
    ;;
  esac
  case "$tpl_type" in mini-lite|l0-lite|l0|mini|"")
    printf 'template_type=%s' "${tpl_type:-<empty>}"
    return 1
    ;;
  esac
  case "$tpl_ref" in *mini-lite*|*l0-lite*|"" )
    printf 'template_ref=%s' "${tpl_ref:-<empty>}"
    return 1
    ;;
  esac
  return 0
}

# [2026-12-02 task-tpi-p0-fixes] 将 plan-state 迁移为 standard 兼容模板/类型/lane。
# 仅在目标为 standard 时调用；幂等：已是 standard 兼容则不破坏。
# [2026-12-02 复核修复] P0: 禁止直接写 plan-state.json；所有状态写入必须经 planctl.py。
tier_migrate_to_standard() {
  local pdir="$1" planctl="$2" anchor="$3" tpl_json rc reason
  local tpl_payload_json lane_target tpl_type tpl_ref template_doc_json template_checks_json
  tpl_json="$(tier_standard_template_json || true)"
  [ -n "$tpl_json" ] && [ -f "$tpl_json" ] || { printf 'standard template missing'; return 1; }

  # 只读计算迁移 payload：不写 plan-state.json。输出 tab 分隔的 JSON 字段供 planctl set 消费。
  tpl_payload_json="$(python3 - "$pdir/plan-state.json" "$tpl_json" <<'PY' 2>/dev/null
import json, sys, os, copy

state_path, tpl_path = sys.argv[1], sys.argv[2]
try:
    d = json.load(open(state_path, encoding='utf-8'))
except Exception as e:
    print(json.dumps({"error": f"read state failed: {e}"}))
    raise SystemExit(2)
try:
    tpl = json.load(open(tpl_path, encoding='utf-8'))
except Exception as e:
    print(json.dumps({"error": f"read template failed: {e}"}))
    raise SystemExit(2)

version = tpl.get('schema_version', 1)
if version != 1:
    print(json.dumps({"error": f"bad template schema_version: {version!r}"}))
    raise SystemExit(2)
meta = tpl.get('meta') if isinstance(tpl.get('meta'), dict) else {}
sections = tpl.get('sections') if isinstance(tpl.get('sections'), list) else []
template_doc = {"schema_version": 1, "meta": copy.deepcopy(meta), "sections": copy.deepcopy(sections)}

# flatten checklist items like planctl._flatten_template_checks
checks = []
seen = set()
for section in sections:
    if not isinstance(section, dict):
        continue
    sec_id = str(section.get('id', ''))
    for block in (section.get('blocks') or []):
        if not isinstance(block, dict) or block.get('kind') != 'checklist':
            continue
        block_id = str(block.get('id', ''))
        for item in (block.get('items') or []):
            if not isinstance(item, dict):
                continue
            cid = str(item.get('id', '')).strip()
            if not cid or cid in seen:
                continue
            seen.add(cid)
            checked = item.get('checked', False)
            if not isinstance(checked, bool):
                checked = False
            tags = item.get('tags', [])
            if not isinstance(tags, list) or not all(isinstance(t, str) for t in tags):
                tags = []
            checks.append({
                'id': cid, 'section': sec_id, 'block': block_id,
                'text': str(item.get('text', '')), 'checked': checked,
                'note': str(item.get('note', '')), 'tags': copy.deepcopy(tags)
            })

# [2026-12-02 复核修复] 内置必选步骤不可在升级时丢失：
# 将当前 plan-state 中所有 builtin_steps 条目合并进 standard template_checks。
# 保留 checked/note/tags/section/block/text；不得覆盖为 false；按 id 去重（保留已存在项）。
BUILTIN_IDS = {
    'S0','B6','B8','B9','B12','B13','B14','B19','R1','B1','B10','B11',
    'B3','B4','B7','B17','B18','B5','B16','B19F',
}
for item in (d.get('template_checks') or []):
    if not isinstance(item, dict):
        continue
    cid = str(item.get('id', '')).strip()
    sec = str(item.get('section', '')).strip()
    if not cid:
        continue
    is_builtin = (sec == 'builtin_steps') or (cid in BUILTIN_IDS)
    if not is_builtin:
        continue
    if cid in seen:
        # 已存在（模板已含该 builtin）：保留 checked=true / note / tags 的既有状态，不降级为 false。
        for existing in checks:
            if str(existing.get('id', '')).strip() != cid:
                continue
            if bool(item.get('checked', False)):
                existing['checked'] = True
            # 保留已有 note/tags：若现有为空而旧状态有值则回填；不覆盖非空模板文本。
            old_note = str(item.get('note', '') or '')
            if old_note and not str(existing.get('note', '') or ''):
                existing['note'] = old_note
            old_tags = item.get('tags', [])
            if isinstance(old_tags, list) and all(isinstance(t, str) for t in old_tags) and old_tags and not existing.get('tags'):
                existing['tags'] = copy.deepcopy(old_tags)
            # section/block 以 builtin 语义为准，避免被模板误分类
            existing['section'] = sec or 'builtin_steps'
            if str(item.get('block', '') or ''):
                existing['block'] = str(item.get('block', ''))
            break
        continue
    seen.add(cid)
    checked = item.get('checked', False)
    if not isinstance(checked, bool):
        checked = False
    tags = item.get('tags', [])
    if not isinstance(tags, list) or not all(isinstance(t, str) for t in tags):
        tags = []
    checks.append({
        'id': cid,
        'section': sec or 'builtin_steps',
        'block': str(item.get('block', 'builtin_steps') or 'builtin_steps'),
        'text': str(item.get('text', '')),
        'checked': checked,
        'note': str(item.get('note', '') or ''),
        'tags': copy.deepcopy(tags),
    })

def repo_rel(path):
    try:
        rp = os.path.realpath(path)
        root = os.popen('git -C %s rev-parse --show-toplevel 2>/dev/null' % os.path.dirname(os.path.realpath(state_path))).read().strip()
        if root:
            root = os.path.realpath(root)
            if rp == root or rp.startswith(root + os.sep):
                return rp[len(root)+1:]
    except Exception:
        pass
    return path

lane = str(d.get('execution_lane') or 'L1')
if lane not in ('L1', 'L2'):
    lane = 'L1'
out = {
    'lane': lane,
    'template_ref': repo_rel(os.path.realpath(tpl_path)),
    'template_type': str(meta.get('template_type') or 'general'),
    'template_doc': template_doc,
    'template_checks': checks,
}
print(json.dumps(out, ensure_ascii=False, separators=(',', ':')))
PY
)" || { printf 'migrate payload compute failed'; return 1; }

  [ -n "$tpl_payload_json" ] || { printf 'migrate payload empty'; return 1; }
  if printf '%s' "$tpl_payload_json" | grep -q '"error"'; then
    printf 'migrate payload error: %s' "$tpl_payload_json"
    return 1
  fi

  lane_target="$(printf '%s' "$tpl_payload_json" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("lane","L1"))' 2>/dev/null || true)"
  tpl_type="$(printf '%s' "$tpl_payload_json" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("template_type","general"))' 2>/dev/null || true)"
  tpl_ref="$(printf '%s' "$tpl_payload_json" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("template_ref",""))' 2>/dev/null || true)"
  template_doc_json="$(printf '%s' "$tpl_payload_json" | python3 -c 'import json,sys; print(json.dumps(json.load(sys.stdin).get("template_doc",{}), ensure_ascii=False, separators=(",",":")))' 2>/dev/null || true)"
  template_checks_json="$(printf '%s' "$tpl_payload_json" | python3 -c 'import json,sys; print(json.dumps(json.load(sys.stdin).get("template_checks",[]), ensure_ascii=False, separators=(",",":")))' 2>/dev/null || true)"

  [ -n "$lane_target" ] || { printf 'migrate payload missing lane'; return 1; }
  [ -n "$tpl_type" ] || { printf 'migrate payload missing template_type'; return 1; }
  [ -n "$tpl_ref" ] || { printf 'migrate payload missing template_ref'; return 1; }
  [ -n "$template_doc_json" ] || { printf 'migrate payload missing template_doc'; return 1; }
  [ -n "$template_checks_json" ] || { printf 'migrate payload missing template_checks'; return 1; }

  # 原子性/可回滚策略：所有写入经 planctl set；任一步失败立即返回非0，调用方保持 upgrading=1 并曝光。
  python3 "$planctl" set --plan-dir "$pdir" --field plan_tier --value standard >/dev/null 2>&1 \
    || { printf 'planctl set plan_tier failed'; return 1; }
  python3 "$planctl" set --plan-dir "$pdir" --field execution_lane --value "$lane_target" >/dev/null 2>&1 \
    || { printf 'planctl set execution_lane failed'; return 1; }
  python3 "$planctl" set --plan-dir "$pdir" --field template_type --value "$tpl_type" >/dev/null 2>&1 \
    || { printf 'planctl set template_type failed'; return 1; }
  python3 "$planctl" set --plan-dir "$pdir" --field template_ref --value "$tpl_ref" >/dev/null 2>&1 \
    || { printf 'planctl set template_ref failed'; return 1; }
  python3 "$planctl" set --plan-dir "$pdir" --field template_doc --value "$template_doc_json" >/dev/null 2>&1 \
    || { printf 'planctl set template_doc failed'; return 1; }
  python3 "$planctl" set --plan-dir "$pdir" --field template_checks --value "$template_checks_json" >/dev/null 2>&1 \
    || { printf 'planctl set template_checks failed'; return 1; }
  # template_body 是 deprecated 兼容字段；template_doc 存在时 render 不再吐附录。无 planctl unset 子命令，
  # 用空字符串清空以避免双源混淆（schema 允许 STR_FIELD）。
  python3 "$planctl" set --plan-dir "$pdir" --field template_body --value '' >/dev/null 2>&1 \
    || { printf 'planctl set template_body failed'; return 1; }

  # render 后校验由调用方做；此处至少触发 render
  python3 "$planctl" render --plan-dir "$pdir" >/dev/null 2>&1 || { printf 'render after migrate failed'; return 1; }
  reason="$(tier_check_standard_consistency "$pdir" || true)"
  if [ -n "$reason" ]; then
    printf 'post-migrate inconsistent: %s' "$reason"
    return 1
  fi
  return 0
}

# [2026-12-02 task-tpi-p0-fixes] 确保 TU-1 decision 存在且 rationale 带可解析锚；action 记录带锚。
# [2026-12-02 复核修复] P0: 禁止直接写 plan-state.json；TU-1 rationale 补锚改走 planctl set。
tier_ensure_tu1() {
  local pdir="$1" planctl="$2" anchor="$3" mode="$4" now_iso="$5" reason_text="$6"
  local decision rationale decision_json action_json current_rationale new_rationale
  if [ "$mode" = "repair" ]; then
    decision="[tier-upgrade] 半升级自愈：补登记 TU-1（上轮升级链中断续接）"
  else
    decision="[tier-upgrade] ${reason_text}"
  fi
  rationale="task-tier-deadzone-fix-20261125/task-tpi-p0-fixes-20261202: state-first upgrade; anchor=${anchor}"
  if ! jq -e '.decisions[]? | select(.id=="TU-1")' "$pdir/plan-state.json" >/dev/null 2>&1; then
    decision_json="$(python3 -c 'import json,sys; print(json.dumps({"id":"TU-1","decision":sys.argv[1],"rationale":sys.argv[2]}))' "$decision" "$rationale")" \
      || return 1
    python3 "$planctl" add --plan-dir "$pdir" --section decisions --json "$decision_json" >/dev/null 2>&1 || return 1
  else
    # 若已存在但 rationale 缺锚，补强（保持决策事实不变，只补 evidence anchor），必须经 planctl set。
    current_rationale="$(jq -r '.decisions[]? | select(.id=="TU-1") | .rationale // ""' "$pdir/plan-state.json" 2>/dev/null | head -n1)"
    case "$current_rationale" in
      *"$anchor"*|*":1"*|*"file:"*) : ;;
      *)
        if [ -n "$current_rationale" ]; then
          new_rationale="${current_rationale}; anchor=${anchor}"
        else
          new_rationale="anchor=${anchor}"
        fi
        python3 "$planctl" set --plan-dir "$pdir" --section decisions --id TU-1 --field rationale --value "$new_rationale" >/dev/null 2>&1 || return 1
        ;;
    esac
  fi

  # migration action 带锚（幂等追加：若已有相同 action id 则跳过）
  if ! jq -e '.actions[]? | select(.id=="A-TIER-UPGRADE")' "$pdir/plan-state.json" >/dev/null 2>&1; then
    action_json="$(python3 -c 'import json,sys; print(json.dumps({"id":"A-TIER-UPGRADE","text":sys.argv[1],"phase":"P0","at":sys.argv[2]}))' "tier-upgrade migration to standard anchor=${anchor}" "$now_iso")" \
      || return 1
    python3 "$planctl" add --plan-dir "$pdir" --section actions --json "$action_json" >/dev/null 2>&1 || true
  fi
  jq -e '.decisions[]? | select(.id=="TU-1")' "$pdir/plan-state.json" >/dev/null 2>&1
}

# 公共入口：清缓冲 → 主体 → 唯一出口 flush。任何 return 路径都经过 flush（单轮单 emit 由结构保证）。
tier_upgrade_check() {
  TIER_MSGS=""
  TIER_EMITTED=0
  _tier_upgrade_body "$@"
  tier_flush
  return 0
}

_tier_upgrade_body() {
  local p="${1:-}" sid="${2:-default}" pdir="${3:-}" plans_root="${4:-}"
  # [R2/F4] $p 原为悬空形参（全函数未使用）→ 现作 plan-dir 兜底来源；4 参调用方零破坏
  if [ -z "$pdir" ] && [ -n "$p" ]; then pdir="$(dirname "$p")"; fi
  if [ -z "$plans_root" ] && [ -n "$pdir" ]; then plans_root="$(dirname "$pdir")"; fi
  [ -n "$pdir" ] && [ -n "$plans_root" ] || return 0

  local script_dir_tu planctl
  script_dir_tu="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" 2>/dev/null || return 0
  planctl="$script_dir_tu/../planctl.py"
  if [ ! -f "$planctl" ]; then
    # [R2/F4] 原静默 return 0（坏安装=死角静音）；与 jq/python3 缺失同口径曝光
    tier_note "[tier-upgrade] FAIL: planctl.py 缺失（$planctl），升级链不可用（曝光不阻塞）"
    return 0
  fi
  [ -f "$pdir/plan-state.json" ] || return 0
  if ! command -v jq >/dev/null 2>&1 || ! command -v python3 >/dev/null 2>&1; then
    tier_note "[tier-upgrade] FAIL: jq|python3 缺失，升级链不可用（曝光不阻塞）"
    return 0
  fi

  local task_id taskkey sfile
  task_id="$(jq -r '.task_id // ""' "$pdir/plan-state.json" 2>/dev/null || true)"
  [ -n "$task_id" ] && [ "$task_id" != "null" ] || task_id="$(basename "$pdir")"
  taskkey="$(printf '%s' "$task_id" | tr -cd 'a-zA-Z0-9_-')"
  [ -n "$taskkey" ] || taskkey="plan"
  sfile="$plans_root/.tier_state/${sid}_${taskkey}.state"

  # #5 完结守卫对象兼容：outcome 可能是字符串或对象 {result:...}
  jq -e '(.outcome // "") | (if type == "object" then (.result // "") else . end) | test("^(COMPLETE|BLOCKED)$")' \
    "$pdir/plan-state.json" >/dev/null 2>&1 && return 0

  local tier now_iso
  tier="$(jq -r '.plan_tier // ""' "$pdir/plan-state.json" 2>/dev/null || true)"
  now_iso="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

  # 幂等/自愈路由
  if [ -f "$sfile" ]; then
    if grep -q '^upgraded=1' "$sfile" 2>/dev/null; then
      return 0
    fi
    if grep -q '^upgrading=1' "$sfile" 2>/dev/null; then
      # repair 分支（仅 upgrading=1 中断态）：续跑剩余步骤，三者一致才判自愈完成
      # [2026-12-02 task-tpi-p0-fixes] R2: tier/template/lane 三者一致性检查，不只 tier/TU-1/render。
      local tu1_ok=1 render_rc=0 migrate_rc=0 consistency_reason="" anchor
      anchor="$(tier_anchor "$pdir")"
      if [ "$tier" != "standard" ]; then
        python3 "$planctl" set --plan-dir "$pdir" --field plan_tier --value standard >/dev/null 2>&1 \
          || tier_note "[tier-upgrade] FAIL: set plan_tier（保持 upgrading=1，下轮自动补偿） anchor=${anchor}"
        # set 后回读真实档位：rc=0 不等于已落盘（并发改写/写盘失败都可能让 rc 与盘面不一致）
        tier="$(jq -r '.plan_tier // ""' "$pdir/plan-state.json" 2>/dev/null || true)"
      fi
      # [2026-12-02 task-tpi-p0-fixes] B1: mini/l0-lite -> standard 时同步迁移 template_ref/template_doc/template_type/lane
      tier_migrate_to_standard "$pdir" "$planctl" "$anchor" >/dev/null 2>&1 || migrate_rc=$?
      if [ "$migrate_rc" -ne 0 ]; then
        tier_note "[tier-upgrade] FAIL: tier/template/lane 迁移未完成（保持 upgrading=1，下轮自动补偿） anchor=${anchor}"
      fi
      # [2026-12-02 task-tpi-p0-fixes] B2: TU-1 rationale 自带可解析锚，避免 DECISION-EVIDENCE GATE 失败
      tier_ensure_tu1 "$pdir" "$planctl" "$anchor" "repair" "$now_iso" "" \
        || { tier_note "[tier-upgrade] FAIL: add/fix TU-1（保持 upgrading=1，下轮自动补偿） anchor=${anchor}"; tu1_ok=0; }
      jq -e '.decisions[]? | select(.id=="TU-1")' "$pdir/plan-state.json" >/dev/null 2>&1 || tu1_ok=0
      python3 "$planctl" render --plan-dir "$pdir" >/dev/null 2>&1 \
        || { tier_note "[tier-upgrade] FAIL: render（保持 upgrading=1，下轮自动补偿） anchor=${anchor}"; render_rc=1; }
      consistency_reason="$(tier_check_standard_consistency "$pdir" || true)"

      # [R2/F1 + task-tpi-p0-fixes B3] 三者一致门：tier==standard ∧ render 成功 ∧ TU-1 在位 ∧ tier/template/lane 一致
      if [ "$tier" = "standard" ] && [ "$render_rc" = 0 ] && [ "$tu1_ok" = 1 ] && [ "$migrate_rc" -eq 0 ] && [ -z "$consistency_reason" ]; then
        if [ -f "$pdir/.plan-attestation" ]; then
          rm -f "$pdir/.plan-attestation"
          tier_note "[tier-upgrade] NOTE: 已删除旧 .plan-attestation（tier/template/lane 已迁移），需重新 attest 后再判 COMPLETE（task-tpi-p0-fixes 2026-12-02） anchor=${anchor}"
        else
          tier_note "[tier-upgrade] NOTE: 无旧 .plan-attestation；若后续进入 COMPLETE 判定，请先 attest（task-tpi-p0-fixes 2026-12-02） anchor=${anchor}"
        fi
        if tier_write_state "$sfile" "upgraded=1 upgraded_at=${now_iso}"; then
          tier_note "[tier-upgrade] ⏫ 半升级自愈完成：tier/template/lane/TU-1/render/旧锁清理已补全（上轮升级链中断续接）→ standard 检查面恢复，后续按标准档执行 anchor=${anchor}"
          TIER_UPGRADED=1
        else
          tier_note "[tier-upgrade] FAIL: state 落盘失败（保持 upgrading=1，下轮自动补偿） anchor=${anchor}"
        fi
      else
        # 禁发成功文案：明确保持中断态，避免「假自愈」把计划永久钉在 mini
        tier_note "[tier-upgrade] FAIL: 半升级自愈未完成（tier=${tier:-?} render_rc=${render_rc} tu1_ok=${tu1_ok} migrate_rc=${migrate_rc} consistency=${consistency_reason:-ok}）— 保持 upgrading=1，下轮续跑，计划仍按当前档位执行 anchor=${anchor}"
      fi
      return 0
    fi
    # [R2/F2] 脏键（空文件/坏行/未知内容）：既非 upgraded 也非 upgrading → 清掉按无 state 重新判定。
    # 为什么删而不是当 repair 跑：没有「升级已开始」的证据，repair 会凭空补 TU-1（R1 实测伪造）。
    rm -f "$sfile" 2>/dev/null || true
  fi

  # state 不存在（或脏键已清）
  # [2026-12-02 task-tpi-p0-fixes] 允许 mini/l0-lite 轻量档升级到 standard；init-standard / 已是 standard 不归本链管。
  case "$tier" in mini|l0-lite) : ;; *) return 0 ;; esac

  # 双判据
  local threshold hard elapsed gate_signal reason
  threshold="${TASK_PLANNER_TIER_UPGRADE_MINUTES:-15}"
  case "$threshold" in ''|*[!0-9]*|0) threshold=15 ;; esac
  hard="${TASK_PLANNER_TIER_UPGRADE_HARD_MINUTES:-45}"
  case "$hard" in ''|*[!0-9]*|0) hard=45 ;; esac
  elapsed="$(python3 - "$pdir/plan-state.json" <<'PY' 2>/dev/null || true
import json, sys
from datetime import datetime, timezone
try:
    with open(sys.argv[1], encoding="utf-8") as f:
        created = json.load(f).get("created_at", "")
    dt = datetime.fromisoformat(created.replace("Z", "+00:00"))
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    print(int((datetime.now(timezone.utc) - dt).total_seconds() // 60))
except Exception:
    pass
PY
)"
  case "$elapsed" in ''|*[!0-9]*) return 0 ;; esac

  gate_signal=""
  if [ "$elapsed" -gt "$threshold" ]; then
    gate_signal="$(jq -r '
      if ([.phases[]? | select(.status == "complete")] | length) > 0 then "phase:complete"
      elif (((.findings // []) | length > 0) or ((.research // []) | length > 0)) then "findings/research"
      elif ((.delegations // []) | length) > 0 then "delegations"
      else "" end
    ' "$pdir/plan-state.json" 2>/dev/null || true)"
    case "$gate_signal" in ''|null|'null') gate_signal="" ;; esac
  fi
  reason=""
  [ -n "$gate_signal" ] && reason="步骤门：${gate_signal}"
  if [ -z "$reason" ] && [ "$elapsed" -gt "$hard" ]; then
    reason="硬阈值兜底"
  fi
  [ -n "$reason" ] || return 0   # 双判据均未命中 → 静默；幂等 state 只在真升档时写

  # fresh 升级链（state-first）：先落 upgrading 标记再动计划，中断可由 repair 续
  local anchor migrate_rc=0 consistency_reason="" tu1_ok=1 render_rc=0
  anchor="$(tier_anchor "$pdir")"
  tier_write_state "$sfile" "upgrading=1 upgraded_at=${now_iso}" || return 0

  python3 "$planctl" set --plan-dir "$pdir" --field plan_tier --value standard >/dev/null 2>&1 \
    || { tier_note "[tier-upgrade] FAIL: set plan_tier（保持 upgrading=1，下轮自动补偿） anchor=${anchor}"; return 0; }

  # [2026-12-02 task-tpi-p0-fixes] B1: mini/l0-lite -> standard 同步迁移 template_ref/template_doc/template_type/lane
  tier_migrate_to_standard "$pdir" "$planctl" "$anchor" >/dev/null 2>&1 || migrate_rc=$?
  if [ "$migrate_rc" -ne 0 ]; then
    tier_note "[tier-upgrade] FAIL: tier/template/lane 迁移未完成（保持 upgrading=1，下轮自动补偿） anchor=${anchor}"
    return 0
  fi

  # [2026-12-02 task-tpi-p0-fixes] B2: TU-1 rationale 自带可解析锚，避免 DECISION-EVIDENCE GATE 失败
  local decision_text
  decision_text="运行 ${elapsed} 分钟，触发原因：${reason}（软阈值 ${threshold}min / 硬阈值 ${hard}min），自动升级 standard 检查面"
  tier_ensure_tu1 "$pdir" "$planctl" "$anchor" "fresh" "$now_iso" "$decision_text" \
    || { tier_note "[tier-upgrade] FAIL: add/fix TU-1（保持 upgrading=1，下轮自动补偿） anchor=${anchor}"; return 0; }
  jq -e '.decisions[]? | select(.id=="TU-1")' "$pdir/plan-state.json" >/dev/null 2>&1 || tu1_ok=0
  if [ "$tu1_ok" -ne 1 ]; then
    tier_note "[tier-upgrade] FAIL: TU-1 未落盘（保持 upgrading=1，下轮自动补偿） anchor=${anchor}"
    return 0
  fi

  python3 "$planctl" render --plan-dir "$pdir" >/dev/null 2>&1 \
    || { tier_note "[tier-upgrade] FAIL: render（保持 upgrading=1，下轮自动补偿） anchor=${anchor}"; render_rc=1; return 0; }

  # [R2/F1 + task-tpi-p0-fixes B3] 成功前回读真实档位与三者一致性
  local tier_now
  tier_now="$(jq -r '.plan_tier // ""' "$pdir/plan-state.json" 2>/dev/null || true)"
  consistency_reason="$(tier_check_standard_consistency "$pdir" || true)"
  if [ "$tier_now" != "standard" ] || [ -n "$consistency_reason" ]; then
    tier_note "[tier-upgrade] FAIL: 升级后不一致（tier=${tier_now:-?} consistency=${consistency_reason:-ok}）— 保持 upgrading=1，下轮自动补偿 anchor=${anchor}"
    return 0
  fi

  # stale 锁处理：mini 形态旧锁留存会在 attest --verify 误报 TAMPERED；TU-1 已登记机制变更
  if [ -f "$pdir/.plan-attestation" ]; then
    rm -f "$pdir/.plan-attestation"
    tier_note "[tier-upgrade] NOTE: 已删除旧 .plan-attestation（tier/template/lane 已迁移），需重新 attest 后再判 COMPLETE（task-tpi-p0-fixes 2026-12-02） anchor=${anchor}"
  else
    tier_note "[tier-upgrade] NOTE: 无旧 .plan-attestation；若后续进入 COMPLETE 判定，请先 attest（task-tpi-p0-fixes 2026-12-02） anchor=${anchor}"
  fi
  tier_write_state "$sfile" "upgraded=1 upgraded_at=${now_iso}" \
    || { tier_note "[tier-upgrade] FAIL: state 落盘失败（保持 upgrading=1，下轮自动补偿） anchor=${anchor}"; return 0; }

  tier_note "[tier-upgrade] ⏫ 本计划已运行 ${elapsed} 分钟，触发原因：${reason}（软阈值 ${threshold}min 须联合步骤门 / 硬阈值 ${hard}min 兜底；TASK_PLANNER_TIER_UPGRADE_MINUTES 与 TASK_PLANNER_TIER_UPGRADE_HARD_MINUTES 可调）→ 已自动升级 standard 检查面：委派门 floor 恢复 0.7、审计门按 L1 强制、VC 阈值恢复 standard、G4-G11 不再豁免、收尾回读恢复全量六文档。template_ref/template_doc/template_type/lane 已同步迁移并通过 render 一致性检查；旧 attestation 已失效需重签。后续按标准档执行，无需重写计划文档。 anchor=${anchor}"
  TIER_UPGRADED=1
  return 0
}
