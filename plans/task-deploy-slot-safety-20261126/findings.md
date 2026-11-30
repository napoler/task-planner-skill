<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-deploy-slot-safety-20261126

- task_id: `task-deploy-slot-safety-20261126`
- 时间: created_at=2026-11-26T13:09:02Z / updated_at=2026-11-26T16:24:15Z

## Requirements
- 用户原话裁决：脚本根治——修复 smart-merge-back.sh 的 slot 身份校验+备份换位+正确对账基准，列最高优先级安全修复
- E-P0-DEPLOY 事故根因必须逐条封堵：validate_slot 无 basename 校验、--allow-home-slot 跳白名单、F5 无备份先删、post-verify 假绿

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=27 must=2 ref=25 at=2026-11-26T13:14:33Z | spec-scan |  |
| F-1 | SM-18 初版以 VERIFY-RECOVERED 字符串替代物理备份保留，与用户 OE-1「回位，备份保留」不符；已收紧为 cache 根内 task-planner.backup.* 物理目录断言并要求脚本回位后保留副本 | 主进程复核 agent-B 检查点 + OE-1 原话实物 |  |
| F-2 | 收紧后全量回归 22 PASS=16 FAIL=6：SM-06/10/12/14/16 夹具与新 [slot-identity] 契约不兼容（旧夹具 slot basename≠task-planner）。修正方向=更新夹具到 <parent>/task-planner，不放宽安全门；SM-18 watcher 竞态改确定性 diff 注入 | agent-B 全量实跑输出 |  |
| F-3 | 主进程独立回归：SM 全量 22/22 PASS、lazyref 172/0；但 selftest-deploy-all-skills.sh DA-06 注入夹具 FAKE_SLOT=$TMP/fake-slot basename≠task-planner 被新身份门拒绝，rc=1(期望0)，需把夹具改为 <parent>/task-planner 后重跑 | 主进程实跑 selftest-deploy-all-skills.sh 输出 6 PASS/1 FAIL |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 产出示例权威形态=examples/json-template-upgrade/review.md：完整可读实物+同结构占位模板+C1–C8 审查命令真实输出；Rule 113.10 要求计划创建/审核第一动作先展示实物 — /mnt/data/dev/task-planner-skill/examples/json-template-upgrade/review.md:1-74；skills/task-planner/references/critical-rules.md:286
- Rule 115 调研驱动：索引第0步+五层通道；Rule 116 惰性文件引入：触发信息必须在常载面，references 惰性文件不可只靠内部自述 — skills/task-planner/references/critical-rules.md:288-310
- [spec-scan] n=27 must=2 ref=25 at=2026-11-26T13:14:33Z — spec-scan
- SM-18 初版以 VERIFY-RECOVERED 字符串替代物理备份保留，与用户 OE-1「回位，备份保留」不符；已收紧为 cache 根内 task-planner.backup.* 物理目录断言并要求脚本回位后保留副本 — 主进程复核 agent-B 检查点 + OE-1 原话实物
- 收紧后全量回归 22 PASS=16 FAIL=6：SM-06/10/12/14/16 夹具与新 [slot-identity] 契约不兼容（旧夹具 slot basename≠task-planner）。修正方向=更新夹具到 <parent>/task-planner，不放宽安全门；SM-18 watcher 竞态改确定性 diff 注入 — agent-B 全量实跑输出
- 主进程独立回归：SM 全量 22/22 PASS、lazyref 172/0；但 selftest-deploy-all-skills.sh DA-06 注入夹具 FAKE_SLOT=$TMP/fake-slot basename≠task-planner 被新身份门拒绝，rc=1(期望0)，需把夹具改为 <parent>/task-planner 后重跑 — 主进程实跑 selftest-deploy-all-skills.sh 输出 6 PASS/1 FAIL

## Technical Decisions
| Decision | Rationale |
|---|---|
| [用户裁决] 备份/暂存根固定在 ~/.cache/task-planner-deploy/（配置仓 git 外+skills 扫描根外+同文件系统保证 mv 原子）；禁止在 ~/.zcode（git 仓）下新建任何 .deploy-staging/.deploy-backups 目录；stage.<pid>/backup.<pid> 用完即删，不递增目录污染版本库 | 用户指出 .bak/.stage 留在 skills 扫描根会导致旧技能仍生效（方案漏洞）；且 ~/.zcode 是 git 仓，新增备份目录会造成项目混乱；实测 /tmp/~/.cache/~/.zcode 同一 ext4 LV，mv 原子性成立 |
| [重锁前置] 计划哈希变化来自本轮 R/G/VC/Phase/S-unit 正常 planctl 写入（新计划 init 后首次填充），非篡改；D-2 登记后重跑 attest 锁定 | Rule 51.7 无登记的重锁视为篡改信号 |
| [template-select] 安全修复任务选 general 模板理由：脚本缺陷修复+负例 selftest，非创作类任务；项目模板族不适用 | check-tier-consistency 项目模板存在性提示豁免锚 |
| 失败回位后在 cache 根保留物理备份；post-verify 失败先把当前 slot 移到 cache quarantine 再恢复备份，恢复失败回滚 quarantine，禁止 rm -rf slot 先删后恢复 | 用户 OE-1 明确「回位，备份保留」且「我不希望得到任何伤害」；A/B 首轮实现消费备份且存在 slot 缺席窗口 |
| D 类意图切换：用户新指令要求审核分析当前 skill 剩余问题（含安装脚本隐患），旧计划 task-deploy-slot-safety-20261126 已完成源码合并但尚未部署，挂起并保留现状；新建 task-skill-audit-remaining-20261127 只做审计分析，不擅自实施修复或部署 | 用户 2026-11-27 原话「连安装脚本都存在着巨大隐患…必须审核分析还有的问题」；与旧计划目标无交集，按 Rule 94/102 切换，先落盘后执行 |

## Issues Encountered
| Issue | Resolution |
|---|---|
| （本任务暂无问题记录） |  |

## Resources
- （本任务暂无资源引用）

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
