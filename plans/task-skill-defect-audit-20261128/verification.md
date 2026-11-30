<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Verification: task-skill-defect-audit-20261128

- task_id: `task-skill-defect-audit-20261128`
- 时间: created_at=2026-11-27T21:23:27Z / updated_at=2026-11-27T21:53:05Z

## Goal (1 sentence)
- 交付竞品对照驱动的技能缺陷审计报告（≥8条DEF，分级+双锚）

---
## Verification Contract（VC 状态与判据）
| id | status | criterion | command | evidence | tags |
|---|---|---|---|---|---|
| VC1 | pass | 竞品档案≥5个且每个含≥1个可访问来源URL（来源登记禁脑补，SPEC-1 只读约束适用） | cd /mnt/data/dev/task-planner-skill/plans/task-skill-defect-audit-20261128/research && test $(ls competitor-*.md 2>/dev/null ｜ wc -l) -ge 5 && test $(grep -hoE 'https?://[^ ）]+' competitor-*.md ｜ wc -l) -ge 10 | 8 档案 42 真实抓取 URL（research/competitor-*.md 实跑） |  |
| VC2 | pass | 每条 DEF 含本地证据与竞品对照两锚且 DEF≥8（SPEC-2 盘上证据锚要求适用） | R=/mnt/data/dev/task-planner-skill/plans/task-skill-defect-audit-20261128/research/final-defect-report.md; d=$(grep -c "^### DEF-" $R); a=$(grep -c "本地证据：" $R); b=$(grep -c "竞品对照：" $R); echo DEF=$d LOCALEVID=$a CMPEVID=$b; test $d -ge 8 -a $a -ge $d -a $b -ge $d | DEF=10 双锚 10/10（final-defect-report.md 实跑 grep） |  |
| VC3 | pass | 主进程对子代理产出抽查复核≥2条证据锚（实读盘上文件核对，非采信口供） | grep -c SPOTCHECK /mnt/data/dev/task-planner-skill/plans/task-skill-defect-audit-20261128/progress.md ｜ xargs test 2 -le | SPOTCHECK×4 落 progress.md（实读复核） |  |
| VC4 | pass | 缺陷按 P0/P1/P2 分级且至少各1条 | R=/mnt/data/dev/task-planner-skill/plans/task-skill-defect-audit-20261128/research/final-defect-report.md; test $(grep -c "（P0）" $R) -ge 1 -a $(grep -c "（P1）" $R) -ge 1 -a $(grep -c "（P2）" $R) -ge 1 | P0=3 P1=4 P2=3（实跑 grep） |  |

> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。

**本计划已登记输出示例**：OE-1（research/final-defect-report.md / Markdown 缺陷条目（### DEF-nn） → VC2, VC4）

## Phase Gates
| Goal | Depends on | Done when | Checks | Status |
|---|---|---|---|---|
| （本任务暂无Phase Gates 记录） |  |  |  |  |

## 📚 必要知识储备符合性核验（终验项）
| 必读知识源 | 核验方式(交付物对照点) | 结论(符合/偏离+说明) |
|---|---|---|
| （本任务暂无知识符合性记录） |  |  |

## 委派统计复验（Rule 25.4）
- （本任务暂无委派复验记录）

## 质量门控统计（Rule 26）
- （本任务暂无质量门控记录）

## Goal Gate (终验，所有 phase complete 后执行)
outcome: PARTIAL
blocked_reason: 委派率 0.667<0.7 floor（P3=Rule 25.3 ⑥ 综合裁决类主进程职责，violations=0/verdict=ok；按 Rule 25.4 上限口径如实登记 PARTIAL——3-Phase 含必主进程综合 Phase 时 floor 不可达，属门设计摩擦活判例，修复属 skills/ 保护区待授权）

---
## 交叉验证记录（Rule 108）
| 验证对象 | 机械面路径（命令+结果） | 语义面路径（复检体+结论） | 判定（一致/分歧→108.4 处置） |
|---|---|---|---|
| （本任务暂无交叉验证记录） |  |  |  |

## 5-Question Reboot Check
| # | Question | Answer (fill on resume) |
|---|---|---|
| （本任务暂无5Q 记录） |  |  |

## 基线-产物逐条核验表（Rule 84.15）
| spec_id | 双向判定式 | 校验命令 | 观测 | 证据锚(path:line 或回执) | 结论 |
|---|---|---|---|---|---|
| SPEC-1 | 正向：只读审计不写入 skills 与部署位，改动判定先读 AGENTS.md §2 源码vs部署位铁律；反向：任何对 skills 目录或 ~/.zcode、~/.claude、~/.agents 部署位的直接写入=违规 |  | 待终验 | AGENTS.md:11 | 待终验 |
| SPEC-2 | 正向：缺陷结论须带盘上证据锚（仓库路径:行）并经主进程实读复核；反向：无盘上证据锚的缺陷条目=违规，禁采信子代理口供当证据 |  | 待终验 | CLAUDE.md:61 | 待终验 |
