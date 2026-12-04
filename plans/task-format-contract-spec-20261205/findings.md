<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-format-contract-spec-20261205

- task_id: `task-format-contract-spec-20261205`
- 时间: created_at=2026-12-04T17:48:10Z / updated_at=2026-12-04T19:07:03Z

## Requirements
- 用户原话(2026-12-05)："连最基本的 id都是混乱的"；"最大的问题应该没有使用py+json"；"没有将规范加载到skill创作初期,也就是 skill.md 没有直接加载固定规范 这种核心内容不能依赖模型惰性加载…必须在加载skill初期就引入确保执行的可信"；判例："门要求 S-unit 行以 | S<数字> | 开头，我用了 SU1。改成 S1"

## Findings
| id | text | source | tags |
|---|---|---|---|
| F1 | 根因确认：S-unit ID 契约（纯数字）仅存于门正则（check-plan-dispatch.sh:269 POSIX ERE、check-spec-baseline.sh:325 awk、check-dispatch.sh 多处 grep -oE）与 selftest-conclusion-discipline.sh:23 维护注记；主 SKILL.md 99 行零提及；references 全惰性加载无触发锚→模型首轮发明 SU1→门拒锁返工。门 fail-closed 语义本身正确，缺陷=契约加载期不可见+契约数据未 JSON 化 |  | root-cause |
| F2 | 判例×2（check 门活体抓虫）：①sync 用 re.sub 的 repl 传区块文本，esc() 的 \｜ 被当正则转义吃掉→嵌入段损坏 sha 不匹配（check FAIL 拦截）；修复=位置切片替换。②atomic_write mkstemp 默认 0644 丢 install-stub.sh 执行位（git mode change 100755→644 暴露）；修复=os.stat 原 mode chmod 到 tmp。两 bug 均由本任务自建的 check 门/提交检查捕获——机制自身有效性活体证明 |  | lesson, gate-catch |
| F3 | lean-refine 完成：2 处安全精简（selftest 未用变量 JSON/CHECK_SH/good_rc 删除；check() 复用 expect_sha 消除重复），四步验证链每步全绿，报告 plans/task-format-contract-spec-20261205/lean-refine-report.md（E1/E2/E3 齐） |  | lean-refine |
| F4 | [analysis-delegation:PASS] Explore 子代理=契约散布全量盘点（11 类契约清单+run-selftests 调 py 先例确认），executor 子代理=锚修正+sync+门+selftest 机械执行；回执证据=两子代理产出经主进程 Read/实跑复核（check 4/4+selftest 6/6 主进程复跑） |  | analysis-delegation |
| F5 | [sp-os-receipt] brainstorming -> plan-state.json#D1（设计决策条目=承接物；设计空间被用户三点裁决收敛，独立 spec 文档不适用） |  | sp-receipt |
| F6 | [rootcause-followup:PASS] 线索包已落盘：根因（F1）机制化修复=Rule 128 四点同步；判例回放证明门有效——锚 skills/task-planner/scripts/selftest-format-contract.sh:1（FC-03 SU1 拒锁）+ skills/task-planner/SKILL.md:13（加载面区块）+ skills/task-planner/spec/format-contracts.json:1（权威源） |  | rootcause |
| F7 | [align-final:PASS] 对齐清单：①skill 源码面 SKILL.md/lib/references×2 ②新增 spec/+scripts×3 ③根文档 AGENTS.md×2+CLAUDE.md×1+SKILL.md 纪元×4 ④部署位五处薄壳实测在位（zcode L16） ⑤主仓侧 check 4/4+selftest 6/6 复验；零丢弃 |  | align-final |
| F8 | [cleanup-final:PASS] tmp 一次性脚本已清（fix_anchors2.py/do_sync.py 子代理删；build_contracts.py 本轮删）；嵌入段禁手工编辑契约已写 Rule 128.2；无散落临时产物 |  | cleanup |
| F-SPEC-SCAN | [spec-scan] n=30 must=2 ref=28 at=2026-12-04T18:51:11Z | spec-scan |  |
| F9 | [门缺陷发现] git-baseline dispose 四态对「执行期合法登记」无出口（复现：planctl 权威源簿记与 hook 快照更新在 diff --final 恒 unresolved；retained 双条件死锁——evidence 须同时命中当前文件且含被删原文，被替换行不可能两全；authorized decisions 通道被防洗白硬化封死 git-baseline.sh:413,507；volatile 白名单仅 *.spec-final/spec-baseline git-baseline.sh:601-604）→ mini 档多轮登记后 GIT-BASELINE GATE 形式不可达 PASS；修复建议=豁免清单补 planctl 权威源语义 diff 通道或 plan-state.json 专用 dispose 态；本任务按 D3 用户裁决接受披露收尾 |  | gate-defect, followup |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 根因确认：S-unit ID 契约（纯数字）仅存于门正则（check-plan-dispatch.sh:269 POSIX ERE、check-spec-baseline.sh:325 awk、check-dispatch.sh 多处 grep -oE）与 selftest-conclusion-discipline.sh:23 维护注记；主 SKILL.md 99 行零提及；references 全惰性加载无触发锚→模型首轮发明 SU1→门拒锁返工。门 fail-closed 语义本身正确，缺陷=契约加载期不可见+契约数据未 JSON 化
- 判例×2（check 门活体抓虫）：①sync 用 re.sub 的 repl 传区块文本，esc() 的 \| 被当正则转义吃掉→嵌入段损坏 sha 不匹配（check FAIL 拦截）；修复=位置切片替换。②atomic_write mkstemp 默认 0644 丢 install-stub.sh 执行位（git mode change 100755→644 暴露）；修复=os.stat 原 mode chmod 到 tmp。两 bug 均由本任务自建的 check 门/提交检查捕获——机制自身有效性活体证明
- lean-refine 完成：2 处安全精简（selftest 未用变量 JSON/CHECK_SH/good_rc 删除；check() 复用 expect_sha 消除重复），四步验证链每步全绿，报告 plans/task-format-contract-spec-20261205/lean-refine-report.md（E1/E2/E3 齐）
- [analysis-delegation:PASS] Explore 子代理=契约散布全量盘点（11 类契约清单+run-selftests 调 py 先例确认），executor 子代理=锚修正+sync+门+selftest 机械执行；回执证据=两子代理产出经主进程 Read/实跑复核（check 4/4+selftest 6/6 主进程复跑）
- [sp-os-receipt] brainstorming -> plan-state.json#D1（设计决策条目=承接物；设计空间被用户三点裁决收敛，独立 spec 文档不适用）
- [rootcause-followup:PASS] 线索包已落盘：根因（F1）机制化修复=Rule 128 四点同步；判例回放证明门有效——锚 skills/task-planner/scripts/selftest-format-contract.sh:1（FC-03 SU1 拒锁）+ skills/task-planner/SKILL.md:13（加载面区块）+ skills/task-planner/spec/format-contracts.json:1（权威源）
- [align-final:PASS] 对齐清单：①skill 源码面 SKILL.md/lib/references×2 ②新增 spec/+scripts×3 ③根文档 AGENTS.md×2+CLAUDE.md×1+SKILL.md 纪元×4 ④部署位五处薄壳实测在位（zcode L16） ⑤主仓侧 check 4/4+selftest 6/6 复验；零丢弃
- [cleanup-final:PASS] tmp 一次性脚本已清（fix_anchors2.py/do_sync.py 子代理删；build_contracts.py 本轮删）；嵌入段禁手工编辑契约已写 Rule 128.2；无散落临时产物
- [spec-scan] n=30 must=2 ref=28 at=2026-12-04T18:51:11Z — spec-scan
- [门缺陷发现] git-baseline dispose 四态对「执行期合法登记」无出口（复现：planctl 权威源簿记与 hook 快照更新在 diff --final 恒 unresolved；retained 双条件死锁——evidence 须同时命中当前文件且含被删原文，被替换行不可能两全；authorized decisions 通道被防洗白硬化封死 git-baseline.sh:413,507；volatile 白名单仅 *.spec-final/spec-baseline git-baseline.sh:601-604）→ mini 档多轮登记后 GIT-BASELINE GATE 形式不可达 PASS；修复建议=豁免清单补 planctl 权威源语义 diff 通道或 plan-state.json 专用 dispose 态；本任务按 D3 用户裁决接受披露收尾

