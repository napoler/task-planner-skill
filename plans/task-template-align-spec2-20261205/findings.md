<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-template-align-spec2-20261205

- task_id: `task-template-align-spec2-20261205`
- 时间: created_at=2026-12-05T15:33:13Z / updated_at=2026-12-05T16:23:57Z

## Requirements
- 对当前项目的就是模板，嗯，对齐到最新的模板规范上，因为最新的模板规范做了更新逻辑升级。

## Findings
| id | text | source | tags |
|---|---|---|---|
| F1 | [调查] W1: templates/json/article-batch.template.json 为文章数据字段样例(顶层键 kind/articles/_field_contract)，非计划模板且无任何消费者引用路径；导致 TJ-01a 计数 36≠35 FAIL + TJ-02a 白名单 FAIL |  |  |
| F2 | [调查] W2: .zcode/plan-templates/rule-clause-cascade-type.md(40 行)缺 template-lineage 头与本地调研/网络调研两块，落后于其 JSON 权威源(meta.lineage spec_version=2 含两块)——kit v2 retrofit 漏覆盖项目级沉淀位 |  |  |
| F3 | [调查] W3: selftest-template-retrofit.sh:75 TR-06 硬编码 --target-spec 2(写于 current=1 时代)；spec 已升 2 后模拟不再触发(rc=0/OUTDATED:0)——时代锚过期，修法=target=解析 CURRENT_SPEC+1 |  |  |
| F4 | [sp-os-receipt:N/A] 设计通道=plan-mode 计划审批流+AskUserQuestion 实物展示，未调用 brainstorming/OpenSpec 技能 |  |  |
| F5 | [rootcause-followup:N/A] 三缺口根因均已定位(见 F1-F3)，无需二次根因跟进 |  |  |
| F6 | [analysis-delegation:N/A] 缺口为机械对齐改动，无需分析委派单元 |  |  |
| F7 | [sp-os-receipt] brainstorming -> docs/superpowers/specs/2026-12-05-template-align-spec2-design.md（W1 三方案+取舍+推荐；2026-12-05 实调 brainstorming 技能产出） |  |  |
| F-SPEC-SCAN | [spec-scan] n=30 must=2 ref=28 at=2026-12-05T15:46:39Z | spec-scan |  |
| F8 | [template-select] 项目级模板 rule-clause-cascade 不适用：本任务=通用模板规范对齐（kit v2/lineage/调研两块），非规则或条款级联修订场景；选 standard 通用计划档 |  |  |
| F9 | [skill-modify:authorized] selftest-template-retrofit.sh 改动=S3 计划范围内（attest 锁定计划 S-unit S3 files 显式声明+SPEC-2 绑定；Rule 36 hook warn 已核） |  |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- [调查] W1: templates/json/article-batch.template.json 为文章数据字段样例(顶层键 kind/articles/_field_contract)，非计划模板且无任何消费者引用路径；导致 TJ-01a 计数 36≠35 FAIL + TJ-02a 白名单 FAIL
- [调查] W2: .zcode/plan-templates/rule-clause-cascade-type.md(40 行)缺 template-lineage 头与本地调研/网络调研两块，落后于其 JSON 权威源(meta.lineage spec_version=2 含两块)——kit v2 retrofit 漏覆盖项目级沉淀位
- [调查] W3: selftest-template-retrofit.sh:75 TR-06 硬编码 --target-spec 2(写于 current=1 时代)；spec 已升 2 后模拟不再触发(rc=0/OUTDATED:0)——时代锚过期，修法=target=解析 CURRENT_SPEC+1
- [sp-os-receipt:N/A] 设计通道=plan-mode 计划审批流+AskUserQuestion 实物展示，未调用 brainstorming/OpenSpec 技能
- [rootcause-followup:N/A] 三缺口根因均已定位(见 F1-F3)，无需二次根因跟进
- [analysis-delegation:N/A] 缺口为机械对齐改动，无需分析委派单元
- [sp-os-receipt] brainstorming -> docs/superpowers/specs/2026-12-05-template-align-spec2-design.md（W1 三方案+取舍+推荐；2026-12-05 实调 brainstorming 技能产出）
- [spec-scan] n=30 must=2 ref=28 at=2026-12-05T15:46:39Z — spec-scan
- [template-select] 项目级模板 rule-clause-cascade 不适用：本任务=通用模板规范对齐（kit v2/lineage/调研两块），非规则或条款级联修订场景；选 standard 通用计划档
- [skill-modify:authorized] selftest-template-retrofit.sh 改动=S3 计划范围内（attest 锁定计划 S-unit S3 files 显式声明+SPEC-2 绑定；Rule 36 hook warn 已核）

## Technical Decisions
| Decision | Rationale |
|---|---|
| [plan-mode:approved] 设计通道=plan-mode 计划审批流 | 示例实物 EX-1/2/3 已随 AskUserQuestion 向用户展示；未获答复按推荐项执行并登记假设；artifact=plans/task-template-align-spec2-20261205/task_plan.md |
| [repair-tier] 档位身份对齐: template_type='general', template_ref='/home/terry/.zcode/skills/task-planner/templates/json/task_plan.template.json'→template_type='general', template_ref='skills/task-planner/templates/json/task_plan.template.json' | 消除半升级态 |
| [tier-upgrade] 半升级自愈：补登记 TU-1（上轮升级链中断续接） | task-tier-deadzone-fix-20261125/task-tpi-p0-fixes-20261202: state-first upgrade; anchor=/home/terry/.zcode/skills/task-planner/scripts/lib/tier-upgrade-lib.sh:1 |
| [template-select] 选 standard 通用计划档，不选项目级 rule-clause-cascade 模板 | 本任务=通用模板规范对齐（kit v2 lineage/调研两块/selftest 期望动态化），非规则或条款级联修订场景 |

## Issues Encountered
| Issue | Resolution |
|---|---|
| （本任务暂无问题记录） |  |

## Resources
- /mnt/data/dev/task-planner-skill/skills/plan-template-kit/SKILL.md:8
- /mnt/data/dev/task-planner-skill/skills/plan-template-kit/references/retrofit-sop.md:1
- /mnt/data/dev/task-planner-skill/skills/plan-template-kit/scripts/scan-template-spec.sh:37
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/selftest-template-retrofit.sh:75
- /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/selftest-template-json.sh:48
- /mnt/data/dev/task-planner-skill/skills/task-planner/templates/variant/rule-enhancement-type.md:34
- /mnt/data/dev/task-planner-skill/skills/task-planner/spec/format-contracts.json:1
- /mnt/data/dev/task-planner-skill/skills/task-planner/references/plan-workflow-part04.md:199

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
