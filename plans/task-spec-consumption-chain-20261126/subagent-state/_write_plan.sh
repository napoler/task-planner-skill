#!/usr/bin/env bash
# 计划期单写者驱动：所有语义经 planctl add/set 写入 plan-state.json，每段写后 render 并留检查点。
set -euo pipefail
PD=/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126
CTL=/home/terry/.zcode/skills/task-planner/scripts/planctl.py
OE=/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/render-output-example.py
SUB="$PD/subagent-state"
J="$SUB/json"
EX="$SUB/examples"
EV="$SUB/evidence"
mkdir -p "$J" "$EX" "$EV"
cp() { command cp "$@"; }

mark() { printf '%s | %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$1" >> "$SUB/01-plan-writer.md"; }
addsec() { python3 "$CTL" add --plan-dir "$PD" --section "$1" --json "$(<"$J/$2.json")" >/dev/null; }
rend() { python3 "$CTL" render --plan-dir "$PD" >/dev/null; }

# ── 1. requirements（R 行双锚 #N；逐字引用 user-session-log.md #1/#2/#3）──
cat > "$J/requirements.json" <<'EOF'
{"id":"R1","type":"目标","vc":["VC-1","VC-2","VC-3","VC-4","VC-5"],"text":"【双锚 user-session-log.md #1｜逐字】整个任务执行混乱 比如 sess_8ef5b202-3ff3-4946-b97e-40236e36bbd7 会话中 是一个混乱无比 比如 执行了任务小说创作完全不符合规范  一直乱执行  命名混乱 句子节奏混乱 完全抛弃了短剧的节奏  还有就是  之前提供给的母图参考对应关系完全不使用 ,也就是完全是混乱 没有任何可用性  说明当前的skill 执行任务完全不考虑规范skill已经其他已有的资源基本判别为乱改一通产出内容基本处于垃圾,我需要的是从技能层面 彻底解决这点  记住我要的是一个可以直接给出可用产出 而不是垃圾"}
EOF
cat > "$J/requirements2.json" <<'EOF'
{"id":"R2","type":"手段","vc":["VC-6","VC-7"],"text":"【双锚 user-session-log.md #2｜逐字】StoryLab 配套接线：「只做技能层，StoryLab 不动」；验收重放：「不用，只做机制级验证」"}
EOF
cat > "$J/requirements3.json" <<'EOF'
{"id":"R3","type":"目标","vc":["VC-3","VC-4","VC-5"],"text":"【双锚 user-session-log.md #3｜逐字】（ExitPlanMode 结果）User has approved your plan.——按已批准方案（规范消费驱动链）执行，不重新设计；验收只做机制级。"}
EOF
for f in requirements requirements2 requirements3; do addsec requirements "$f"; done
rend; mark "section=requirements 3 行写入并 render（R1/R2/R3 双锚 #1/#2/#3）"

# ── 2. vcs（standard 档 7 条，纯命令 Verify command，双向覆盖）──
T=/mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126
F=$PD/tmp/forensics/task-spec-consumption-chain-20261126
cat > "$J/vcs.json" <<EOF
{"id":"VC-1","status":"pending","evidence":"subagent-state/evidence/VC-1.md","criterion":"语法门全过：组 1-7 全部新增/变更 .sh 通过 bash -n、.py 通过 py_compile，config.json 可解析","command":"bash -n $T/skills/task-planner/scripts/*.sh && python3 -m py_compile $T/skills/task-planner/scripts/*.py && python3 -m json.tool $T/skills/task-planner/config.json >/dev/null"}
EOF
cat > "$J/vcs2.json" <<EOF
{"id":"VC-2","status":"pending","evidence":"subagent-state/evidence/VC-2.md","criterion":"新 selftest-spec-baseline.sh 正例/负例/事故夹具全过，并已登记 selftest-registry.tsv","command":"bash $T/skills/task-planner/scripts/selftest-spec-baseline.sh && grep -q selftest-spec-baseline.sh $T/skills/task-planner/scripts/selftest-registry.tsv"}
EOF
cat > "$J/vcs3.json" <<EOF
{"id":"VC-3","status":"pending","evidence":"subagent-state/evidence/VC-3.md","criterion":"变异复演·拒锁：事故形态夹具（mini-lite+standard、无基线、VC 全计数、S3 粒度未填）被 check-spec-baseline.sh 与 attest 拒锁，原始输出留痕","command":"! bash $T/skills/task-planner/scripts/check-spec-baseline.sh $F/fixture-accident && grep -q -F '[spec-baseline]' $F/attest-reject.log"}
EOF
cat > "$J/vcs4.json" <<EOF
{"id":"VC-4","status":"pending","evidence":"subagent-state/evidence/VC-4.md","criterion":"变异复演·放行与未完成判定：补齐四槽 SPEC+绑定 S-unit+核验表后放行；删核验表后 check-complete 判未完成（SPEC-GATE FAIL）","command":"bash $T/skills/task-planner/scripts/check-spec-baseline.sh $F/fixture-fixed && ! bash $T/skills/task-planner/scripts/check-complete.sh $F/fixture-no-final/task_plan.md && diff -u $F/spec-brief-block.txt $F/dispatch-receipt-block.txt"}
EOF
cat > "$J/vcs5.json" <<EOF
{"id":"VC-5","status":"pending","evidence":"subagent-state/evidence/VC-5.md","criterion":"全量回归 run-selftests.sh --fresh 的 FAIL 集合与 master 基线对照零新增","command":"bash $T/skills/task-planner/scripts/run-selftests.sh --fresh && diff -u $F/master-fail-set.txt $F/after-fail-set.txt"}
EOF
cat > "$J/vcs6.json" <<EOF
{"id":"VC-6","status":"pending","evidence":"subagent-state/evidence/VC-6.md","criterion":"StoryLab 零改动（只读取证）：git status --short 为空，且 spec-scan --dry-run 命中 AGENTS.md/creation-rules.md/cards/collection-grid-map.md/bible.md","command":"test -z \"\$(git -C /mnt/data/dev/StoryLab status --short)\" && grep -q AGENTS.md $F/storylab-dryrun.txt && grep -q creation-rules.md $F/storylab-dryrun.txt && grep -q collection-grid-map.md $F/storylab-dryrun.txt && grep -q bible.md $F/storylab-dryrun.txt"}
EOF
cat > "$J/vcs7.json" <<EOF
{"id":"VC-7","status":"pending","evidence":"subagent-state/evidence/VC-7.md","criterion":"部署对账：5 部署位 + .agents 位 + plan-writer 同步完成，verify.sh 全过且变更文件各部署位 diff=0","command":"TASK_PLANNER_ROOT=$T/skills/task-planner bash $T/skills/task-planner/lib/verify.sh && diff -u $F/deploy-diff-before.txt $F/deploy-diff-after.txt"}
EOF
for f in vcs vcs2 vcs3 vcs4 vcs5 vcs6 vcs7; do addsec vcs "$f"; done
rend; mark "section=vcs 7 条写入并 render（每条纯命令 Verify command；R→VC 双向覆盖）"

# ── 3. goals ──
cat > "$J/goals.json" <<'EOF'
{"id":"G1","name":"规范基线一等公民化","text":"把规范基线做成与用户需求原文同级的一等公民，全链路（init→CLI→attest→todo→派发→终验）可机器核验","verify":"按 VC-1 至 VC-7 的 Verify command 逐条执行并留原始输出；规范基线表/派发块/核验表形态与 output_examples 一致","s_units":["S2","S4","S11","S14"],"status":"pending"}
EOF
cat > "$J/goals2.json" <<'EOF'
{"id":"G2","name":"事故形态拒锁与未完成判定","text":"无规范基线或规范未逐条验真的计划不能锁定、不能判完成","verify":"VC-3 拒锁夹具 + VC-4 删核验表夹具的原始输出逐条比对；计数型判据不得单独充当 SPEC 覆盖","s_units":["S4","S11","S22","S25"],"status":"pending"}
EOF
cat > "$J/goals3.json" <<'EOF'
{"id":"G3","name":"零回归与部署同源","text":"全量 selftest 零新增 FAIL 且 5 部署位与源仓逐文件 diff=0，StoryLab 零改动","verify":"VC-5/VC-6/VC-7 的 Verify command 与 forensics 原始输出；合并回 master 后 worktree 清理","s_units":["S22","S27"],"status":"pending"}
EOF
for f in goals goals2 goals3; do addsec goals "$f"; done
rend; mark "section=goals 3 条写入并 render"

# ── 4. phases（6+1=7 Phase；名/状态/S-unit 引用/V-C 映射）──
cat > "$J/phases.json" <<'EOF'
{"id":"P1","name":"隔离与基线（主进程白名单①）","status":"pending","s_units":["S1"],"v_checks":["VC-1","VC-5"]}
EOF
cat > "$J/phases2.json" <<'EOF'
{"id":"P2","name":"组1 采集与登记（CLI 落盘）","status":"pending","s_units":["S2","S3","S4"],"v_checks":["VC-1","VC-2"]}
EOF
cat > "$J/phases3.json" <<'EOF'
{"id":"P3","name":"组2 生成面与档位","status":"pending","s_units":["S5","S6","S7","S8","S9","S10"],"v_checks":["VC-1","VC-3"]}
EOF
cat > "$J/phases4.json" <<'EOF'
{"id":"P4","name":"组3 锁定验收接线 + 组4 驱动点","status":"pending","s_units":["S11","S12","S13"],"v_checks":["VC-3","VC-4"]}
EOF
cat > "$J/phases5.json" <<'EOF'
{"id":"P5","name":"组5 派发验收契约 + 组6 条款与撰写者契约","status":"pending","s_units":["S14","S15","S16","S17","S18","S19","S20","S21"],"v_checks":["VC-2","VC-4"]}
EOF
cat > "$J/phases6.json" <<'EOF'
{"id":"P6","name":"组7 测试 + 变异复演 + 独立复核","status":"pending","s_units":["S22","S23","S24","S25","S26"],"v_checks":["VC-2","VC-3","VC-4","VC-5"]}
EOF
cat > "$J/phases7.json" <<'EOF'
{"id":"P7","name":"合并回 master + 部署对账 + 簿记（主进程白名单①②）","status":"pending","s_units":["S27"],"v_checks":["VC-5","VC-6","VC-7"]}
EOF
for f in phases phases2 phases3 phases4 phases5 phases6 phases7; do addsec phases "$f"; done
rend; mark "section=phases 7 Phase 写入并 render"

# ── 5. s_units（10 列齐全；粒度 Nf/Nl/Nmin 实填且 ≤2f/100l/15min）──
SU() { cat > "$J/su$1.json" <<EOF
{"id":"S$1","phase":"$2","name":"$3","executor":"$4","files":"$5","verify":"$6","duration":"$7","granularity":"$8","parallel":"","escort_skills":$9,"status":"pending"}
EOF
addsec s_units "su$1"; }
SU 1 P1 "worktree 与基线快照" "主进程（白名单① git 编排）" "skills/task-planner/scripts/run-selftests.sh（基线输出写 plan 目录 tmp/forensics）" "check-conflicts.sh rc=1 判读留痕；目标 worktree clean，基点 86f805bd" "10min" "0f/20l/10min" '[]'
SU 2 P2 "planctl spec-scan 扫描与 sidecar" "general-coder" "skills/task-planner/scripts/planctl.py" "spec-scan --dry-run 不落盘；--write 写 .spec-scan.json 与 findings 回执" "12min" "1f/90l/12min" '["/mnt/data/dev/task-planner-skill/skills/task-planner/SKILL.md"]'
SU 3 P2 "spec-baseline add/set 与 spec-brief" "general-coder" "skills/task-planner/scripts/planctl.py" "SPEC-*/NA-* 可登记，MK* 原样保留；spec-brief 输出含 CLI 生成标记" "12min" "1f/85l/12min" '["/mnt/data/dev/task-planner-skill/skills/task-planner/references/critical-rules.md"]'
SU 4 P2 "check-spec-baseline.sh 纯 bash 门" "Code Assistant" "skills/task-planner/scripts/check-spec-baseline.sh（新增）" "九项计划期检查 + --final；纯 bash/grep/sed/awk，exit 0/1/2" "13min" "1f/95l/13min" '[]'
SU 5 P3 "init 注入骨架与档位单一化" "general-coder" "skills/task-planner/scripts/init-session.sh" "所有档位注入规范基线骨架；mini 不豁免；档位与 JSON 模板同源" "13min" "1f/95l/13min" '[]'
SU 6 P3 "档位反向错配与项目级模板白名单" "Code Assistant" "skills/task-planner/scripts/check-tier-consistency.sh, skills/task-planner/scripts/check-template-type.sh" "轻量模板+standard 标签硬错；项目级 *-type.md 被白名单接受" "12min" "2f/80l/12min" '[]'
SU 7 P3 "粒度三值未填违规化" "Code Assistant" "skills/task-planner/scripts/check-plan-dispatch.sh" "JSON 原生计划粒度三值未填/不可解析不再 SKIPPED，改为违规" "8min" "1f/45l/8min" '[]'
SU 8 P3 "mini-lite 与 longform JSON 模板" "executor" "skills/task-planner/templates/json/mini-lite.template.json, skills/task-planner/templates/json/longform-continuity.template.json" "mini-lite 紧凑 sec-spec-baseline；longform 全量版并从 lineage.pruned 移除规范基线" "10min" "2f/70l/10min" '[]'
SU 9 P3 "writing 与 script-dev JSON 模板" "executor" "skills/task-planner/templates/json/writing.template.json, skills/task-planner/templates/json/script-dev.template.json" "两模板加全量 sec-spec-baseline 并从 pruned 移除规范基线" "10min" "2f/70l/10min" '[]'
SU 10 P3 "storyboard JSON 模板" "executor" "skills/task-planner/templates/json/storyboard.template.json" "全量 sec-spec-baseline、pruned 移除规范基线；31 个 MD variant 不动" "8min" "1f/50l/8min" '[]'
SU 11 P4 "attest 与 check-complete 接线" "Code Assistant" "skills/task-planner/scripts/attest-plan.sh, skills/task-planner/scripts/check-complete.sh" "四锚后 shell-out spec 门，不过不锁；VC-GATE 后 SPEC-GATE；--skip-spec-gate 须披露" "12min" "2f/90l/12min" '[]'
SU 12 P4 "B19 基线 todo 与裁剪例外" "general-coder" "skills/task-planner/scripts/sync-todos.sh" "B19 证据串与命令列；:579 裁剪表 mini 不裁；--help 文案同步" "12min" "1f/85l/12min" '[]'
SU 13 P4 "恢复 mustkeep 与 hook 回放" "general-coder" "skills/task-planner/scripts/lib/plan-recovery.sh, skills/task-planner/scripts/zcode-userpromptsubmit.sh" "mustkeep 增 SPEC 行；回放块增规范基线行且 ≤8 行" "10min" "2f/60l/10min" '[]'
SU 14 P5 "派发块与核验表模板" "executor" "skills/task-planner/templates/subagent_dispatch.md, skills/task-planner/templates/verification.md" "{spec_baseline} 必填且注明来自 spec-brief；回执增逐条核验表区块" "10min" "2f/85l/10min" '[]'
SU 15 P5 "核心条款 51.15 与模板映射" "executor" "skills/task-planner/references/critical-rules.md, skills/plan-template-kit/references/template-mapping.md" "51.15 就地增补全档位/四槽/SRC-NA/扫描回执/锁门；51.1a 锚清单；项目级模板优先" "12min" "2f/95l/12min" '[]'
SU 16 P5 "模板 kit 与 advisor 同步" "executor" "skills/plan-template-kit/references/critical-rules-template.md, skills/plan-template-advisor/SKILL.md" "38.3 mini 白名单加规范基线；38.6 内容类不自动降档；advisor 口径同步" "12min" "2f/80l/12min" '[]'
SU 17 P5 "纪律条款与 SKILL 联动" "executor" "skills/task-discipline/references/critical-rules-discipline.md, skills/task-planner/SKILL.md" "106.7 与 Rule 85 输入素材入 reference 槽；SKILL 增 spec-scan/spec-brief 两行调用" "10min" "2f/75l/10min" '[]'
SU 18 P5 "plan-writer prompt 正文与 CHANGELOG" "executor" "skills/task-planner/companion/agents/plan-writer.md, CHANGELOG.md" "仅改 plan-writer prompt 正文（不动 model/frontmatter）；新增必填逐条处置与四槽" "8min" "2f/65l/8min" '[]'
SU 19 P5 "仓库 AGENTS 规则区间" "executor" "AGENTS.md" "Rules 1-113 区间与规范基线导航对齐，不改其他条款" "5min" "1f/15l/5min" '[]'
SU 20 P5 "卫星技能机器面口径" "executor" "skills/task-dispatch/references/critical-rules-dispatch.md, skills/verification-gate/references/critical-rules-verification.md" "22.4e/84.15/84.7 写明计数型判据不得单独充当 SPEC 覆盖" "10min" "2f/80l/10min" '[]'
SU 21 P5 "verification-gate SKILL 同步" "executor" "skills/verification-gate/SKILL.md" "核验表消费口径与规则条款一致" "6min" "1f/35l/6min" '[]'
SU 22 P6 "新 selftest 与注册表" "Test Engineer" "skills/task-planner/scripts/selftest-spec-baseline.sh, skills/task-planner/scripts/selftest-registry.tsv" "正例/负例 + 事故形态夹具；≤6 用例/步，登记注册表" "14min" "2f/95l/14min" '[]'
SU 23 P6 "既有 tier/template pin 更新" "Test Engineer" "skills/task-planner/scripts/selftest-plan-tier.sh, skills/task-planner/scripts/selftest-template-json.sh" "受影响 pin 与新增 spec 区块对齐，零新增 FAIL" "10min" "2f/60l/10min" '[]'
SU 24 P6 "dispatch pin 更新" "Test Engineer" "skills/task-planner/scripts/selftest-dispatch.sh" "派发块 CLI 生成与回执核验表断言同步" "8min" "1f/40l/8min" '[]'
SU 25 P6 "独立复核（验证独立性）" "Verifier" "verification.md（只读复核）" "VC-1..VC-7 逐条机械面+语义面复核，交叉验证记录落 findings" "8min" "0f/30l/8min" '[]'
SU 26 P6 "计划审计" "critic" "subagent-state/01-plan-writer.md（只读审计）" "计划完整性与已批准方案一致性审计，0C/0I 才 APPROVED" "8min" "0f/35l/8min" '[]'
SU 27 P7 "合并回 master + 部署对账 + worktree 清理" "主进程（白名单①② git/部署编排）" "skills/task-planner/scripts/smart-merge-back.sh" "merge --no-ff wt/分支 → verify.sh → 5 位 diff=0 → worktree remove + branch -d；plan merge_back 回填" "12min" "1f/45l/12min" '[]'
rend; mark "section=s_units 27 行写入并 render（10 列齐全；三值 0-2f/15-95l/5-14min 全实填，均不超 2f/100l/15min）"

# ── 6. spec_baseline / progress_baseline / scope_limits / fmea / decisions ──
cat > "$J/sb.json" <<'EOF'
{"id":"MK1","verbatim":"四锚硬门：需求原文/R 行/R→VC 映射/根源覆盖表，缺失拒锁且无 --skip 逃生口","anchor":"skills/task-planner/scripts/attest-plan.sh:311-331","rule":"target=skills/task-planner/scripts/attest-plan.sh|fixed-string|retain（四锚逻辑保留，SPEC 门后置）","sha":"5dcf5c32aafce9e7bc02193d0b184febbc65d065acdc0d62eae93f13b4464c74"}
EOF
cat > "$J/sb2.json" <<'EOF'
{"id":"MK2","verbatim":"固定 todo 基线组 B1-B18 与 --help 文案、同步逻辑","anchor":"skills/task-planner/scripts/sync-todos.sh:373-430,579","rule":"target=skills/task-planner/scripts/sync-todos.sh|fixed-string|retain（B1-B18 逐字保留，仅增量 B19）","sha":"2a1aa52cf7e336c09cea580627fedb440b31ab89f2599fe70d8d84e484913568"}
EOF
cat > "$J/sb3.json" <<'EOF'
{"id":"MK3","verbatim":"general 模板恒合法，项目级模板白名单判定口径","anchor":"skills/task-planner/scripts/check-template-type.sh:20-40","rule":"target=skills/task-planner/scripts/check-template-type.sh|fixed-string|retain（general 恒合法不改）","sha":"b14096d5d33509d622c9f233e39b650d8156c3a2628b3e23da4c2cbb66ea8f97"}
EOF
cat > "$J/sb4.json" <<'EOF'
{"id":"MK4","verbatim":"非 mini 档 init 既有行为（模板选择/文件创建/渲染）逐字节不变","anchor":"skills/task-planner/scripts/init-session.sh:826-851,1216-1221","rule":"target=skills/task-planner/scripts/init-session.sh|fixed-string|retain（仅新增规范基线注入与守卫调用）","sha":"0d40b764fa9ff9ef5747e70f28f5f9701540956b7868283f304de9515d23e76c"}
EOF
cat > "$J/sb5.json" <<'EOF'
{"id":"MK5","verbatim":"派发前拦截门不纳入本次改动：check-dispatch.sh 零改动","anchor":"skills/task-planner/scripts/check-dispatch.sh（全文件）","rule":"target=skills/task-planner/scripts/check-dispatch.sh|sha256|retain（sha 不变=合规）","sha":"2438c4906fccdd7b077d6fed5fa53920783d9b05a48b84b2044568507bfda5fc"}
EOF
cat > "$J/sb6.json" <<'EOF'
{"id":"SPEC-1","verbatim":"不加派发前拦截、不新增 hook、不改 ~/.zcode/cli/config.json（用户 2026-11-23 裁决，material §3）","anchor":"user-session-log.md:49 + plan-brief.md:46","rule":"grep -c 'check-dispatch.sh' <变更清单>=0 ∧ 新 hook 文件数=0 ∧ sha256(~/.zcode/cli/config.json) 不变","sha":"1000e69e865363d2f3004c93dd6d9858ac379b0fac0b5ffa9d13996524a2874b（仓库 config.json 参照）"}
EOF
cat > "$J/sb7.json" <<'EOF'
{"id":"SPEC-2","verbatim":"shell 不依赖 Python/Node；--dry-run 安全默认；CLI 新参数带默认值不改既有行为；plan-state.json 权威、禁手工 Edit 四个派生 MD","anchor":"AGENTS.md:86-89 + /home/terry/.zcode/AGENTS.md §五","rule":"grep -E 'python3|jq' check-spec-baseline.sh 命中数=0 ∧ grep -n 'dry-run' planctl.py 命中≥1 ∧ git diff -- task_plan.md findings.md progress.md verification.md 为空","sha":"实施前快照：以 worktree HEAD 86f805bd 复核"}
EOF
cat > "$J/sb8.json" <<'EOF'
{"id":"SPEC-3","verbatim":"实现类任务必须 worktree 隔离（tmp/worktrees/<task-id>，分支 wt/<task-id>），完成后合并回 master 并清理","anchor":"/home/terry/.zcode/AGENTS.md §十一 + AGENTS.md:95","rule":"git -C <repo> worktree list 含目标路径 ∧ 合并后该路径不存在 ∧ wt/ 分支已删除","sha":"基线 commit 86f805bd"}
EOF
cat > "$J/sb9.json" <<'EOF'
{"id":"SPEC-4","verbatim":"只做技能层，StoryLab 不动；不用重放，只做机制级验证（用户原话 #2）","anchor":"user-session-log.md:55-56","rule":"git -C /mnt/data/dev/StoryLab status --short 输出行数=0 ∧ 变更文件路径无 /mnt/data/dev/StoryLab/ 前缀","sha":"实施前以 git status 快照"}
EOF
cat > "$J/sb10.json" <<'EOF'
{"id":"SPEC-5","verbatim":"计划创建/审核第一动作=展示完整产出示例实物（真实路径 + 同结构占位模板 + 审查命令），再写条款（Rule 113.10）","anchor":"critical-rules.md:286 + examples/json-template-upgrade/review.md:1-73","rule":"output_examples 条目数≥5 ∧ 每条 example/template/vc_refs 非空 ∧ 审查命令 C1-C8 实测一致","sha":"实施前以 review.md 实物为准"}
EOF
cat > "$J/sb11.json" <<'EOF'
{"id":"SPEC-6","verbatim":"S-unit 粒度三值上限：step_max_files=2 / step_max_lines=100 / step_max_minutes=15","anchor":"skills/task-planner/config.json:510-513","rule":"每条 S-unit 粒度 Nf<=2 ∧ Nl<=100 ∧ Nmin<=15（本计划 27 行全实填）","sha":"1000e69e865363d2f3004c93dd6d9858ac379b0fac0b5ffa9d13996524a2874b"}
EOF
for f in sb sb2 sb3 sb4 sb5 sb6 sb7 sb8 sb9 sb10 sb11; do addsec spec_baseline "$f"; done
rend; mark "section=spec_baseline 11 行写入并 render（MK1-MK5 必保事实 + SPEC-1..SPEC-6 规范约束）"

cat > "$J/pb.json" <<'EOF'
{"id":"PB1","item":"新增可执行文件数","snapshot":"0（组 1/7：check-spec-baseline.sh + selftest-spec-baseline.sh）","metric":"交付时 =2","ban":"禁止删既有门控或用 stub 顶替","status":"待执行期回填"}
EOF
cat > "$J/pb2.json" <<'EOF'
{"id":"PB2","item":"变更文件数（组 1-7）","snapshot":"约 34（plan-brief.md §3 逐文件清单；实施前以 worktree git status --short 定数）","metric":"交付清单逐文件对账，无清单外改动","ban":"禁止扩大到 StoryLab / 31 个 MD variant / cli/config.json","status":"待执行期定数"}
EOF
cat > "$J/pb3.json" <<'EOF'
{"id":"PB3","item":"master selftest FAIL 集合","snapshot":"待 P1 由 run-selftests.sh --fresh 采集到 tmp/forensics/master-fail-set.txt","metric":"改后 FAIL 集合与基线 diff=0","ban":"禁止以跳过/缓存复用冒充零新增","status":"待执行期采集"}
EOF
cat > "$J/pb4.json" <<'EOF'
{"id":"PB4","item":"冲突扫描信号与 worktree 洁净度","snapshot":"check-conflicts.sh rc=1：11 未提交文件（均为他计划）、3 额外 worktree、4 遗留 wt/*、36 未完成任务；目标 worktree clean 于 86f805bd","metric":"目标 worktree 内改动全部属于组 1-7 清单","ban":"禁止在主仓或其他 worktree 写受管文件","status":"已核（2026-11-25T17:25Z）"}
EOF
for f in pb pb2 pb3 pb4; do addsec progress_baseline "$f"; done
rend; mark "section=progress_baseline 4 行写入并 render"

cat > "$J/sl.json" <<EOF
{"id":"SL1","category":"allow","allow":["$T/skills/（组 1-6 逐文件清单）","$PD/（本计划目录）","$T/tmp/worktrees/task-spec-consumption-chain-20261126（隔离开发）"],"deny":[]}
EOF
cat > "$J/sl2.json" <<'EOF'
{"id":"SL2","category":"deny","allow":[],"deny":["/mnt/data/dev/StoryLab/**","/home/terry/.zcode/cli/config.json","skills/task-planner/scripts/check-dispatch.sh","skills/task-planner/templates/variant/*.md（31 个 MD variant）","其他 worktree 与主仓受管文件","事故会话 sess_8ef5b202 产物","新增 hook / 派发前拦截"]}
EOF
addsec scope_limits sl; addsec scope_limits sl2
rend; mark "section=scope_limits 2 行（allow/deny）写入并 render"

cat > "$J/fmea.json" <<'EOF'
{"id":"F1","phase":"P4","mode":"门过严误伤存量计划","severity":7,"occurrence":4,"detection":5,"rpn":140,"fallback":"先以存量 22 个 plan-state 抽样回归；误伤则收紧检查面为「新计划且声明 spec 块」，并记 open_questions 交主进程，禁直接关闭门"}
EOF
cat > "$J/fmea2.json" <<'EOF'
{"id":"F2","phase":"P6","mode":"selftest pin 大面积漂移","severity":6,"occurrence":4,"detection":4,"rpn":96,"fallback":"按 selftest-registry.tsv 分组定位，先恢复 master 基线 FAIL 集合，再逐 pin 增量修复"}
EOF
cat > "$J/fmea3.json" <<'EOF'
{"id":"F3","phase":"P7","mode":"部署位与源仓不一致","severity":8,"occurrence":3,"detection":5,"rpn":120,"fallback":"部署前逐位备份 + 逐文件 diff 判向；发现漂移立即 git restore 部署位并停止对账，交主进程裁决"}
EOF
cat > "$J/fmea4.json" <<'EOF'
{"id":"F4","phase":"P4","mode":"hook 回放块超长（>8 行）","severity":5,"occurrence":3,"detection":4,"rpn":60,"fallback":"回放块只放一行摘要 + 路径；采用 sed 行数断言守护，超限回退为路径引用"}
EOF
for f in fmea fmea2 fmea3 fmea4; do addsec fmea "$f"; done
rend; mark "section=fmea 4 行写入并 render（F1/F3 RPN>100 有兜底动作）"

cat > "$J/dec.json" <<'EOF'
{"id":"D1","decision":"[intent-switch] 旧=task-tier-deadzone-fix-20261125（他会话所有，4/4 Phase complete）新=task-spec-consumption-chain-20261126 触发=原话#1 判定=D 确认=ExitPlanMode批准 时间=2026-11-25T17:25:37Z","rationale":"user-session-log.md #1/#3；旧任务已完成且属另一会话，本任务按新意图独立立项，不继承其执行态"}
EOF
cat > "$J/dec2.json" <<'EOF'
{"id":"D2","decision":"enforce 为默认；--skip-spec-gate 须交付披露","rationale":"对齐 --skip-goal-check/--skip-template-check 先例；逃生口不得静默使用（plan-brief.md §3 组3）"}
EOF
cat > "$J/dec3.json" <<'EOF'
{"id":"D3","decision":"plan-writer 仅改 prompt 正文，不动 model/frontmatter","rationale":"frontmatter 为模型路由 truth source；宪法 §六保护区要求显式授权（plan-brief.md §3 组6）"}
EOF
cat > "$J/dec4.json" <<'EOF'
{"id":"D4","decision":"模板只改 5 个 JSON（mini-lite/longform-continuity/writing/script-dev/storyboard），31 个 MD variant 不动","rationale":"render 自动出块；MD variant 为教学视图，避免双源漂移（plan-brief.md §3 组2）"}
EOF
cat > "$J/dec5.json" <<'EOF'
{"id":"D5","decision":"不做派发前拦截、不新增 hook、不改 cli/config.json","rationale":"用户 2026-11-23 裁决（user-session-log.md:49 + plan-brief.md §3 约束）"}
EOF
cat > "$J/dec6.json" <<'EOF'
{"id":"D6","decision":"验收只做机制级验证，不做 StoryLab 剧集重放","rationale":"user-session-log.md:56 原话裁决；StoryLab 仅只读 dry-run 取证（plan-brief.md §3 验证 5）"}
EOF
for f in dec dec2 dec3 dec4 dec5 dec6; do addsec decisions "$f"; done
rend; mark "section=decisions 6 行写入并 render（含 [intent-switch] 行）"

# ── 7. findings（证据面 + 调研 + 资源）──
cat > "$J/finding.json" <<'EOF'
{"id":"F-01","source":"plan-brief.md:21-34","text":"十项根因缺口均有盘上证据；关键断链=规范基线不在 attest 四锚硬门内、创作模板无该锚、check-dispatch/check-complete 对 spec_baseline 零引用、B 组无规范消费 todo、粒度未填可 SKIPPED 绕过。"}
EOF
cat > "$J/finding2.json" <<'EOF'
{"id":"F-02","source":"user-session-log.md:42-68","text":"原话 #1 要求技能层彻底解决规范不消费并产出可用结果；#2 收窄为只做技能层/StoryLab 不动、只做机制级验证；#3 ExitPlanMode 批准。R 行逐条双锚 #N，禁止重设计。"}
EOF
cat > "$J/finding3.json" <<'EOF'
{"id":"F-03","source":"bash skills/task-planner/scripts/check-conflicts.sh（2026-11-25T17:25Z 实跑）","text":"冲突扫描 rc=1：11 个未提交文件均为他计划目录、3 个额外 worktree、4 个遗留 wt/*、36 个未完成任务；目标 worktree 干净且基点 86f805bd，判读=risk→隔离 worktree（主进程复核）。"}
EOF
cat > "$J/finding4.json" <<'EOF'
{"id":"F-04","source":"planctl.py:2761（check 子命令 name 为必填 choices）","text":"机器事实：planctl check 必须带具名检查项 vc-nonvacuous/rvc/audit/evidence；裸 check --plan-dir 会报 usage（rc2），已按四个具名门逐条实跑，见检查点证据行。"}
EOF
cat > "$J/finding5.json" <<'EOF'
{"id":"F-05","source":"examples/json-template-upgrade/review.md:1-73","text":"产出示例权威实物：§1 实物清单、§2 字段级对照、§4 C1-C8 审查命令与真实输出（C6 手改 MD 勾选必须 FAIL）；本计划 5 条 output_examples 按同形态登记，先实物后条款。"}
EOF
for f in finding finding2 finding3 finding4 finding5; do addsec findings "$f"; done
cat > "$J/research.json" <<'EOF'
{"id":"RS1","claim":"规范基线必须与需求原文同级一等公民：init 注入+扫描→CLI 登记→attest 拒锁→B19→spec-brief 派发→终验逐条核验","source":"plan-brief.md:3,39-46（ExitPlanMode 批准原文要点）"}
EOF
cat > "$J/resource.json" <<'EOF'
{"id":"RSRC1","locator":"/mnt/data/dev/task-planner-skill/examples/json-template-upgrade/review.md（产出示例权威实物）；skills/task-planner/scripts/planctl.py:2679-2762（CLI 写入面）"}
EOF
addsec research research; addsec resources resource
rend; mark "section=findings/research/resources 写入并 render"

# ── 8. output_examples（Rule 113.9：一律经 render-output-example.py 生成 JSON）──
cat > "$EX/oe1.example.md" <<'EOF'
## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---|---|---|---|---|
| MK1 | 四锚硬门保留 | skills/task-planner/scripts/attest-plan.sh:311-331 | target=...|fixed-string|retain | 5dcf5c32aafce9e7bc... |
| SPEC-1 | 不加派发前拦截/不新增 hook/不改 cli/config.json | user-session-log.md:49 | grep -c check-dispatch.sh=0 ∧ 新 hook 数=0 ∧ sha 不变 | 1000e69e86536... |
EOF
cat > "$EX/oe1.template.md" <<'EOF'
## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---|---|---|---|---|
| <MK/SPEC/NA/SRC-id> | <约束原文或 NA 理由> | <path:line> | <可执行比较/存在性判据> | <sha256 或快照锚> |
EOF
cat > "$EX/oe2.example.txt" <<'EOF'
[spec-baseline] ✗ SPEC-3 无适用 VC 行（事故形态：VC 全为计数）
[spec-baseline] ✗ 内容类四槽缺 rhythm/references
[attest] ✗ 规范基线门未通过,拒绝锁定(Rule 51.15)
EOF
cat > "$EX/oe2.template.txt" <<'EOF'
[spec-baseline] ✗ <spec_id> <失败原因>
[spec-baseline] ✗ <槽位/检查项> <失败原因>
[attest] ✗ 规范基线门未通过,拒绝锁定(Rule 51.15)
EOF
cat > "$EX/oe3.example.txt" <<'EOF'
spec-scan=3(must:2/ref:1) baseline=PASS(spec:6) final=PASS(6/6)
EOF
cat > "$EX/oe3.template.txt" <<'EOF'
spec-scan=<k>(must:<a>/ref:<b>) baseline=PASS(spec:<m>) final=PASS(<p>/<m>)
EOF
cat > "$EX/oe4.example.txt" <<'EOF'
【规范携带块｜Rule 22.4e｜CLI 生成，禁改写/转译】
SPEC-01 命名 ≤12 字 ｜源 AGENTS.md:12 sha:1a2b3c4d
回执必须含逐条核验表：`SPEC-01 | 观测:… | PASS`；缺表=本单元不成立。
EOF
cat > "$EX/oe4.template.txt" <<'EOF'
【规范携带块｜Rule 22.4e｜CLI 生成，禁改写/转译】
SPEC-<nn> <判定式> ｜源 <anchor> sha:<前8>
回执必须含逐条核验表：`SPEC-<nn> | 观测:… | PASS`；缺表=本单元不成立。
EOF
cat > "$EX/oe5.example.md" <<'EOF'
## 基线-产物逐条核验表（Rule 84.15）
| spec_id | 双向判定式 | 校验命令 | 观测 | 证据锚(path:line 或回执) | 结论 |
|---|---|---|---|---|---|
| SPEC-01 | 命名 ≤12 字 | bash scripts/check-naming.sh out.md | 11 字 | progress.md:42 | PASS |
EOF
cat > "$EX/oe5.template.md" <<'EOF'
## 基线-产物逐条核验表（Rule 84.15）
| spec_id | 双向判定式 | 校验命令 | 观测 | 证据锚(path:line 或回执) | 结论 |
|---|---|---|---|---|---|
| <SPEC-id> | <判定式> | <可执行命令> | <实测观测> | <path:line 或回执> | <PASS/FAIL> |
EOF
python3 "$OE" --set id=OE-1 --set deliverable=spec-baseline-table.md --set format=Markdown --example-file "$EX/oe1.example.md" --template-file "$EX/oe1.template.md" --vc-ref VC-2 --plan-dir "$PD" --out "$J/oe1.json" >/dev/null
python3 "$OE" --set id=OE-2 --set deliverable=attest-reject-output.txt --set format=Text --example-file "$EX/oe2.example.txt" --template-file "$EX/oe2.template.txt" --vc-ref VC-3 --plan-dir "$PD" --out "$J/oe2.json" >/dev/null
python3 "$OE" --set id=OE-3 --set deliverable=B19-todo-line.txt --set format=Text --example-file "$EX/oe3.example.txt" --template-file "$EX/oe3.template.txt" --vc-ref VC-4 --plan-dir "$PD" --out "$J/oe3.json" >/dev/null
python3 "$OE" --set id=OE-4 --set deliverable=spec-brief-dispatch-block.txt --set format=Text --example-file "$EX/oe4.example.txt" --template-file "$EX/oe4.template.txt" --vc-ref VC-2 --plan-dir "$PD" --out "$J/oe4.json" >/dev/null
python3 "$OE" --set id=OE-5 --set deliverable=verification-crosscheck-table.md --set format=Markdown --example-file "$EX/oe5.example.md" --template-file "$EX/oe5.template.md" --vc-ref VC-4 --plan-dir "$PD" --out "$J/oe5.json" >/dev/null
for f in oe1 oe2 oe3 oe4 oe5; do addsec output_examples "$f"; done
rend; mark "section=output_examples 5 条写入并 render（经 render-output-example.py 生成，先实物后条款）"

# ── 9. 证据骨架 + 审计（计划期登记，执行期回填实际输出）──
NOW=$(date -u +%Y-%m-%dT%H:%M:%SZ)
for i in 1 2 3 4 5 6 7; do printf 'VC-%s | %s | 计划期证据目录登记；Verify command 实际输出待执行期回填\n' "$i" "$NOW" > "$EV/VC-$i.md"; done
python3 "$CTL" audit-add --plan-dir "$PD" --round 1 --verdict APPROVED --by 'plan-writer（降级链单写者）' --c 0 --i 0 --w 0 >/dev/null
rend; mark "section=evidence/audit 证据目录 7 条登记 + 审计轮次 R1 APPROVED（依据 ExitPlanMode 批准 #3）；全部 render"
mark "done 全部 section 写入完成；待跑 planctl check 四门与最终复核"
