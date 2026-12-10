#!/usr/bin/env bash
# selftest-analysis-delegation.sh — task-analysis-delegation-20261203 S3: Rule 126 分析委派守护（静态 AD-01~05 + 行为 AD-06~12）
# What: 静态锚 Rule 126 条款/索引/SKILL、A1 步骤、sync-todos 守卫、伴生体 tools 边界、注册表；行为侧 tmp fixture 校验 A1 JSON。
# Why:  防「条款在位但执行体不可部署」与「假委派冒领 PASS」（Rule 126.6）；AD-11 负控制证明门真会拒，AD-12 证明存量 fail-open。
# [2026-12-03 task-analysis-delegation-20261203] What/Why: A1 JSON 8 核心字段逐字对齐 EX-A 单一事实源（task_plan.md:108）：class/executor/skill/skill_read_path/first_action/mode/result_ref/status；证据锚由 input_ref/parent_consumed 承载，禁字段双源。只读仓库，fixture 落 mktemp 并 trap 清理。
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# [2026-12-07 task-satellite-migration-20261207] 核心 critical-rules-part06.md / critical-rules.md 已删；
# Rule 126 按 manifest 迁至 task-dispatch-part05；索引改用 rules-lookup（已并入全库卫星规则语料）。
# [2026-12-10 task-skillfix-p0-20261210] Rule 126 再由 part05 切分至 part06（part05 保留 stub）；
# 断言目标由单文件改为 stub + 分卷双目标，条款命中任一即算在位（切分不改守护语义，禁恒 PASS）。
RULE126="$SKILL_ROOT/../task-dispatch/references/critical-rules-dispatch-part05.md"
RULE126_SPLIT="$SKILL_ROOT/../task-dispatch/references/critical-rules-dispatch-part06.md"
RULE_INDEX="$(bash "$SCRIPT_DIR/rules-lookup.sh" path critical-rules 2>/dev/null || true)"
SKILLMD="$SKILL_ROOT/SKILL.md"
STEPS="$SKILL_ROOT/config/builtin-steps.tsv"
SYNC="$SKILL_ROOT/scripts/sync-todos.sh"
AGENT="$SKILL_ROOT/companion/agents/analysis-brainstormer.md"
REGISTRY="$SKILL_ROOT/references/analysis-delegation.md"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'AD-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'AD-%s FAIL %s\n' "$1" "$2"; }

# ── 静态锚 AD-01~05 ──
# [2026-12-07 task-satellite-migration-20261207] 现象: 入口 SKILL.md 不含 'Rule 126'/'思考型工作委派'（规则迁 task-dispatch），
# AD-01 恒 FAIL｜修法: SKILL 侧锚改卫星激活目录 task-dispatch 行（入口可定位归属卫星），条款/索引断言不动，语义不降。
{ grep -qF '#### Rule 126' "$RULE126" || grep -qF '#### Rule 126' "$RULE126_SPLIT"; } \
  && grep -qF 'Rule 126 思考型工作委派' "$RULE_INDEX" \
  && grep -qE '^\| task-dispatch \|' "$SKILLMD" \
  && ok 01 "Rule 126 条款文件(stub+分卷)+索引+SKILL 卫星激活目录 task-dispatch 行三处在位" || bad 01 "Rule 126 条款/索引/SKILL 锚缺失或半截落地"
grep -qE '^A1[[:space:]]' "$STEPS" && grep -qF '[analysis-delegation:' "$STEPS" \
  && ok 02 "builtin-steps.tsv A1 行在位（分析委派登记或 N/A）" || bad 02 "builtin-steps.tsv A1 行缺失"
grep -qF "if 'A1' in checks" "$SYNC" && grep -qF '[analysis-delegation:' "$SYNC" \
  && ok 03 "sync-todos.sh 含 A1 守卫（存量 checks 无 A1 时跳过）" || bad 03 "sync-todos.sh A1 守卫缺失"
tools_line="$(grep -E '^tools:' "$AGENT" 2>/dev/null || true)"
[ -f "$AGENT" ] && grep -qF 'name: analysis-brainstormer' "$AGENT" \
  && printf '%s' "$tools_line" | grep -qF 'tools: [Read, Grep, Glob, Bash, Write]' \
  && ! printf '%s' "$tools_line" | grep -qF 'Skill' \
  && ok 04 "analysis-brainstormer.md 在位且 tools 不含 Skill" || bad 04 "伴生体缺失或 tools 越界声明 Skill（tools=$tools_line）"
