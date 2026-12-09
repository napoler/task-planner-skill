#!/usr/bin/env bash
# selftest-review-library.sh — Rule 133 skill 平铺顶层守护门（2026-12-09 skill-layout 统一后重写）
# 历史：task-v100 原为「Rule 42 质量审查兜底池（review-library）」守护；2026-12-09 用户裁决消除二级分类，
#   11 个 review skill 平铺至 skills/ 顶层；本文件保留文件名与 selftest-registry.tsv 登记行
#   （复用门载体，不新建脚本），断言对象从「池目录」改为「平铺终态 + Rule 42.2 第④层功能语义保留」。
# 范式同 selftest-self-resolution.sh（ok()/bad() 结构、Total 行、exit 语义同构）；静态只读零写入。
#   RL-01  顶层 skill 数 = 36（仓模式精确；部署模式降为 ≥35，防宿主外部 skill 误报）
#   RL-02  顶层 skill 目录各含 SKILL.md
#   RL-03  无二级 skill 目录（find -mindepth 3 零命中 + 无 review-library 目录）
#   RL-04  11 个 review skill 顶层在位
#   RL-05  11×frontmatter name/description
#   RL-06  11×APPROVED/CHANGES_REQUESTED/Rule 43.1（输出合约保留）
#   RL-07  11×清单条目 ≥10（审查实质零删减；计数 ${v:-0} 防裸 -ge 报错）
#   RL-08  11×四要素 H2 标题
#   RL-09  CRIT_D 42.2 四级检测锚（顶层技能名/未命中=缺口/无二级/三级残留=0）
#   RL-10  42.2 行内 11 个技能名逐一命中（先核文件存在再 grep，防空 glob 假绿）
#   RL-11  alignment 写入前校验闸门锚（写入前校验≥2/未经一致性校验=1/变更记录输出≥1）
#   RL-12  alignment 闸门深化三锚（全文扫描/删除或归档/变更范围）
#   RL-13  42.6.3 三要素锚 + 42.6.4 门指针仍指本脚本 RL-11..13
#   RL-14  install-companion.sh 零池分发（review-library|pool=0）+ 通用 skills/*/ 遍历在位
#   RL-15  smart-merge-back.sh 零池软链（review-library|install_pool_links|LINK-WARN=0）+ 委派 install-companion 在位
#   RL-16  registry：kind=review 行=11 + 4 列 + src_path 全 '-' + 顶层 SKILL.md 存在
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SKILLS_ROOT="$(cd "$SKILL_ROOT/.." && pwd)"
SKILLMD="$SKILL_ROOT/SKILL.md"
CRIT="$(bash "$SCRIPT_DIR/rules-lookup.sh" path critical-rules)"
CRIT_D="$(bash "$SCRIPT_DIR/rules-lookup.sh" path critical-rules-discipline)"
SMB="$SKILL_ROOT/scripts/smart-merge-back.sh"
ICOMP="$SKILL_ROOT/lib/install-companion.sh"
REG="$SKILL_ROOT/config/step-baseline-registry.tsv"

REVIEWS="general-review code-quality-review test-quality-review security-review image-review content-quality-review documentation-review data-quality-review ui-quality-review release-review alignment-review"

PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); printf 'RL-%s PASS %s\n' "$1" "$2"; }
bad() { FAIL=$((FAIL+1)); printf 'RL-%s FAIL %s\n' "$1" "$2"; }

# RL-01 顶层 skill 数（仓模式精确 36；部署模式≥35 防宿主外部 skill 误报）
n="$(find "$SKILLS_ROOT" -mindepth 2 -maxdepth 2 -name SKILL.md | wc -l | tr -d ' ')"
if [ -f "$SKILL_ROOT/../CHANGELOG.md" ]; then
  [ "${n:-0}" -eq 36 ] && ok 01 "仓模式顶层 skill 数=$36" || bad 01 "仓模式顶层 skill 数=$n（应 36）"
else
  [ "${n:-0}" -ge 35 ] && ok 01 "部署模式顶层 skill 数=$n ≥35" || bad 01 "部署模式顶层 skill 数=$n（应 ≥35）"
