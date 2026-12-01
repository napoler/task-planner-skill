<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-authority-ledger-20261202

- task_id: `task-authority-ledger-20261202`
- 时间: created_at=2026-12-01T18:13:58Z / updated_at=2026-12-01T19:01:17Z

## Requirements
- 建立仓库级权威母目录 authority/：写入修改须经用户严格授权；解决问题时可读取该目录纠正偏移。
- 每次任务结束后把本会话中用户明确授权的内容收集到该目录；用户可后期扫描读取，主动积累用户决策。
- 新增权威积累维护技能 authority-ledger：规范目录、存储、扫描使用；提供专业脚本实现初始化/检索/添加等操作。
- 把新技能加入 task-planner 流程；必须区分哪些是用户明确指令、哪些不是；只收用户一手指令以确保不偏移。
- 限制单个文件大小，避免单个文件过大缺陷（按主题分片 + 单文件 ≤64KB 自动滚动）。
- web3.0 判例：项目定位（web3.0 分布式区块链存储）等用户决策即权威；解决问题前必须检索用户是否已给出决策，防止「是否将钱包上链」式偏移。
- 采集主源=user-session-log.md（用户指令记录文件）；collect 默认解析该文件整理沉淀，并支持跨 plans/ 扫描回填候选。

## Findings
| id | text | source | tags |
|---|---|---|---|

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- install-companion.sh 动态发现顶层 skills/*/SKILL.md（仅排除 task-planner），新技能无需改硬编码 SATELLITE_SKILLS — skills/task-planner/lib/install-companion.sh:189-232
- run-selftests 只 glob scripts/selftest-*.sh，且 selftest-registry 双向校验；新 selftest 必须登记 — skills/task-planner/scripts/run-selftests.sh:150-170; selftest-registry.sh:15-52
- Rule 123 worktree 门对 UNKNOWN fail-closed；authority 未分类会拦 CLI 写入，已登记 */authority/* 为 LEDGER — skills/task-planner/scripts/check-worktree-required.sh:110-154
- Rule 80.8 已规定五类决策点先读 user-session-log；authority-ledger 是其跨会话精选子集，不另造可改写原话副本 — skills/task-planner/references/critical-rules-part03.md:24

## Technical Decisions
| Decision | Rationale |
|---|---|
| 权威目录=仓库根 authority/，权威源为各主题 JSONL，MD/INDEX 为 render 派生视图 | 用户裁决；与 plan-state.json→MD 同范式，避免双源漂移 |
| 单文件 ≤64KB 自动滚动 -partN；主题表来自 config.json topics（含 positioning） | 用户裁决；数据驱动不写死领域（AGENTS §2.6） |
| 写入强制=CLI 唯一写入口，不加 hook 拦截；引文须逐字命中 user-session-log/inbox 的 > 引用块且 --confirm-user | 用户裁决（仅纪律不拦）；用来源真实性+审计链替代 hook，残余风险已声明 |
| 采集主源=user-session-log.md；collect 默认解析，--scan plans/ 只列候选不自动写 | 用户 2026-12-02 补充；uslog 是 Rule 80 原话事实源，authority 只存引文+provenance 不复制权威 |
| 不新增 Rule 编号，在 Rule 80 下增补 80.9-80.13；卫星路由表加第 13 行 | 用户要求接入 task-planner；80 即用户原话域，避免 1-124 纪元全链改动 |
| authority/** 登记为 worktree 门 LEDGER 类（EXEMPT）；新增 selftest-authority-ledger.sh 并登记 registry | Rule 123 对 UNKNOWN 路径 fail-closed，不登记则 authorityctl 的 Bash 写入被拦；selftest 保证接线锚不被静默删除 |
| 本次不部署（install/smart-merge-back --deploy 需用户显式授权）；VC6 因 verify 部署漂移记 fail，outcome 记 PARTIAL | AGENTS §2 仅用户明确要求安装/部署时才动部署位；5 位缺 authority-ledger 与薄壳 drift 均为部署前预期，部署后复跑 verify 可收敛 |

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