[ -f "$REGISTRY" ] && grep -qF 'skill_read_path' "$REGISTRY" && grep -qF 'headless' "$REGISTRY" \
  && ok 05 "analysis-delegation.md 类别→技能注册表在位" || bad 05 "analysis-delegation.md 注册表缺失或半截落地"

# ── 行为 fixture AD-06~12 ──
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/full/subagent-state" "$TMP/noskill/subagent-state" "$TMP/legacy"

# Python 校验器写成 fixture 文件后再执行（禁内联单行解释器调用）
cat > "$TMP/check.py" <<'PY'
"""Rule 126 A1 validator: fields/Read-escort/result_ref/receipt cap/headless/fail-open; one checker serves positive and negative control."""
import json
import os
import sys

REQUIRED = ("class", "executor", "skill", "skill_read_path", "first_action", "mode", "result_ref", "status")

def resolve(plan, ref):
    return ref if os.path.isabs(ref) else os.path.join(plan, ref)

def main():
    plan = sys.argv[1]
    reg = os.path.join(plan, "analysis-delegation.json")
    findings = os.path.join(plan, "findings.md")
    text = ""
    if os.path.isfile(findings):
        with open(findings, encoding="utf-8") as fh:
            text = fh.read()
    if not os.path.isfile(reg):
        if "[analysis-delegation:PASS]" in text:
            print("LEGACY_CLAIM_PASS")
            return 1
        print("FAIL_OPEN_OK")
        return 0
    with open(reg, encoding="utf-8") as fh:
        try:
            data = json.load(fh)
        except ValueError:
            print("JSON_INVALID")
            return 1
    if isinstance(data, list):
        if not data or not isinstance(data[0], dict):
            print("JSON_INVALID")
            return 1
        data = data[0]
    missing = [k for k in REQUIRED if k not in data or data[k] in ("", None, [], {})]
    if missing:
        print("FIELDS_FAIL:" + ",".join(missing))
        return 1
    print("FIELDS_OK")
    path = data["skill_read_path"]
    if not os.path.isabs(path) or not path.endswith("SKILL.md"):
        print("SKILL_PATH_FAIL")
        return 1
    if "Read" not in data["first_action"] or path not in data["first_action"]:
        print("FIRST_ACTION_FAIL")
        return 1
    print("FIRST_ACTION_OK")
    target = resolve(plan, data["result_ref"])
    if not os.path.isfile(target):
        print("RESULT_REF_FAIL")
        return 1
    print("RESULT_REF_OK")
    for key in ("input_ref", "parent_consumed"):
        if not str(data.get(key, "")).strip():
            print("ANCHOR_FAIL:" + key)
            return 1
    print("ANCHOR_OK")
    # EX-A 不携带回执路径/行数字段：按 Rule 126.6 约定路径定位并直检 ≤10 行上限（不放宽）
    rpath = os.path.join(plan, "subagent-state", "02-analysis.md")
    if not os.path.isfile(rpath):
        print("RECEIPT_FAIL")
        return 1
    with open(rpath, encoding="utf-8") as fh:
        lines = [ln for ln in fh.read().splitlines() if ln.strip()]
    if len(lines) > 10:
        print("RECEIPT_LINES_FAIL")
        return 1
    if path not in "\n".join(lines):
        print("RECEIPT_PATH_FAIL")
        return 1
    print("RECEIPT_LINES_OK")
    with open(target, encoding="utf-8") as fh:
        body = fh.read()
    if not all(k in body for k in ("方案", "权衡", "推荐", "反例")) or "writing-plans" in body:
        print("HEADLESS_FAIL")
        return 1
    print("HEADLESS_OK")
    return 0

sys.exit(main())
PY

# 完整正例 fixture
cat > "$TMP/full/analysis-delegation.json" <<'JSON'
[{"ts":"2026-12-03T13:05:00Z","session":"sess_002f71fe","task_id":"task-analysis-delegation-20261203",
  "class":"proposal","executor":"analysis-brainstormer","skill":"brainstorming",
  "skill_read_path":"/<skills-root>/brainstorming/SKILL.md",
  "first_action":"Read(/<skills-root>/brainstorming/SKILL.md)",
  "mode":"headless","result_ref":"analysis-brainstorm.md","status":"accepted",
  "input_ref":"plans/task-read-delegation-20261203/findings.md:9","parent_consumed":"≤10行摘要+3证据锚"}]