fi

# RL-02 顶层 skill 目录各含 SKILL.md
miss=""
while IFS= read -r d; do [ -f "$d/SKILL.md" ] || miss="$miss $d"; done < <(find "$SKILLS_ROOT" -mindepth 1 -maxdepth 1 -type d)
[ -z "$miss" ] && ok 02 "顶层目录各含 SKILL.md" || bad 02 "缺 SKILL.md:$miss"

# RL-03 无二级 skill 目录
n2="$(find "$SKILLS_ROOT" -mindepth 3 -name SKILL.md | wc -l | tr -d ' ')"
has_pool=0; [ -d "$SKILL_ROOT/review-library" ] && has_pool=1
[ "${n2:-0}" -eq 0 ] && [ "$has_pool" -eq 0 ] && ok 03 "零二级 skill 目录、零 review-library 目录" || bad 03 "二级 SKILL.md=$n2 池目录=$has_pool（违反 Rule 133）"

# RL-04..RL-08 11 个 review skill 内容形态（先核存在，防假绿）
missing=""; for d in $REVIEWS; do [ -f "$SKILLS_ROOT/$d/SKILL.md" ] || missing="$missing $d"; done
if [ -n "$missing" ]; then
  bad 04 "11 review skill 顶层缺失:$missing"
  for i in 05 06 07 08; do bad "$i" "前置文件缺失，跳过"; done
else
  ok 04 "11 个 review skill 顶层在位"
  missfm=""; misso=""; missc=""; missh=""
  for d in $REVIEWS; do
    f="$SKILLS_ROOT/$d/SKILL.md"
    [ "$(grep -c '^name:' "$f" || true)" -ge 1 ] && [ "$(grep -c '^description:' "$f" || true)" -ge 1 ] || missfm="$missfm $d"
    [ "$(grep -c 'APPROVED' "$f" || true)" -ge 1 ] && [ "$(grep -c 'CHANGES_REQUESTED' "$f" || true)" -ge 1 ] && [ "$(grep -c 'Rule 43.1' "$f" || true)" -ge 1 ] || misso="$misso $d"
    c="$(grep -c '^- \[ \]' "$f" || true)"; [ "${c:-0}" -ge 10 ] || missc="$missc $d(${c:-0})"
    for h in '## 触发条件' '## 审查清单' '## 证据要求' '## 输出合约'; do
      hc="$(grep -c "$h" "$f" || true)"; [ "${hc:-0}" -ge 1 ] || missh="$missh $d:$h"
    done
  done
  [ -z "$missfm" ] && ok 05 "11 份 frontmatter 齐全" || bad 05 "frontmatter 缺失:$missfm"
  [ -z "$misso" ] && ok 06 "11 份输出合约三锚齐全" || bad 06 "输出合约锚缺失:$misso"
  [ -z "$missc" ] && ok 07 "11 份清单条目各 ≥10" || bad 07 "清单条目不足:$missc"
  [ -z "$missh" ] && ok 08 "11 份四要素标题齐全" || bad 08 "标题缺失:$missh"
fi

# RL-09 CRIT_D 42.2 四级检测锚
p="$(grep -c '顶层通用质量审核技能' "$CRIT_D" || true)"
q="$(grep -c '均未命中=缺口' "$CRIT_D" || true)"
r="$(grep -c '三级检测顺序' "$CRIT_D" || true)"
s="$(grep -c '无二级分类目录' "$CRIT_D" || true)"
[ "${p:-0}" -ge 1 ] && [ "${q:-0}" -ge 1 ] && [ "${r:-0}" -eq 0 ] && [ "${s:-0}" -ge 1 ] \
  && ok 09 "42.2 四级锚在位(顶层=$p/缺口=$q/三级=$r/无二级=$s)" \
  || bad 09 "42.2 四级锚漂移(顶层=$p/缺口=$q/三级=$r/无二级=$s)"

