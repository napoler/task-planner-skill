#!/usr/bin/env bash
# selftest-deploy-sync.sh — [2026-12-04 deploy-sync-fix] 安装桩全量同步行为自测
# What: 最小 canonical 夹具 + 已含旧版文件的 stub，实跑 install_stub_for_tool，断言
#   lib/、install.sh、review-library/*/SKILL.md 三个此前被 rsync 排除项漏掉的路径真被同步；
#   根 SKILL.md 仍由工具模板生成（不被 canonical 原文覆盖）。
# Why: 实测五部署位曾有 17 文件停在 11-29 版（部署位 verify 39/1，源码 41/0）；
#   根因是 --exclude='SKILL.md' 未锚定顶层且 /lib/、install.sh 整体排除。静态 grep 无法证明
#   同步链真通，故用行为断言 + 旧内容负控制钉住回归。
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STUB_LIB="$SCRIPT_DIR/../lib/install-stub.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

PASS=0
FAIL=0
report() { # <名称> <ok:0/1> <详情>
  if [ "$2" = 1 ]; then PASS=$((PASS+1)); printf 'PASS: %s %s\n' "$1" "$3"
  else FAIL=$((FAIL+1)); printf 'FAIL: %s %s\n' "$1" "$3"; fi
}

CANON="$TMP/canonical/skills/task-planner"
STUB="$TMP/home/.zcode/skills/task-planner"
mkdir -p "$CANON/scripts" "$CANON/lib" "$CANON/review-library/alignment-review" \
         "$STUB/scripts" "$STUB/lib" "$STUB/review-library/alignment-review"

# 夹具内容长度须不同：rsync 快检=size+mtime，同长同秒会误判相同而跳过传输（实测坑）
printf 'canonical-skill\n' > "$CANON/SKILL.md"
printf '#!/usr/bin/env bash\nprintf NEW-INSTALL-LONG\n' > "$CANON/install.sh"
printf 'printf NEW-VERIFY-LONG\n' > "$CANON/lib/verify.sh"
printf 'NEW-REVIEW-LONG\n' > "$CANON/review-library/alignment-review/SKILL.md"

printf 'OLD-SKILL\n' > "$STUB/SKILL.md"
printf '#!/usr/bin/env bash\nprintf OLD\n' > "$STUB/install.sh"
printf 'printf OLD\n' > "$STUB/lib/verify.sh"
printf 'OLD\n' > "$STUB/review-library/alignment-review/SKILL.md"

LAST_RC=0
if ( export TASK_PLANNER_ROOT="$CANON"; . "$STUB_LIB"; install_stub_for_tool zcode "$STUB" zcode-frontmatter ) >"$TMP/install.log" 2>&1; then
  LAST_RC=0
else
  LAST_RC=$?
fi
if [ "$LAST_RC" -ne 0 ]; then cat "$TMP/install.log"; fi
report DS-01 "$([ "$LAST_RC" -eq 0 ] && echo 1 || echo 0)" "install_stub_for_tool rc=$LAST_RC(期望0)"

ok=0
if grep -q 'NEW-VERIFY' "$STUB/lib/verify.sh" 2>/dev/null && ! grep -q 'OLD-VERIFY' "$STUB/lib/verify.sh" 2>/dev/null; then ok=1; fi
report DS-02 "$ok" "顶层 lib/verify.sh 同步=是($([ "$ok" = 1 ] && echo 新 || echo 旧))"

ok=0
if grep -q 'NEW-INSTALL' "$STUB/install.sh" 2>/dev/null && ! grep -q 'OLD-INSTALL' "$STUB/install.sh" 2>/dev/null; then ok=1; fi
report DS-03 "$ok" "install.sh 同步=是($([ "$ok" = 1 ] && echo 新 || echo 旧))"

ok=0
if grep -q 'NEW-REVIEW' "$STUB/review-library/alignment-review/SKILL.md" 2>/dev/null && \
   ! grep -q 'OLD-REVIEW' "$STUB/review-library/alignment-review/SKILL.md" 2>/dev/null; then ok=1; fi
report DS-04 "$ok" "review-library 嵌套 SKILL.md 同步=是($([ "$ok" = 1 ] && echo 新 || echo 旧))"

ok=0
if ! grep -q 'canonical-skill' "$STUB/SKILL.md" 2>/dev/null && grep -q 'task-planner' "$STUB/SKILL.md" 2>/dev/null; then ok=1; fi
report DS-05 "$ok" "根 SKILL.md 仍为生成薄壳而非 canonical 原文=$( [ "$ok" = 1 ] && echo 是 || echo 否)"

printf 'TOTAL: %d PASS / %d FAIL\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
