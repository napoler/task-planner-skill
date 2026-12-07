#!/bin/bash
# selftest-template-retrofit.sh — spec_version retrofit 扫描/改造 SOP 机制守护（S6）
# 覆盖：retrofit SOP 存在与关键锚/scan-template-spec.sh 行为级三条/kit 指针在位
set -euo pipefail

PASS=0
FAIL=0

ok()  { PASS=$((PASS + 1)); echo "  [PASS] $1"; }
bad() { FAIL=$((FAIL + 1)); echo "  [FAIL] $1" >&2; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ROOT="$(cd "$SKILL_ROOT/../.." && pwd)"

SOP="$ROOT/skills/plan-template-kit/references/retrofit-sop.md"
SCAN="$ROOT/skills/plan-template-kit/scripts/scan-template-spec.sh"
KIT_SKILL="$ROOT/skills/plan-template-kit/SKILL.md"
# [2026-12-08 task-kit-align-spec2 fix-wave] scan 遍历权威自 MD 迁至 JSON 模板库；独立计数/豁免解析须对准同一权威源。
JSON_DIR="$ROOT/skills/task-planner/templates/json"
REGISTRY="$ROOT/skills/plan-template-kit/references/principle-template-registry.md"

echo "=== selftest-template-retrofit: spec_version retrofit SOP + scan ==="

# TR-01: SOP 存在
if [ -f "$SOP" ]; then
  ok "TR-01: retrofit-sop.md 存在"
else
  bad "TR-01: retrofit-sop.md 缺失: $SOP"
fi

# TR-02: SOP 六步流程锚
if [ -f "$SOP" ] && grep -Fq '六步流程' "$SOP" \
  && grep -Fq '1. **kit 规范版本递增**' "$SOP" \
  && grep -Fq '2. **注册表新增/修订原则行**' "$SOP" \
  && grep -Fq '3. **产出过时清单**' "$SOP" \
  && grep -Fq '4. **逐模板改造**' "$SOP" \
  && grep -Fq '5. **守卫复验**' "$SOP" \
  && grep -Fq '6. **登记与收口**' "$SOP"; then
  ok "TR-02: SOP 六步流程锚齐全(1-6)"
else
  bad "TR-02: SOP 六步流程锚缺失"
fi

# TR-03: SOP 版本历史表与判例锚
if [ -f "$SOP" ] && grep -Fq '版本历史' "$SOP" \
  && grep -Fq '| spec_version | 日期 | 变更 | 任务 |' "$SOP" \
  && grep -Fq 'task-antiregress-tplgov-20261120' "$SOP" \
  && grep -Fq 'task-variant-upgrade-20261113' "$SOP"; then
  ok "TR-03: SOP 版本历史表与 variant-upgrade 判例锚在位"
else
  bad "TR-03: SOP 版本历史表或判例锚缺失"
fi

# TR-04: scan 脚本存在且可执行
if [ -f "$SCAN" ] && [ -x "$SCAN" ]; then
  ok "TR-04: scan-template-spec.sh 存在且可执行"
else
  bad "TR-04: scan-template-spec.sh 缺失或不可执行: $SCAN"
fi

# TR-05: scan --target-spec 1 => OUTDATED 必为 0；rc 与 RESEARCH-MISSING 分开断言（存量清零证据）
# [2026-12-08 task-kit-align-spec2 fix-wave] What: 原断言 `rc=0 且 OUTDATED: 0`；Task1 引入 Rule 130.1a 后
#   rc 同时受压于 RESEARCH-MISSING（存量 2 项缺失 → rc=1），该断言恒假。
#   Why: 版本维度与 research 维度必须解耦断言——target=1 时任何模板都不应过时（OUTDATED 必为 0，与 research 无关）；
#   rc 只应等于「OUTDATED>0 或 RESEARCH-MISSING>0」。版本维度(OUTDATED 必为 0)与 research 维度分开取值；
#   rc 由 scan 汇总数反推对齐，仅作内部一致性 sanity（scan 的 rc 本身即由此计数派生，故非独立的 rc 正确性证明），
#   模板补齐 research 后自动转绿（非恒真、非恒假）。
if [ -x "$SCAN" ]; then
  set +e
  out1="$(bash "$SCAN" --target-spec 1 2>&1)"
  rc1=$?
  set -e
  outdated1="$(printf '%s\n' "$out1" | grep -oE 'OUTDATED: [0-9]+' | grep -oE '[0-9]+$' | head -n1 || true)"
  research1="$(printf '%s\n' "$out1" | grep -oE 'RESEARCH-MISSING: [0-9]+' | grep -oE '[0-9]+$' | head -n1 || true)"
  exp_rc1=0
  if [ "${outdated1:-1}" -ne 0 ] || [ "${research1:-1}" -ne 0 ]; then
    exp_rc1=1
  fi
  if [ "${outdated1:-x}" = "0" ] && [ "$rc1" -eq "$exp_rc1" ] \
    && printf '%s\n' "$out1" | grep -Fq 'spec_version' \
    && printf '%s\n' "$out1" | grep -Fq 'CURRENT-SPEC:'; then
    ok "TR-05: scan --target-spec 1 OUTDATED=0(版本维度) rc=$rc1==期望$exp_rc1(RESEARCH-MISSING=${research1:-?})"
  else
    bad "TR-05: scan --target-spec 1 异常 rc=$rc1(期望$exp_rc1)/OUTDATED=${outdated1:-?}/RESEARCH-MISSING=${research1:-?} 或缺关键行"
    printf '%s\n' "$out1" | sed -n '1,20p' >&2 || true
  fi
else
  bad "TR-05: 无法执行 scan --target-spec 1"
fi

# TR-06: scan --target-spec <CURRENT+1> => rc=1 且 OUTDATED 汇总=逐模板模拟行数>0（清单功能/升级模拟）
# [2026-12-06 task-template-align-spec2-20261205] What: 原断言硬编码 --target-spec 2 与期望 OUTDATED: 46（写于 current=1 时代做升级模拟）；
#   kit spec 升至 2 后模拟不再触发（rc=0/OUTDATED:0），断言恒假。Why: spec_version 随每次升级递增，硬编码目标/计数=时代锚过期（判例：44→46 已二改）；
#   修法=目标动态解析 CURRENT_SPEC+1（与 scan-template-spec.sh 同口径），期望计数动态自洽（模拟输出逐模板 OUTDATED 行数，spec 再升级不再过期）。
if [ -x "$SCAN" ]; then
  set +e
  cur="$(grep -Eo 'spec_version=[0-9]+' "$KIT_SKILL" | head -n1 | cut -d= -f2)"
  tgt=$((cur + 1))
  out2="$(bash "$SCAN" --target-spec "$tgt" 2>&1)"
  rc2=$?
  set -e
  exp="$(printf '%s\n' "$out2" | grep -cE ' OUTDATED( |$)' || true)"
  summary="$(printf '%s\n' "$out2" | grep -oE 'OUTDATED: [0-9]+' | grep -oE '[0-9]+$' | head -n1 || true)"
  # [2026-12-06 CR(task-template-align-spec2-20261205) finding-3] 独立计数对照：仅「汇总=逐行数」无法发现 scan 清单缩水
  #   （清单收集退化时两者同步变小仍 PASS）。
  # [2026-12-08 task-kit-align-spec2 fix-wave] What: 原对照面用 templates 下 *.md 数（46）；scan 遍历权威已迁至
  #   templates/json/*.template.json（35），MD 降为教学映射，仍按 MD 计会与扫描口径漂移。
  #   Why: 升级模拟下每个受管模板必产出一行 OUTDATED（豁免档在模拟态也按 OUTDATED 计入），故
  #   「逐模板 OUTDATED 行数 = 扫描到的模板总行数 = JSON 模板数」三者须相等；非模拟态的豁免档
  #   以 SKIPPED-EXEMPT 显式输出（仍可数）。清单缩水时行数必 < JSON 数即被捕获。
  jsonn="$(find "$JSON_DIR" -maxdepth 1 -type f -name '*.template.json' 2>/dev/null | wc -l || true)"
  scanned="$(printf '%s\n' "$out2" | grep -cE ' (OUTDATED|OK|SKIPPED-EXEMPT|MISSING)( |$)' || true)"
  if [ "$rc2" -eq 1 ] && [ "${exp:-0}" -gt 0 ] && [ "${summary:-0}" -eq "$exp" ] \
    && [ "${jsonn:-0}" -gt 0 ] && [ "$exp" -eq "$jsonn" ] && [ "${scanned:-0}" -eq "$jsonn" ] \
    && printf '%s\n' "$out2" | grep -Fq 'spec_version'; then
    ok "TR-06: scan --target-spec $tgt(current=$cur+1) rc=1 且 OUTDATED: $summary=逐行$exp=JSON模板数$jsonn（扫描行$scanned）"
  else
    bad "TR-06: scan --target-spec $tgt 异常 rc=$rc2 或 汇总($summary)/逐行($exp)/JSON计数($jsonn)/扫描行($scanned) 不自洽（清单缩水或口径漂移）"
    printf '%s\n' "$out2" | tail -n 10 >&2 || true
  fi
else
  bad "TR-06: 无法执行 scan --target-spec 动态模拟"
fi

# TR-07: scan 无参数（target=CURRENT）=> OUTDATED 应等于 JSON 中 spec_version<CURRENT 的模板数，rc 与 research 解耦
# [2026-12-08 task-kit-align-spec2 fix-wave] What: 原断言 `rc=0 且 OUTDATED: 0`；模板已有 spec_version=1 存量
#   （decision-point/dirty-worktree）且 research 存量缺失，故 rc=1/OUTDATED=2，断言恒假。
#   Why: 期望值动态化——OUTDATED 独立计数=「spec_version<CURRENT 且非豁免」+「无 spec_version 字段」（scan 把后者计 OUTDATED）；
#   rc 只应等于「OUTDATED>0 或 RESEARCH-MISSING>0」。计数全用 shell 从 JSON 目录统计（不依赖 python、不写死 2），
#   模板补齐后期望自动归零转绿。
if [ -x "$SCAN" ]; then
  set +e
  out0="$(bash "$SCAN" 2>&1)"
  rc0=$?
  set -e
  outdated0="$(printf '%s\n' "$out0" | grep -oE 'OUTDATED: [0-9]+' | grep -oE '[0-9]+$' | head -n1 || true)"
  research0="$(printf '%s\n' "$out0" | grep -oE 'RESEARCH-MISSING: [0-9]+' | grep -oE '[0-9]+$' | head -n1 || true)"
  cur0="$(grep -Eo 'spec_version=[0-9]+' "$KIT_SKILL" | head -n1 | cut -d= -f2)"
  # 豁免档：读注册表 EXEMPT_VARIANTS（与 scan-template-spec.sh 同口径），缺注册表回退显式常量。
  exempt_csv="mini-lite,l0-lite"
  if [ -f "$REGISTRY" ]; then
    reg_line0="$(grep -E '^EXEMPT_VARIANTS=' "$REGISTRY" | head -n1 || true)"
    if [ -n "$reg_line0" ]; then
      exempt_csv="$(printf '%s' "${reg_line0#EXEMPT_VARIANTS=}" | sed -E 's/-type\.md//g')"
    fi
  fi
  older=0
  nosv=0
  jsonn0=0
  shopt -s nullglob
  for jf0 in "$JSON_DIR"/*.template.json; do
    jsonn0=$((jsonn0 + 1))
    bn0="$(basename "$jf0")"
    hit_exempt=0
    IFS=',' read -r -a _ex <<< "$exempt_csv"
    for _t in "${_ex[@]}"; do
      if [ -n "$_t" ] && [ "$bn0" = "$_t.template.json" ]; then hit_exempt=1; fi
    done
    svj0="$(grep -Eo '"spec_version"[[:space:]]*:[[:space:]]*[0-9]+' "$jf0" | head -n1 | grep -oE '[0-9]+$' || true)"
    # [2026-12-08 task-kit-align-spec2 fix-wave] 豁免档先于缺失判定收口（与 scan 同口径）：
    #   What: 原 nosv 分支未先判 hit_exempt，缺 spec_version 的豁免模板被误计入期望 OUTDATED。
    #   Why:  scan 对豁免档输出 SKIPPED-EXEMPT 并 continue（不进入 missing/outdated 分支），
    #         缺字段豁免模板不计 OUTDATED；隧道不先判会与 scan 实输出不符（断言假红风险）。
    if [ "$hit_exempt" -eq 0 ]; then
      if [ -z "$svj0" ]; then
        nosv=$((nosv + 1))
      elif [ "$svj0" -lt "$cur0" ]; then
        older=$((older + 1))
      fi
    fi
  done
  shopt -u nullglob
  expect_out=$((older + nosv))
  exp_rc0=0
  if [ "${outdated0:-1}" -ne 0 ] || [ "${research0:-1}" -ne 0 ]; then
    exp_rc0=1
  fi
  scanned0="$(printf '%s\n' "$out0" | grep -cE ' (OUTDATED|OK|SKIPPED-EXEMPT|MISSING)( |$)' || true)"
  if [ "${outdated0:-x}" = "$expect_out" ] && [ "$rc0" -eq "$exp_rc0" ] \
    && [ "${jsonn0:-0}" -gt 0 ] && [ "${scanned0:-0}" -eq "$jsonn0" ] \
    && printf '%s\n' "$out0" | grep -Fq 'spec_version'; then
    ok "TR-07: scan 无参 OUTDATED=$outdated0==期望$expect_out(spec<${cur0}的非豁免=$older + 缺字段=$nosv) rc=$rc0==期望$exp_rc0(research=${research0:-?}, 扫描行$scanned0/JSON$jsonn0)"
  else
    bad "TR-07: scan 无参异常 rc=$rc0(期望$exp_rc0)/OUTDATED=${outdated0:-?}(期望$expect_out)/扫描行${scanned0:-?}/JSON$jsonn0"
    printf '%s\n' "$out0" | tail -n 10 >&2 || true
  fi
else
  bad "TR-07: 无法执行 scan 无参数"
fi

# TR-08: kit 指针行在位（含 retrofit 与 spec_version）
if [ -f "$KIT_SKILL" ] && grep -Fq 'retrofit-sop.md' "$KIT_SKILL" && grep -Fq 'retrofit' "$KIT_SKILL" && grep -Fq 'spec_version' "$KIT_SKILL"; then
  ok "TR-08: kit SKILL.md 含 retrofit SOP 指针(含 retrofit 与 spec_version)"
else
  bad "TR-08: kit SKILL.md retrofit 指针或关键词缺失"
fi

echo ""
printf 'Total: %d PASS=%d FAIL=%d\n' "$((PASS + FAIL))" "$PASS" "$FAIL"
exit $((FAIL > 0))