# RL-10 42.2 行内 11 技能名（先核 CRIT_D 存在再 grep）
if [ -f "$CRIT_D" ]; then
  line="$(grep '^42\.2 ' "$CRIT_D" || true)"
  # 42.2 用短名（general/code-quality/...），REVIEWS 带 -review 后缀，去后缀再核
  short_names="general code-quality test-quality security image content-quality documentation data-quality ui-quality release alignment"
  m=""; for d in $short_names; do printf '%s' "$line" | grep -q "$d" || m="$m $d"; done
  [ -z "$m" ] && ok 10 "42.2 行内 11 技能名齐全" || bad 10 "42.2 技能名缺失:$m"
else bad 10 "CRIT_D 不存在:$CRIT_D"; fi

# RL-11/12 alignment 锚（顶层路径）
f="$SKILLS_ROOT/alignment-review/SKILL.md"
if [ -f "$f" ]; then
  a="$(grep -c '写入前校验' "$f" || true)"; b="$(grep -c '未经一致性校验，不直接追加新内容' "$f" || true)"; c="$(grep -c '变更记录输出' "$f" || true)"
  [ "${a:-0}" -ge 2 ] && [ "${b:-0}" -eq 1 ] && [ "${c:-0}" -ge 1 ] && ok 11 "写入前校验闸门锚在位($a/$b/$c)" || bad 11 "写入前校验锚漂移($a/$b/$c)"
  a="$(grep -c '全文扫描' "$f" || true)"; b="$(grep -c '删除或归档' "$f" || true)"; c="$(grep -c '变更范围' "$f" || true)"
  [ "${a:-0}" -ge 1 ] && [ "${b:-0}" -ge 1 ] && [ "${c:-0}" -ge 1 ] && ok 12 "闸门深化三锚在位($a/$b/$c)" || bad 12 "闸门深化锚漂移($a/$b/$c)"
else bad 11 "alignment SKILL.md 缺失"; bad 12 "alignment SKILL.md 缺失"; fi

# RL-13 42.6.3 三要素 + 42.6.4 门指针
p="$(grep '^42\.6\.3 ' "$CRIT_D" | grep -c '三要素' || true)"
g="$(grep '^42\.6\.4 ' "$CRIT_D" | grep -c 'selftest-review-library.sh' || true)"
[ "${p:-0}" -ge 1 ] && [ "${g:-0}" -ge 1 ] && ok 13 "42.6.3 三要素+42.6.4 门指针在位($p/$g)" || bad 13 "42.6.x 锚漂移(三要素=$p/门指针=$g)"

# RL-14 install-companion 零池分发 + 通用遍历
a="$(grep -Ec 'review-library|pool' "$ICOMP" || true)"; b="$(grep -c 'for skill_dir in' "$ICOMP" || true)"
[ "${a:-0}" -eq 0 ] && [ "${b:-0}" -ge 1 ] && ok 14 "池分发已移除+通用遍历在位(池=$a/遍历=$b)" || bad 14 "池分发残留或遍历缺失(池=$a/遍历=$b)"

# RL-15 smart-merge-back 零池软链 + 委派 install-companion
a="$(grep -Ec 'review-library|install_pool_links|LINK-WARN' "$SMB" || true)"; b="$(grep -c 'install-companion.sh' "$SMB" || true)"
[ "${a:-0}" -eq 0 ] && [ "${b:-0}" -ge 1 ] && ok 15 "池软链已移除+委派在位(池=$a/委派=$b)" || bad 15 "池软链残留或委派缺失(池=$a/委派=$b)"

# RL-16 registry review 行
rows="$(awk -F'\t' '$2=="review"{n++; if(NF!=4||$4!="-") bad=1} END{print n+0":"(bad+0)}' "$REG")"
rv="${rows%%:*}"; bd="${rows##*:}"
m=""; for d in $REVIEWS; do grep -q "^$d	review	" "$REG" || m="$m $d"; done
if [ "${rv:-0}" -eq 11 ] && [ "${bd:-0}" -eq 0 ] && [ -z "$m" ]; then
  ok 16 "registry review 行=11 且 src_path 全 '-' 且顶层文件存在"
else bad 16 "registry 漂移(rows=$rv/badcol=$bd/missing=$m)"; fi

printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS+FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
