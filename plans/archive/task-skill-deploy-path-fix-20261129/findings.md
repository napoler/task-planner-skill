<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-skill-deploy-path-fix-20261129

- task_id: `task-skill-deploy-path-fix-20261129`
- 时间: created_at=2026-11-28T22:43:33Z / updated_at=2026-11-28T23:11:11Z

## Requirements
- 修正技能身份口径：运行时加载路径恒为 skills/<name>/SKILL.md；review-library 嵌套路径仅作仓库权威源，不得充当技能身份
- 门在部署模式（skills 根无 .git）必须校验顶层加载路径，缺失即 FAIL（不再静默回退源码路径）
- 11 个 review 技能块内指针去掉不可解析的 task-planner/... 相对路径，改为「共享 SOP 名称」引用
- selftest 增加部署模式判别用例（顶层缺失→FAIL），并保持仓库模式（源码回退+WARN）可用
- 全量回归 FAIL==基线；merge+五位部署（review 顶层为实拷贝位需显式同步）+verify 不劣化

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=27 must=2 ref=25 at=2026-11-28T22:45:36Z | spec-scan |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- [spec-scan] n=27 must=2 ref=25 at=2026-11-28T22:45:36Z — spec-scan

## Technical Decisions
| Decision | Rationale |
|---|---|
| 技能身份=运行时加载路径 skills/<name>/SKILL.md（SPEC-1/2/3）；review-library 嵌套路径降级为 src_path 仓库权威源，仅在仓库模式（skills 根含 .git）回退使用并 WARN；部署模式缺失顶层即 FAIL | Claude Code/ZCode 只加载顶层 skills/<name>/SKILL.md；把嵌套路径当身份会让门校验永不加载的文件并掩盖部署缺失（用户 2026-11-29 指出的缺陷） |
| SPEC-1 部署位=派生物；SPEC-2 规则区间声明一致；SPEC-3 五步单一事实源=共享 SOP 且技能侧只留指针；三者执行期不降级 | 直接约束本次修正：不得把不可加载路径当身份、部署位必须实测、SOP 不得镜像 |
| 门不做「仓库/部署」模式推断（.git 判别不可靠：~/.zcode/~/.claude 本身是 git 仓）：顶层存在则校验；缺失且 src_path 在则回退并 WARN；皆缺 WARN 跳过。安装完整性改由 lib/verify.sh 逐部署位断言顶层 SKILL.md 存在并 FAIL | 消费项目只装 task-planner 时不应被 33 项全装要求误伤；而部署验收面正是抓「注册了没装」的正确位置 |
| 终验期三处生成型 sidecar 变更属授权（attest 重锁/spec 门时间戳），git-baseline 以 authorized 登记放行 | 门自身写入契约，非内容漂移 |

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
