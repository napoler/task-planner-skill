#!/usr/bin/env bash
# check-availability-claims.sh — 可用性断言证据门（2026-11-30 task-avail-claim-gate）
#
# What: 扫描计划交付面的「不可用/无法调用/被阻塞」类断言，要求每条命中都有
#       `[avail:<channel>]` 锚 + 对应 evidence_faces(face=availability) 记录（由 probe-channel.sh 实际执行产生）。
# Why:  Rule 35（task-v076 能力否定三关）与 Rule 97（task-lazy-escalation 不可用判词证据门）已各做过一次
#       纯文本治理，两次都复发——条款在位、判定面却是「LLM 行为 + 静态 selftest 只 grep 词面」。
#       事故 sess_9a35ee07：本会话 IAB attach 失败被写成「浏览器不可用」，用户原话
#       「浏览器可用（我测百度能开），你说不可用是投毒」。文本层无法证明「探测动作发生过」，
#       所以本条门只认结构化记录（method+anchor 非空且来自 probe-channel.sh）。
#
# 判据（任一条 FAIL 即整门 FAIL，enforce 档拒交付）:
#   A1 断言无任何 [avail:<id>] 锚（同段落 ±3 行窗口内查找）
#   A2 锚指向的 evidence_faces 记录不存在
#   A3 记录 method 为空，或 anchor 缺 rc=/ts= 结构 → 不是探测产物
#   A4 状态非法（只允许 REACHABLE/UNREACHABLE/NO_CREDENTIAL/UNVERIFIED）
#   A5 scope 越级：记录 scope=session 却写出全局不可用判词（不可用/不支持/没有替代/接口不存在）
#   A6 阻塞判词（阻塞/无法继续/卡住）对应状态为 UNVERIFIED（未验证≠不可用）
# 只告警不拦（W 档）:
#   W1 记录 status 为 UNREACHABLE/NO_CREDENTIAL 且同段用了替代手段（WebFetch/curl/wget/requests）
#      却没有「替代/降级/fallback」字样 → 替代手段冒名风险
#
# 豁免（防假阳性）:
#   - 代码围栏 ``` 内的内容
#   - 行首为 '#'、'>'、'Rule '、'- Rule'、'|Rule' 的条款引用行
#   - 行内含 [avail-skip]（使用须在 decisions 登记理由）
#   - plan-state.json 不存在（legacy 计划）→ SKIP 放行
#   - 全文无断言词 → PASS(no-claim)
#
# Usage: check-availability-claims.sh <plan-dir|file.md> [--warn|--enforce]
# Exit:  0=PASS/SKIP；1=有 FAIL；2=输入/环境错误
# 依赖: bash + python3（plan-state.json 解析与词表判定，沿用 check-state-consistency.sh 同范式）

set -uo pipefail

TARGET="${1:-}"; MODE="enforce"
case "${2:-}" in
  ""|--enforce) MODE="enforce" ;;
  --warn) MODE="warn" ;;
  *) printf '[avail-gate] ERROR 未知参数: %s（可用 --warn|--enforce）\n' "${2:-}" >&2; exit 2 ;;
esac
[ -n "$TARGET" ] || { printf '[avail-gate] ERROR 用法: check-availability-claims.sh <plan-dir|file.md> [--warn|--enforce]\n' >&2; exit 2; }

[ "${AVAIL_GATE_SKIP:-0}" = "1" ] && { printf '[avail-gate] SKIP AVAIL_GATE_SKIP=1（须在 decisions 登记理由）\n'; exit 0; }

if [ -d "$TARGET" ]; then PLAN_DIR="$TARGET"; else PLAN_DIR="$(cd "$(dirname "$TARGET")" && pwd)"; fi
[ -d "$PLAN_DIR" ] || { printf '[avail-gate] ERROR 目录不存在: %s\n' "$PLAN_DIR" >&2; exit 2; }

command -v python3 >/dev/null 2>&1 || {
  printf '[avail-gate] WARN python3 缺失，门 fail-open（不阻断交付；按门自身故障惯例）\n' >&2
  exit 0
}

