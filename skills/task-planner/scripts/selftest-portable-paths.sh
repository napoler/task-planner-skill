#!/usr/bin/env bash
# selftest-portable-paths.sh — check-portable-paths.sh 的行为断言（正例/负例/豁免/占位符/rc2）
# What: 在 mktemp 夹具上跑门，验证真违规必拒、宿主表与占位符不误报、参数错误 rc2。
# Why:  门本身若被豁免写松会变成假绿；负控制与豁免例共同证明门真会拦、且不拦合法面。
set -euo pipefail

D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
G="$D/check-portable-paths.sh"
T="$(mktemp -d "${TMPDIR:-/tmp}/pp-XXXXXX")"
trap 'rm -rf "$T"' EXIT
mkdir -p "$T/skills/demo"
P=0; F=0
ok(){ P=$((P+1)); printf 'PP-%s PASS\n' "$1"; }
no(){ F=$((F+1)); printf 'PP-%s FAIL %s\n' "$1" "${2:-}"; }
run(){ bash "$G" --root "$T/skills" "$@" 2>&1; }
[ -f "$G" ] || { printf 'Total: 5 PASS=0 FAIL=5\n'; exit 1; }

# 正例：占位符与跨 skill 相对路径不被误报
printf 'use /<skills-root>/skills/task-planner and ../<skill>/scripts/x\n' > "$T/skills/demo/SKILL.md"
if o=$(run); then ok 1; else no 1 "$o"; fi

# 负例：写死宿主目录必被拒，且报出 file:line
# 用拼接避免本 selftest 自身被门命中（门扫 skills/**）
BAD="/home/$(printf 'te%s' rry)/.zcode/skills/x"
printf '%s\n' "$BAD" > "$T/skills/demo/bad.md"
if o=$(run); then no 2 "$o"; else case "$o" in *'demo/bad.md:1:'*) ok 2;; *) no 2 "$o";; esac; fi
rm "$T/skills/demo/bad.md"

# 豁免例：INSTALL.md 中「描述宿主位本身」的行不误报
printf '| zcode | %s/.zcode/skills | 宿主位 |\n' "/home/$(printf 'te%s' rry)" > "$T/skills/INSTALL.md"
if o=$(run); then ok 3; else no 3 "$o"; fi
rm "$T/skills/INSTALL.md"

# 兼容开关：--dry-run 仍是只读检查，干净面 rc=0
if o=$(run --dry-run); then ok 4; else no 4 "$o"; fi

# 环境错误：不存在的 root 必须 rc2
if o=$(bash "$G" --root "$T/nope" 2>&1); then no 5 "$o"; else r=$?; [ "$r" -eq 2 ] && ok 5 || no 5 "$r:$o"; fi

printf 'Total: %s PASS=%s FAIL=%s\n' "$((P+F))" "$P" "$F"
[ "$F" -eq 0 ]