## Technical Decisions
| Decision | Rationale |
|---|---|
| 机制定型：JSON 权威源 spec/format-contracts.json + spec-contract.py(render/check) + SKILL.md 源与 install-stub.sh 薄壳两处静态嵌入 render 产物 + bash sha256 锚门（零 python 依赖）+ Python check 挂指令面；条款落核心域新 Rule；不动既有门 fail-closed 语义 | 用户三点裁决（uslog #N1）对应三机制组件；锚: skills/task-planner/scripts/check-plan-dispatch.sh:269 + skills/task-planner/spec/format-contracts.json:1 + [err:E1] |
| [sp-activate:brainstorming] 未单独调用：设计空间已被用户三点裁决收敛（JSON 权威源/加载初期内联/id 统一），设计决策定型于 D1，brainstorming 选项产出由用户裁决替代 | brainstorming 不适用：设计空间被用户三点裁决收敛；锚: skills/task-planner/spec/format-contracts.json:1 + skills/task-planner/SKILL.md:13 |
| [sp-activate:brainstorming] artifact=plans/task-format-contract-spec-20261205/plan-state.json#D1（设计决策定型条目） | 设计收敛自用户原话（uslog #N1）；锚: plan-state.json#D1 + skills/task-planner/SKILL.md:13 |
| [tier-upgrade] 运行 25 分钟，触发原因：步骤门：findings/research（软阈值 15min / 硬阈值 45min），自动升级 standard 检查面 | task-tier-deadzone-fix-20261125/task-tpi-p0-fixes-20261202: state-first upgrade; anchor=/home/terry/.zcode/skills/task-planner/scripts/lib/tier-upgrade-lib.sh:1 |
| S2/S6/S7 主进程直做违规按 25.3 ④ 用户显式确认处置：接受披露并收尾（2026-12-05 AskUserQuestion 用户裁决） | 功能与部署全绿已验证；违规如实记录 [err:E1] + skills/task-planner/scripts/spec-contract.py:1（产出实物锚） |

## Issues Encountered
| Issue | Resolution |
|---|---|
| （本任务暂无问题记录） |  |

## Resources
- /home/terry/.zcode/worktrees/50c4/task-planner-skill/skills/task-planner/scripts/check-plan-dispatch.sh:269
- /home/terry/.zcode/worktrees/50c4/task-planner-skill/skills/task-planner/scripts/check-spec-baseline.sh:325
- /home/terry/.zcode/worktrees/50c4/task-planner-skill/skills/task-planner/lib/install-stub.sh:43
- /home/terry/.zcode/worktrees/50c4/task-planner-skill/skills/task-dispatch/references/critical-rules-dispatch-part03.md:27
- /home/terry/.zcode/worktrees/50c4/task-planner-skill/skills/task-planner/scripts/selftest-conclusion-discipline.sh:23

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
