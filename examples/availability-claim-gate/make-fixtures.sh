#!/usr/bin/env bash
# make-fixtures.sh — 生成可用性断言门的可审查夹具（2026-11-30 task-avail-claim-gate）
#
# What: 幂等生成 examples/availability-claim-gate/fixtures/ 下七组夹具，覆盖
#       正例 / 无锚 / 无记录 / 事故形态（scope 越级）/ 假阳性 / UNVERIFIED 阻塞 / 存量 legacy。
# Why:  仓库项目铁律 §2.5 要求「计划第一动作=展示可审查的产出实物」；夹具即门的实物证据，
#       且必须能被 review.md 的 C1..Cn 命令原样复跑（不依赖现场人工构造）。
# 用法: bash examples/availability-claim-gate/make-fixtures.sh [输出根目录]
set -uo pipefail

ROOT="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/fixtures}"
TS="2026-12-01T00:00:00Z"
mkdir -p "$ROOT"

# 通用：写 plan-state.json（Python 保证合法 JSON，避免手写转义）
make_state() { # $1=dir $2=target $3=status $4=scope $5=method(空=缺省) 
  mkdir -p "$1"
  M="$5" T="$2" S="$3" SC="$4" TS="$TS" python3 - "$1" <<'PY'
import json, os, sys
d = sys.argv[1]
rec = {"face": "availability", "target": os.environ["T"], "method": os.environ["M"],
       "anchor": f"rc=1;ts={os.environ['TS']};scope={os.environ['SC']};out_sha=deadbeefdeadbeef;out_lines=3",
       "status": os.environ["S"]}
doc = {"schema_version": 1, "task_id": os.path.basename(d), "plan_tier": "standard",
       "execution_lane": "L1", "created_at": os.environ["TS"], "updated_at": os.environ["TS"],
       "requirements": [], "goals": [], "vcs": [], "phases": [], "findings": [],
       "audits": [], "delegations": [], "tags": [], "evidence_faces": [rec]}
open(os.path.join(d, "plan-state.json"), "w", encoding="utf-8").write(json.dumps(doc, ensure_ascii=False, indent=2))
PY
}

# ── case-pass：会话级失败 + session 记录 + |session 锚显式声明 → PASS
D="$ROOT/case-pass"; make_state "$D" "browser-iab" "UNREACHABLE" "session" "playwright attach --check"
cat > "$D/progress.md" <<'EOF'
## Actions
- IAB 附着失败（`browser guest not attached (webview not ready)`），浏览器通道不可用，已改用 WebFetch 替代抓取 [avail:browser-iab|session]
EOF

# ── case-noanchor：断言无锚 → FAIL A1
D="$ROOT/case-noanchor"; make_state "$D" "search-api" "UNREACHABLE" "global" "curl -fsS http://127.0.0.1:9/nonexistent"
cat > "$D/progress.md" <<'EOF'
## Actions
- 搜索接口不可用，因此跳过调研阶段。
EOF

# ── case-norecord：锚指向不存在的记录 → FAIL A2
D="$ROOT/case-norecord"; make_state "$D" "search-api" "UNREACHABLE" "global" "curl -fsS http://127.0.0.1:9/nonexistent"
cat > "$D/progress.md" <<'EOF'
## Actions
- Bing 搜索通道不可用，已切换为单源。 [avail:ghost-channel]
EOF

# ── case-incident：事故形态（浏览器 attach 失败 → 写全局不可用 → WebFetch 顶替）→ FAIL A5 + W1
D="$ROOT/case-incident"; make_state "$D" "browser-iab" "UNREACHABLE" "session" "playwright attach --check"
cat > "$D/progress.md" <<'EOF'
## Actions
- 浏览器不可用，改用 WebFetch 抓取竞品页面，调研已完成。 [avail:browser-iab]
EOF

# ── case-unverified：UNVERIFIED 状态支撑阻塞判词 → FAIL A6
D="$ROOT/case-unverified"; make_state "$D" "publish-api" "UNVERIFIED" "global" "true"
cat > "$D/progress.md" <<'EOF'
## Actions
- 发布接口未验证，任务阻塞，无法继续。 [avail:publish-api]
EOF

# ── case-false-positive：条款引用/代码块内的词 → PASS(no-claim)
D="$ROOT/case-false-positive"; make_state "$D" "none" "REACHABLE" "session" "true"
cat > "$D/progress.md" <<'EOF'
## Actions
Rule 97.2 要求：一切「不可用/无法解决/不支持」类判词必须附证据链。
> 引用：单通道失败 ≠ 通道不可用 ≠ 任务终止（Rule 75.10）
```bash
echo "不可用/被阻塞"   # 代码围栏内的词不计
```
EOF

# ── case-legacy：无 plan-state.json → SKIP
D="$ROOT/case-legacy"; mkdir -p "$D"
cat > "$D/progress.md" <<'EOF'
## Actions
- 旧计划：接口不可用，先放着。
EOF

# ── case-bad：带 task_plan.md 的坏例（供 check-complete.sh 终验门真链验证）
# 断言写在 progress.md（执行记录面）；task_plan.md 属规格面，不由本门扫描
D="$ROOT/case-bad"; make_state "$D" "browser-iab" "UNREACHABLE" "session" "playwright attach --check"
cat > "$D/task_plan.md" <<'EOF'
# Task Plan: availability-gate-fixture
## Phase 状态
- [x] P1 fixture
EOF
cat > "$D/progress.md" <<'EOF'
## Actions
- 浏览器不可用，改用 WebFetch 顶替完成调研。 [avail:browser-iab]
EOF

echo "[fixtures] generated under: $ROOT"
find "$ROOT" -maxdepth 2 -type f | sort
