#!/usr/bin/env bash
# selftest-cli-todo-manager.sh — todo-skill 静态契约回归（不依赖 node/bun）
#
# What:
#   用法: bash selftest-cli-todo-manager.sh
#   守护: ① tools/cli_todo-manager.ts 存在且带 node shebang
#         ② CLI 源码含 plan/update/list 子命令入口
#         ③ tools/store.json 为合法 JSON
#         ④ SKILL.md 不再把工具清单塞进 frontmatter description（§2.4 动机）
#         ⑤ SKILL.md 声明运行器降级链（node / bun / todoctl.py）
#         ⑥ SKILL.md Step 6 受完成证据门约束（禁无证据标 completed）
#   输出: 每例 `TC-N PASS|FAIL <说明>`，末行 `=== TOTAL: PASS=N FAIL=M ===`
#   退出码: 0=全过 / 1=任一 FAIL
#
# Why:
#   本技能执行体是 tools/cli_todo-manager.ts，而旧验证指向 task-planner 的
#   selftest-todoctl.sh（守护 todoctl.py，另一产物）→「验证通过」与自身无关。
#   本脚本只做静态契约守护（环境可能无 node/bun，禁止依赖实跑 TS）；
#   行为级验证由降级链里的 todoctl.py 回归另行覆盖。

set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CLI="$SCRIPT_DIR/cli_todo-manager.ts"
STORE="$SCRIPT_DIR/store.json"
SKILL_MD="$SKILL_ROOT/SKILL.md"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'TC-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'TC-%s FAIL %s\n' "$1" "$2"; }

# TC-1 CLI 存在
if [ -f "$CLI" ]; then ok 1 "cli_todo-manager.ts 存在"; else bad 1 "缺 $CLI"; fi

# TC-2 node shebang
if [ -f "$CLI" ] && head -1 "$CLI" | grep -q '^#!/usr/bin/env node'; then
  ok 2 "shebang = #!/usr/bin/env node"
else
  bad 2 "shebang 非 node（降级链文档需同步修正）"
fi

# TC-3 子命令入口（plan/update/list）
if [ -f "$CLI" ] && grep -q 'plan' "$CLI" && grep -q 'update' "$CLI" && grep -q 'list' "$CLI"; then
  ok 3 "源码含 plan/update/list 子命令"
else
  bad 3 "源码缺 plan/update/list 之一（SKILL.md 命令块将失效）"
fi

# TC-4 store.json 合法 JSON
if [ -f "$STORE" ] && python3 -c 'import json,sys;json.load(open(sys.argv[1]))' "$STORE" 2>/dev/null; then
  ok 4 "store.json 为合法 JSON"
else
  bad 4 "store.json 缺失或非合法 JSON"
fi

# TC-5 frontmatter 不含工具清单（§2.4 动机：工具不得进 frontmatter）
if grep -qE '^  - (Bash|Read|Write|Edit|Grep|Glob|Agent|Skill|TaskCreate|TaskUpdate|TaskList|TaskGet)$' "$SKILL_MD"; then
  bad 5 "frontmatter description 仍内嵌工具清单"
else
  ok 5 "frontmatter 无工具清单"
fi

# TC-6 运行器降级链声明
if grep -q 'node --experimental-strip-types' "$SKILL_MD" && grep -q 'todoctl.py' "$SKILL_MD"; then
  ok 6 "声明了 node→bun→todoctl.py 降级链"
else
  bad 6 "缺运行器降级链声明（.ts 直调在无 node/bun 环境会硬失败）"
fi

# TC-7 Step 6 受证据门约束
if grep -q '已具备完成证据' "$SKILL_MD" && grep -q '禁改 completed' "$SKILL_MD"; then
  ok 7 "Step 6 未绕过完成证据门"
else
  bad 7 "Step 6 可能无条件标 completed（与 Step 5a 冲突）"
fi

printf '=== TOTAL: PASS=%s FAIL=%s ===\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ] || exit 1