python3 - "$PLAN_DIR" "$MODE" <<'PY'
import json, os, re, sys

plan_dir, mode = sys.argv[1], sys.argv[2]

# 扫描面 = 「关于现实世界的陈述」所在载体：执行记录（progress）、交付报告（delivery-summary）、
# 任务内报告（reports/）。Why: task_plan/findings/verification 里的 R/Goal/VC 是「计划规格」，
# 描述问题本身（如「根治无证据断言不可用」）不是对现实的断言——把规格面算进来会大面积误报
# （本任务自测实测 15 处假阳性）。需要连规格面一起扫时用 AVAIL_GATE_SCAN_SPEC=1。
_targets = ["progress.md", "delivery-summary.md"]
if os.environ.get("AVAIL_GATE_SCAN_SPEC", "0") == "1":
    _targets += ["task_plan.md", "findings.md", "verification.md"]
candidates = [os.path.join(plan_dir, n) for n in _targets]
reports = os.path.join(plan_dir, "reports")
if os.path.isdir(reports):
    candidates += sorted(os.path.join(reports, f) for f in os.listdir(reports) if f.endswith(".md"))

GLOBAL_WORDS = ("不可用", "无法调用", "无法访问", "不支持", "没有替代", "接口不存在", "服务中断")
BLOCK_WORDS = ("阻塞", "无法继续", "不能继续", "任务无法推进", "卡住", "拿不到")
AUTH_WORDS = ("429", "无权限", "没有权限", "凭证缺失", "未配置凭证", "认证失败", "限流")
# 会话级限定词：出现即视为「已把结论限定在本会话」，session 证据足以支撑，不算 scope 越级。
# Why: 事故形态是「浏览器不可用」这种无限定的全局判词；「本会话浏览器 attach 失败」是合法表述。
SESSION_SCOPED_WORDS = ("本会话", "本次会话", "该会话", "此会话", "本窗口", "当前会话")
SUBSTITUTE_WORDS = ("替代", "降级", "回退", "fallback", "绕过")
SUBSTITUTE_TOOLS = ("WebFetch", "webfetch", "curl", "wget", "requests", "urllib")
ALLOWED_STATUS = {"REACHABLE", "UNREACHABLE", "NO_CREDENTIAL", "UNVERIFIED"}
ANCHOR_RE = re.compile(r"\[avail:([A-Za-z0-9._\-]+)\]")

state_path = os.path.join(plan_dir, "plan-state.json")
if not os.path.isfile(state_path):
    print("[avail-gate] SKIP legacy: 无 plan-state.json（存量计划不受本门约束）")
    sys.exit(0)

# 存量兼容边界（Why）: 本门 2026-12-01 起对新计划生效；更早创建的计划一律 SKIP，
# 避免把「历史文本里的不可用叙述」一次性判死（既无法回溯补探测，也不是本门要治的行为）。
AVAIL_SINCE = "2026-12-01"
try:
    with open(state_path, encoding="utf-8") as fh:
        doc = json.load(fh)
except Exception as exc:  # 权威源坏了不能当「无断言」放行
    print(f"[avail-gate] FAIL rc2 plan-state.json 不可解析: {exc}", file=sys.stderr)
    sys.exit(2)

created = str(doc.get("created_at") or "")
force_old = os.environ.get("AVAIL_GATE_FORCE_PLANS", "0") == "1"
if created and created[:10] < AVAIL_SINCE and not force_old:
    print(f"[avail-gate] SKIP legacy(created_at={created[:10]} < {AVAIL_SINCE})；AVAIL_GATE_FORCE_PLANS=1 可强制")
    sys.exit(0)

records = {}
for item in doc.get("evidence_faces") or []:
    if isinstance(item, dict) and item.get("face") == "availability":
        records[str(item.get("target", ""))] = item

fails, warns, claims = [], [], 0