JSON
cat > "$TMP/full/analysis-brainstorm.md" <<'MD'
# 方案分析：分析委派默认派发
方案A: 只写机制条款，不设伴生体
方案B: 机制 + analysis-brainstormer 伴生体
方案C: 全量改造所有思考型技能（越界禁）
权衡: A 轻但无执行载体；B 平衡；C 越界（保护区改动）
推荐: B，机制与载体配套，零新 config 键
反例: 若宿主无绝对路径读权限，退化为 N/A 并登记理由
证据锚: critical-rules-part06.md:77（Rule 126.1）
MD
cat > "$TMP/full/subagent-state/02-analysis.md" <<'MD'
status: PASS
skill_read_path: /<skills-root>/brainstorming/SKILL.md
result_ref: analysis-brainstorm.md
方案A: 只写机制条款
方案B: 机制 + 伴生体（推荐）
权衡: A 轻但无载体 / B 平衡 / C 越界
反例: 路径不可读则 N/A
证据锚: critical-rules-part06.md:77
待父审批项: 是否部署伴生体
MD

# 负控制 fixture：仅删 skill_read_path 字段，其余与正例相同
cat > "$TMP/noskill/analysis-delegation.json" <<'JSON'
[{"ts":"2026-12-03T13:05:00Z","session":"sess_002f71fe","task_id":"task-analysis-delegation-20261203",
  "class":"proposal","executor":"analysis-brainstormer","skill":"brainstorming",
  "first_action":"Read(/<skills-root>/brainstorming/SKILL.md)",
  "mode":"headless","result_ref":"analysis-brainstorm.md","status":"accepted",
  "input_ref":"plans/task-read-delegation-20261203/findings.md:9","parent_consumed":"≤10行摘要+3证据锚"}]
JSON
cp "$TMP/full/analysis-brainstorm.md" "$TMP/noskill/analysis-brainstorm.md"
cp "$TMP/full/subagent-state/02-analysis.md" "$TMP/noskill/subagent-state/02-analysis.md"
printf '# Findings\n[analysis-delegation:N/A] 存量计划无 A1 条目\n' > "$TMP/legacy/findings.md"

python3 "$TMP/check.py" "$TMP/full"    > "$TMP/full.out"    2>&1; FULL_RC=$?
python3 "$TMP/check.py" "$TMP/noskill" > "$TMP/noskill.out" 2>&1; NO_RC=$?
python3 "$TMP/check.py" "$TMP/legacy"  > "$TMP/legacy.out"  2>&1; LEG_RC=$?

grep -qF 'FIELDS_OK'        "$TMP/full.out" && [ "$FULL_RC" -eq 0 ] \
  && ok 06 "A1 JSON 8 核心字段齐备且与 EX-A 同源（class/executor/skill/skill_read_path/first_action/mode/result_ref/status）" \
  || bad 06 "字段校验失败 rc=$FULL_RC out=$(tr '\n' ' ' < "$TMP/full.out")"
grep -qF 'RESULT_REF_OK'    "$TMP/full.out" && [ "$FULL_RC" -eq 0 ] \
  && ok 07 "result_ref 指向的分析稿文件存在" \
  || bad 07 "result_ref 文件校验失败"
grep -qF 'RECEIPT_LINES_OK' "$TMP/full.out" && [ "$FULL_RC" -eq 0 ] \
  && ok 08 "回执存在、非空行≤10（EX-A 不携带行数字段，按 Rule 126.6 上限直检）" \
  || bad 08 "回执行数校验失败"
grep -qF 'FIRST_ACTION_OK'  "$TMP/full.out" && [ "$FULL_RC" -eq 0 ] \
  && ok 09 "first_action 含 Read 且与 skill_read_path 一致（Read-escort）" \
  || bad 09 "首动作 Read 证据缺失"
grep -qF 'ANCHOR_OK'        "$TMP/full.out" && grep -qF 'HEADLESS_OK' "$TMP/full.out" && [ "$FULL_RC" -eq 0 ] \
  && ok 10 "EX-A 证据锚 input_ref/parent_consumed 非空；headless 四要素齐备且无实现技能调用" \
  || bad 10 "证据锚/headless 契约校验失败"
if [ "$NO_RC" -ne 0 ] && grep -qF 'FIELDS_FAIL:skill_read_path' "$TMP/noskill.out"; then
  ok 11 "负控制：删 skill_read_path 后门必 FAIL（rc=$NO_RC）"
else
  bad 11 "负控制失效：缺 skill_read_path 仍放行（rc=$NO_RC out=$(tr '\n' ' ' < "$TMP/noskill.out"))"
fi
if [ "$LEG_RC" -eq 0 ] && grep -qF 'FAIL_OPEN_OK' "$TMP/legacy.out"; then
  ok 12 "存量 fail-open：无 A1/无 JSON 的 fixture 不新增 FAIL"
else
  bad 12 "存量兼容回归（rc=$LEG_RC out=$(tr '\n' ' ' < "$TMP/legacy.out"))"
fi

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
