<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-spec-registry-generalization-20261126

- task_id: `task-spec-registry-generalization-20261126`
- 时间: created_at=2026-11-25T22:04:20Z / updated_at=2026-11-26T00:13:13Z

## Requirements
- 通用性：新问题类型/新项目类型出现时不再改 skills/ 加槽（用户原话"提出一条添加一条…新问题无法解决"），项目级声明文件即可接入
- 彻底解决：病灶三处（SLOTS 四槽硬编码、CONTENT_TEMPLATES 10 模板封闭枚举、CONTENT_EXECUTORS 4 执行体封闭枚举→新场景 is_content_plan=false 整链静默失效）全部注册表化
- 归纳兜底：spec-scan 按注册表维度别名关键词归纳候选源关联维度（suggest_dims），防漏登记
- 向后兼容：既有四槽行为不变（selftest-spec-baseline 既有断言全绿、全量回归 FAIL 集==master 基线零新增）
- 契约保持：门脚本纯 bash 禁 python/jq、fail-closed、退出码 0/1/2、l0-lite 豁免、B19/sidecar 机制、attest/check-complete 消费面零改动
- 部署生效：merge 回 master + 四位部署 diff=0 + .agents 位 + companion + verify.sh 对账

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-SPEC-SCAN | [spec-scan] n=27 must=2 ref=25 at=2026-11-25T22:05:06Z | spec-scan |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- [spec-scan] n=27 must=2 ref=25 at=2026-11-25T22:05:06Z — spec-scan

## Technical Decisions
| Decision | Rationale |
|---|---|
| 注册表格式 TSV（类型/id/中文名/别名关键词/适用域 5 列） | 门脚本纯 bash 禁 python/jq；TSV awk 直读 |
| 种子四行 scope=content-all 保持默认强制；logic/continuity/format/safety 种子行 scope=opt-in（声明/归纳命中才强制） | 向后兼容：旧夹具只登记四槽，新种子若默认强制全量回归即 FAIL |
| 项目级扩展文件=<repo-root>/.spec-registry.tsv（与种子同格式；template/executor 行扩内容类判定；dimension 行 scope 默认 project=强制） | 项目零代码接入新场景的声明通道；repo 根 dotfile 与 .gitignore 并列直觉 |
| 内置 fallback=现状 CONTENT_TEMPLATES/CONTENT_EXECUTORS/SLOTS 词表逐字保留在脚本内 | 种子注册表文件缺失时行为==现状，回归零新增；fail-safe |
| 归纳命中维度进 C7 必覆盖集（非仅建议），NA+理由逃生口可用 | 彻底解决防漏：命中即强制带豁免，误伤成本=一行 NA；纯建议会被无视（本次事故根因同型） |
| 终验 sidecar（.spec-final.json 等）随 F 门复跑整行更新属计划性簿记变化，git-baseline 差异按 authorized 处置 | 单行 JSON sidecar 的旧行永不在当前文件，retained 判据死锁；F 门每轮终验重写快照=设计内行为 |
| 终验期 R 锚定行经主进程最小手工补写进 progress.md 各 Phase 段首（render 不渲染该行，门与派生视图结构性漂移） | R 锚定门 fail-closed 无豁免；render 缺该行渲染源=结构性无法合规通过；最小手工行为+全程披露+登记待批项（render R 锚定行渲染支持） |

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