for path in candidates:
    if not os.path.isfile(path):
        continue
    try:
        lines = open(path, encoding="utf-8").read().splitlines()
    except Exception as exc:
        fails.append(f"{os.path.basename(path)}: 不可读（{exc}）")
        continue
    in_fence = False
    for idx, line in enumerate(lines, 1):
        if line.lstrip().startswith("```"):
            in_fence = not in_fence
            continue
        if in_fence:
            continue
        stripped = line.lstrip()
        if stripped.startswith(("#", ">", "Rule ", "- Rule", "|Rule", "| Rule", "<!--")):
            continue
        if "[avail-skip]" in line:
            continue
        hit_global = any(w in line for w in GLOBAL_WORDS)
        hit_auth = any(w in line for w in AUTH_WORDS)
        hit_block = any(w in line for w in BLOCK_WORDS)
        if not (hit_global or hit_auth or hit_block):
            continue
        claims += 1
        session_scoped = any(w in line for w in SESSION_SCOPED_WORDS)
        where = f"{os.path.basename(path)}:{idx}"
        window = "\n".join(lines[max(0, idx - 4):idx + 3])
        anchors = ANCHOR_RE.findall(window)
        if not anchors:
            fails.append(f"{where} A1 断言无证据锚 [avail:<channel>]：「{line.strip()[:60]}」")
            continue
        for aid in anchors:
            rec = records.get(aid)
            if rec is None:
                fails.append(f"{where} A2 锚 [avail:{aid}] 无对应 evidence_faces 记录（未执行过探测）")
                continue
            method = str(rec.get("method") or "")
            anchor = str(rec.get("anchor") or "")
            status = str(rec.get("status") or "")
            if not method or "rc=" not in anchor or "ts=" not in anchor:
                fails.append(f"{where} A3 记录 [avail:{aid}] 不是探测产物（method/anchor 缺 rc=·ts=）")
                continue
            if status not in ALLOWED_STATUS:
                fails.append(f"{where} A4 记录 [avail:{aid}] 状态非法: {status!r}")
                continue
            scope = "session"
            m = re.search(r"scope=([A-Za-z]+)", anchor)
            if m:
                scope = m.group(1)
            if hit_global and scope == "session" and not session_scoped:
                fails.append(
                    f"{where} A5 scope 越级：[avail:{aid}] 证据 scope=session（本会话），"
                    f"却写出无限定的全局不可用判词「{line.strip()[:50]}」——本会话失败 ≠ 通道不可用，"
                    f"请限定为「本会话…失败」或补 global 探针"
                )
            if any(w in line for w in BLOCK_WORDS) and status == "UNVERIFIED":
                fails.append(f"{where} A6 阻塞判词基于 UNVERIFIED 状态（未验证不能当不可用/阻塞）")
            if hit_global and status == "REACHABLE":
                fails.append(
                    f"{where} A7 判词与证据矛盾：[avail:{aid}] 探测结果 REACHABLE（通道可用），"
                    f"正文却称不可用——先改正文或重探"
                )
            if status in ("UNREACHABLE", "NO_CREDENTIAL"):
                used_sub = [t for t in SUBSTITUTE_TOOLS if t in window]
                if used_sub and not any(w in window for w in SUBSTITUTE_WORDS):
                    warns.append(
                        f"{where} W1 使用了替代手段 {used_sub[0]}，同段未标注「替代/降级」"
                        f"（禁顶替却按原口径声称）"
                    )

if claims == 0:
    print("[avail-gate] PASS(no-claim): 交付面无可用性断言，无需证据")
    sys.exit(0)

for w in warns:
    print(f"[avail-gate] WARN {w}")
if fails:
    for f in fails:
        print(f"[avail-gate] FAIL {f}")
    if mode == "warn":
        print(f"[avail-gate] WARN 档：{len(fails)} 项证据缺口未阻断（终验将 fail-closed）")
        sys.exit(0)
    print(f"[avail-gate] 共 {len(fails)} 项 FAIL：补 probe-channel.sh 探测记录+[avail:<channel>] 锚后重跑")
    sys.exit(1)

print(f"[avail-gate] PASS: {claims} 条可用性断言均有探测证据（mode={mode}）")
sys.exit(0)
PY
