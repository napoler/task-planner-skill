<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Task Plan: task-tplsys-systematic-correction-20261127

- task_id: `task-tplsys-systematic-correction-20261127`
- 时间: created_at=2026-11-26T16:13:24Z / updated_at=2026-11-26T19:29:02Z
plan_tier: standard
execution_lane: L1
schema_version: 1
- 顶层 tags: （无）
- 验收: accepted

## 🎯 用户需求原文
- **R1（目标）** 用户 2026-11-27 原话：/task-planner 基于以上审计结果 创建计划进行系统性的纠正
- **R2（手段）** 用户 2026-11-27 裁决：全面纠正（Recommended）——采纳 R2/R4，Rule 16/34.1/34.2/34.4/34.5/34.7/34.8/34.9 改为研究前置/审后落盘/用户授权并保留既有 35/39 验收句，同步 kit/advisor、check-complete、selftest；连同 R3/R5 与 INDEX 漂移一起纠正
- **R3（手段）** 禁止直接 merge/cherry-pick 3b8a0219（落后 244 提交且会回退 master JSON 模板体系）；在 master 现状上等价移植 R3/R5；修正 plans/INDEX.md 状态漂移；保留历史分支指针
- **R4（手段）** 每条纠正给出可复跑命令+真实输出+负控制；实施阶段 worktree 隔离；全量 selftest FAIL 集合不增、verify 无新增 FAIL、部署位逐文件 diff=0、合并回 master 后清理 worktree
- **R5（手段）** 机制零写死：用户级模板目录走开放路径/环境变量，不枚举项目名；换项目成立、与既有门互认、部署位形态实测（Rule 115/112.1 通用面三问）

## Requirements（用户需求）
| id | type | text | vc | tags |
|---|---|---|---|---|
| R1 | 目标 | 用户 2026-11-27 原话：/task-planner 基于以上审计结果 创建计划进行系统性的纠正 | VC1, VC2, VC3, VC4, VC5, VC6 |  |
| R2 | 手段 | 用户 2026-11-27 裁决：全面纠正（Recommended）——采纳 R2/R4，Rule 16/34.1/34.2/34.4/34.5/34.7/34.8/34.9 改为研究前置/审后落盘/用户授权并保留既有 35/39 验收句，同步 kit/advisor、check-complete、selftest；连同 R3/R5 与 INDEX 漂移一起纠正 | VC3, VC4 |  |
| R3 | 手段 | 禁止直接 merge/cherry-pick 3b8a0219（落后 244 提交且会回退 master JSON 模板体系）；在 master 现状上等价移植 R3/R5；修正 plans/INDEX.md 状态漂移；保留历史分支指针 | VC1, VC2, VC5 |  |
| R4 | 手段 | 每条纠正给出可复跑命令+真实输出+负控制；实施阶段 worktree 隔离；全量 selftest FAIL 集合不增、verify 无新增 FAIL、部署位逐文件 diff=0、合并回 master 后清理 worktree | VC1, VC2, VC3, VC4, VC5, VC6 |  |
| R5 | 手段 | 机制零写死：用户级模板目录走开放路径/环境变量，不枚举项目名；换项目成立、与既有门互认、部署位形态实测（Rule 115/112.1 通用面三问） | VC1, VC6 |  |

## Goals（目标单元）
| id | text | evidence | tags |
|---|---|---|---|
| G1 | 等价移植 R3 用户级模板发现与 R5 ZCode 目录优先：init-session.sh / check-template-type.sh / config.template_priority / 文档镜像 | VC1 VC2 |  |
| G2 | 全面纠正 R2/R4：Rule 16/34.1/34.2/34.4/34.5/34.7/34.8/34.9（保留 Rule 16 的 35/39 验收句）+ kit/advisor SKILL + check-complete.sh + selftest-template-sense.sh 同步为研究前置/审后落盘/用户授权 | VC3 VC4 |  |
| G3 | 修正 plans/INDEX.md 与计划正文状态漂移，保留 wt/tplsys-upgrade-20261117 @ 3b8a0219 分支指针 | VC5 |  |
| G4 | 实施收口：worktree 隔离→语法检查→selftest 全量回归→verify→四位部署 diff=0→merge master→清理 worktree | VC6 |  |

## 🎯 Goal 单元表
| goal-id | 任务名 | 目标 | 完整验证方式 | 对应 S-unit | 状态 |
|---|---|---|---|---|---|
| G1 |  | 等价移植 R3 用户级模板发现与 R5 ZCode 目录优先：init-session.sh / check-template-type.sh / config.template_priority / 文档镜像 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G2 |  | 全面纠正 R2/R4：Rule 16/34.1/34.2/34.4/34.5/34.7/34.8/34.9（保留 Rule 16 的 35/39 验收句）+ kit/advisor SKILL + check-complete.sh + selftest-template-sense.sh 同步为研究前置/审后落盘/用户授权 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G3 |  | 修正 plans/INDEX.md 与计划正文状态漂移，保留 wt/tplsys-upgrade-20261117 @ 3b8a0219 分支指针 | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |
| G4 |  | 实施收口：worktree 隔离→语法检查→selftest 全量回归→verify→四位部署 diff=0→merge master→清理 worktree | 见下方 ✅ Verification Contract 区块（VC 全集） | - | pending |

## Phases（阶段状态）
| id | status | s_units | v_checks | name | started | tags |
|---|---|---|---|---|---|---|
| P1 | complete | S1 | VC1, VC2, VC3, VC4, VC5, VC6 | 计划锁定+示例实物+实施 worktree | 2026-11-26T17:41:50Z |  |
| P2 | complete | S11, S12, S3, S4, S13, S14 | VC1, VC2 | R3/R5 机制等价移植 | 2026-11-26T18:11:17Z |  |
| P3 | complete | S15, S16, S17, S18, S19, S20, S21 | VC3, VC4 | R2/R4 策略与门链全面纠正 | 2026-11-26T18:45:24Z |  |
| P4 | complete | S9, S22, S23, S24 | VC5, VC6 | INDEX 纠正+全链回归+部署合并收口 | 2026-11-26T18:46:22Z |  |

## R→VC 映射
| requirement | vcs |
|---|---|
| R1 | VC1, VC2, VC3, VC4, VC5, VC6 |
| R2 | VC3, VC4 |
| R3 | VC1, VC2, VC5 |
| R4 | VC1, VC2, VC3, VC4, VC5, VC6 |
| R5 | VC1, VC6 |
## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）
| 工序 | 缺陷面 | 修复点 | VC |
|---|---|---|---|
| （root_causes 未登记） | 结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由 | - | - |

## ✅ Verification Contract（VC 状态与判据）
| # | 判定标准 | 验证方式 | 证据路径/命令 |
|---|---|---|---|
| VC1 | [SPEC-1][SPEC-2] 用户级模板三层发现与 34.1 条款同源：--list 输出含 (project)/(user)/(built-in) 三类标签，Rule 34.1 行内含用户级三层白名单；用户 fixture 下三类均出现 | REPO="$(git rev-parse --show-toplevel)"; grep -nE -e USER_TEMPLATE_DIR -e find_user_templates -e resolve_template_path "$REPO/skills/task-planner/scripts/init-session.sh"; grep -n "^34\\.1 " "$REPO/skills/plan-template-kit/references/critical-rules-template.md" > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc1.log; grep -q 用户级 /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc1.log; TASK_PLANNER_USER_TEMPLATES_DIR=/tmp/tplsys-fixture/user-tpl TASK_PLAN_TIER=standard bash "$REPO/skills/task-planner/scripts/init-session.sh" --list exhibit-tplsys-20261127 >> /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc1.log; grep -q "(project)" /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc1.log && grep -q "(user)" /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc1.log && grep -q "(built-in)" /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc1.log | evidence-vc1.log |
| VC2 | ZCode 目录优先具判别力：临时项目放不同名模板 .zcode/demo-zcode-type.md 与 .claude/demo-claude-type.md，--list 命中 demo-zcode 且不出现 demo-claude | REPO="$(git rev-parse --show-toplevel)"; cd /tmp/tplsys-fixture/proj && TASK_PLAN_TIER=standard bash "$REPO/skills/task-planner/scripts/init-session.sh" --list exhibit-tplsys-20261127 > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc2.log; grep -q demo-zcode /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc2.log && ! grep -q demo-claude /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc2.log | evidence-vc2.log |
| VC3 | Rule 34.7 新语义在位且门链/自测同步：无「全自动不 AskUserQuestion，silent 合法」残留；selftest-template-sense.sh PASS；mutation 恢复旧语义 FAIL | set -e; ! grep -RFn "全自动不 AskUserQuestion，silent 合法" skills/plan-template-kit/references/critical-rules-template.md skills/plan-template-kit/SKILL.md skills/task-planner/scripts/check-complete.sh skills/task-planner/scripts/selftest-template-sense.sh && bash skills/task-planner/scripts/selftest-template-sense.sh && test -f /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc3-mutation.log && grep -q mutation-fail /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc3-mutation.log | evidence-vc3.log |
| VC4 | [SPEC-2] 研究前置/审后落盘文本+SOP+selftest 断言在位，且保留 master Rule 16 的 35/39 机读验收句；本轮不新增机器门（文本优先铁律），无回执落盘按 SOP 违规处理 | grep -qF "白名单模板标配（38.3 豁免 4 类不计入）,验收" skills/plan-template-kit/references/critical-rules-template.md && grep -qF "35/39" skills/plan-template-kit/references/critical-rules-template.md && grep -q 研究前置 skills/plan-template-kit/references/critical-rules-template.md && grep -q 用户明确审核授权 skills/plan-template-kit/references/critical-rules-template.md && bash skills/task-planner/scripts/selftest-template-sense.sh | evidence-vc4.log |
| VC5 | [SPEC-3] INDEX 不再标 complete：旧计划源行带 parked 注记并重跑 sync-todos --index 后 INDEX 同步；历史分支 3b8a0219 仍存在；禁直接 Edit 自动生成的 INDEX.md | grep -F "task-tplsys-upgrade-20261117" plans/INDEX.md > plans/task-tplsys-systematic-correction-20261127/evidence-vc5-row.log && grep -q "pending" plans/task-tplsys-systematic-correction-20261127/evidence-vc5-row.log && ! grep -q "complete" plans/task-tplsys-systematic-correction-20261127/evidence-vc5-row.log && grep -q "parked：未入 master" plans/task-tplsys-upgrade-20261117/task_plan.md && test "$(git rev-parse wt/tplsys-upgrade-20261117)" = "3b8a0219e4c2b62c3ad89c3f8cc18ec8f5b1d252" | evidence-vc5.log |
| VC6 | 全链回归零新增 FAIL（按失败脚本名比对，非仅计数）：动工前 master 基线日志已存；verify 无新增 FAIL；installer 管理四位逐文件 diff=0；~/.agents 第五份 diff 为零或 findings.md 有逐文件 deploy-waiver 登记；merge 后 worktree/分支清理 | set -e; bash -n skills/task-planner/scripts/*.sh; python3 -m py_compile skills/task-planner/scripts/*.py; test -f /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-baseline.log; bash skills/task-planner/scripts/run-selftests.sh --fresh > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-after.log; grep -oE "^\[FAIL\] +[^ ]+" /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-baseline.log > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-baseline.log ｜｜ :; grep -oE "^\[FAIL\] +[^ ]+" /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-after.log > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-after.log ｜｜ :; sort /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-baseline.log > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-baseline.sorted; sort /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-after.log > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-after.sorted; diff /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-baseline.sorted /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-fail-after.sorted; TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh; diff -rq skills/task-planner ~/.agents/skills/task-planner > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-agents.diff ｜｜ test $? -eq 1; if [ -s /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-agents.diff ]; then test "$(grep -c 'deploy-waiver' /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/findings.md ｜｜ :)" -ge "$(grep -c . /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-agents.diff ｜｜ :)"; fi; git worktree list > /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-worktrees.log; ! grep -q 'wt/task-tplsys-systematic-correction-20261127' /mnt/data/dev/task-planner-skill/plans/task-tplsys-systematic-correction-20261127/evidence-vc6-worktrees.log; test ! -d /mnt/data/dev/task-planner-skill/tmp/worktrees/task-tplsys-systematic-correction-20261127 | evidence-vc6.log |

## 🧩 输出示例与格式契约（Rule 113）
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | tplsys 纠正对象规格与审查命令 | Markdown | VC1, VC2, VC3, VC4, VC5, VC6 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |

### 示例 OE-1 · tplsys 纠正对象规格与审查命令
- **格式**：Markdown
- **对应 VC**：VC1, VC2, VC3, VC4, VC5, VC6

**完整示例（可直接查看）**：

# tplsys 系统性纠正：产出示例实物与审查清单

> VC1 VC2 VC3 VC4 VC5 VC6 | 2026-11-26T16:26:00Z | 本文件是审计前置证据锚：第 3 节为审计 C1–C6 的真实输出；VC1–VC6 的实施证据在 Phase 4 逐 VC 落盘 evidence-vcN.log。

## 1. 实物清单（可直接打开看）

| 实物 | 路径 | 状态 |
|---|---|---|
| 纠正对象规格 | 本文件第 2 节 JSON | 已实跑审计得出，非占位 |
| 审查命令与真实输出 | 本文件第 3 节 C1–C6 | 2026-11-26T16:26:00Z（UTC）主仓实跑 |
| 历史分支锚 | `wt/tplsys-upgrade-20261117 @ 3b8a0219` | 分支保留，worktree 已清 |

## 2. 纠正对象规格

```json
{
  "task_id": "task-tplsys-systematic-correction-20261127",
  "correction_units": [
    {
      "id": "R3-user-template-discovery",
      "master_anchor": "skills/task-planner/scripts/init-session.sh / check-template-type.sh",
      "gap": "无 USER_TEMPLATE_DIR / find_user_templates / resolve_template_path；白名单仅项目+内置",
      "target": "project→user→built-in 三层；用户级 ~/.zcode/plan-templates 进 --list/default/VALID_TYPES/copy；config.template_priority + guide/mapping/SKILL/plan-writer/README 同步"
    },
    {
      "id": "R5-agent-aware-dir",
      "master_anchor": "init-session.sh:91-99 / check-template-type.sh:33-35",
      "gap": ".claude 先于 .zcode；无 TASK_PLANNER_AGENT_HOME",
      "target": "ZCode 默认 .zcode 优先、.claude compat fallback、env 覆盖"
    },
    {
      "id": "R2R4-policy-decision",
      "master_anchor": "critical-rules-template.md:21 Rule 34.7",
      "gap": "master=全自动不 AskUserQuestion，silent 合法；分支=研究前置/审后落盘/用户授权",
      "target": "用户裁决全面纠正：改 Rule 16/34.4/34.7/34.8/34.9 + kit/advisor SKILL + check-complete.sh + selftest-template-sense.sh"
    },
    {
      "id": "INDEX-drift",
      "master_anchor": "plans/INDEX.md:56,124",
      "gap": "标 complete ✓，计划正文自述合并暂缓；分支实际未入 master",
      "target": "状态改为 parked/未合并，并保留 3b8a0219 分支指针"
    }
  ]
}
```

## 3. 审计证据（非 VC 证据；全部实跑，输出为本次真实结果）

| # | 命令 | 本次真实输出 | 判据 |
|---|---|---|---|
| C1 | `git rev-list --count master..wt/tplsys-upgrade-20261117` + `git rev-list --count wt/tplsys-upgrade-20261117..master` | `1` / `244` | 禁止直接 cherry-pick/merge |
| C2 | `git cherry master wt/tplsys-upgrade-20261117` | `+ 3b8a0219e4c2b62c3ad89c3f8cc18ec8f5b1d252` | 提交未入 master |
| C3 | `git show master:skills/task-planner/scripts/init-session.sh \| grep -nE 'USER_TEMPLATE_DIR\|find_user_templates\|resolve_template_path\|TASK_PLANNER_AGENT_HOME'` | `NO MATCH (confirmed)` | R3/R5 缺口成立 |
| C4 | `git show master:skills/task-planner/config.json \| grep -n 'template_priority\|project-level\|built-in'` | `259,265,266,268`；default=`project-level,built-in` | 配置层仍双层 |
| C5 | `git show master:skills/plan-template-kit/references/critical-rules-template.md \| grep -n 'silent\|AskUserQuestion\|34.7'` | `21:34.7 模板感知（template-sense，task-v096）：三时点激活网+全自动生成合约；全自动不 AskUserQuestion，silent 合法` | 与 R4 语义相反 |
| C6 | `grep -n 'tplsys-upgrade' plans/INDEX.md` | `56: complete`、`124: ✓ (4/4)` | 与 plan 正文「合并暂缓」漂移 |

## 4. 纠正后验收形态（目标契约，实施后以真实输出回填 evidence-vcN.log）

### 4.1 `init-session.sh --list` 三层来源示例
```
Available templates (--list, precedence: project > user > built-in):
  demo-type (project)
  audit-type (user)
  general (built-in)
[default] general
```
### 4.2 Rule 34.7 新文本片段
> 终验 outcome=COMPLETE 且命中 34.3 任一条件 → 按 34.4 先调研并记录依据 → 生成候选至 `template-candidate/` → 过 34.5/34.8 门禁 → **向用户展示候选并获明确审核授权后才落盘**（禁 silent 自动落盘）。

### 4.3 配置 diff（描述性配置，非执行源）
```
-  "default": ["project-level", "built-in"]
+  "default": ["project-level", "user-level", "built-in"]
```
### 4.4 逐字段对照
| 字段 | 纠正前 | 纠正后 | 消费方 |
|---|---|---|---|
| 发现顺序 | 项目→内置 | 项目→用户→内置 | init-session.sh / check-template-type.sh |
| 目录约定 | `.claude` 先探测 | `.zcode` 优先，`.claude` compat | init-session.sh / check-template-type.sh |
| 模板落盘 | 全自动 silent | 候选暂存→用户授权→落盘 | Rule 34.4/34.7/34.8 + advisor SOP |
| 配置 default | 双层 | 三层（描述性） | 文档/可读性，实际顺序以脚本为准 |

## 5. 负控制（实施后必须复跑）

- NC-1 手改 MD 勾选而不改 `plan-state.json` → `check-state-consistency.sh` 必须 FAIL。
- NC-2 把 Rule 34.7 恢复为「silent 合法」 → `selftest-template-sense.sh` 新断言必须 FAIL。
- NC-3 用户级模板目录缺席时 → `--list` 不得报错，只列项目+内置。
- NC-4 无调研回执的模板生成请求 → SOP 文本约束必须拒绝落盘；本轮不新增机器门（文本优先铁律），机器门属后续独立任务，不在本计划范围。

## 6. 已知边界

- 历史分支 3b8a0219 是只读证据源，不直接合并、不删除；纠正完成后仍保留为审计留痕。
- 本计划只规划纠正；实施阶段才创建 worktree、改源码、跑 selftest 与部署对账。

**可复用模板（占位符版）**：

{"task_id":"<task-id>","correction_units":[{"id":"<unit-id>","master_anchor":"<path:line>","gap":"<实测缺口>","target":"<纠正目标>"}]}\n\n| # | 命令 | 真实输出 | 判据 |\n|---|---|---|---|\n| C<n> | <可复跑命令> | <本次实跑输出> | <PASS/FAIL 判据> |

## 🔍 调研需求与检索计划
| unit | 三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT) | 检索关键词 | 渠道 | 预期产出形态 |
|---|---|---|---|---|
| 全局 | LOCAL-ONLY | （无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登） | - | - |

## Phase 锚点明细（3file-gate/plan-dispatch 解析面）

### Phase 1: 计划锁定+示例实物+实施 worktree
- **Status:** complete
- **Started:** 2026-11-26T17:41:50Z
- **Executor:** executor
- [ ] V-1.1: VC1（Phase 1 验证契约映射）
- [ ] V-1.2: VC2（Phase 1 验证契约映射）
- [ ] V-1.3: VC3（Phase 1 验证契约映射）
- [ ] V-1.4: VC4（Phase 1 验证契约映射）
- [ ] V-1.5: VC5（Phase 1 验证契约映射）
- [ ] V-1.6: VC6（Phase 1 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S1 | [P1] 计划锁定+示例实物+worktree（render+attest+git worktree add（实施阶段，基线 master）） | executor | plans/task-tplsys-systematic-correction-20261127/ + tmp/worktrees/ | planctl validate + attest SHA + git worktree list | 10min | 2f/100l/10min | 无 | - [parallel-group:否] | pending |

### Phase 2: R3/R5 机制等价移植
- **Status:** complete
- **Started:** 2026-11-26T18:11:17Z
- **Executor:** executor、Technical Writer
- [ ] V-2.1: VC1（Phase 2 验证契约映射）
- [ ] V-2.2: VC2（Phase 2 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S3 | [P2] check-template-type 白名单合并（项目+用户 *-type.md 与 *.template.json 双形态合并，与 init 发现同口径） | executor | skills/task-planner/scripts/check-template-type.sh | VC1 + 白名单门 PASS | 15min | 1f/100l/15min | 无 | - [parallel-group:否] | pending |
| S4 | [P2] config.template_priority 三层默认（template_priority.default 增加 user-level；显式标注为描述性配置非执行源，实际顺序以 init-session.sh/check-template-type.sh 为准） | executor | skills/task-planner/config.json | python3 -c jsonschema.validate + grep 默认序列 | 10min | 1f/40l/10min | 无 | - [parallel-group:否] | pending |
| S11 | [P2] init-session 用户级模板发现（叠加 USER_TEMPLATE_DIR/find_user_templates/resolve_template_path；--list/default/VALID_TYPES/copy 三层，标签 (project)/(user)/(built-in)） | executor | skills/task-planner/scripts/init-session.sh | VC1 标签断言 + fixture 烟测 | 14min | 1f/100l/14min | 无 | - [parallel-group:否] | pending |
| S12 | [P2] init-session ZCode 目录优先（.zcode 优先、.claude compat、TASK_PLANNER_AGENT_HOME/TASK_PLANNER_USER_TEMPLATES_DIR env 覆盖；建 /tmp/tplsys-fixture/proj 不同名 demo 模板） | executor | skills/task-planner/scripts/init-session.sh | VC2 demo-zcode 命中且 demo-claude 不出现 | 12min | 1f/100l/12min | 无 | - [parallel-group:否] | pending |
| S13 | [P2] 三层模板文档镜像（README+guide）（同步 project→user→built-in 与 ZCode 目录优先；config 标注描述性非执行源） | Technical Writer | README_zh.md + skills/plan-template-kit/references/template-guide.md | grep 三层/user-level 命中，无旧双层残留 | 12min | 2f/100l/12min | 无 | - [parallel-group:否] | pending |
| S14 | [P2] 三层模板文档镜像（mapping）（决策树/白名单说明同步三层与 ZCode 优先） | Technical Writer | skills/plan-template-kit/references/template-mapping.md | grep 三层命中 | 10min | 1f/100l/10min | 无 | - [parallel-group:否] | pending |

### Phase 3: R2/R4 策略与门链全面纠正
- **Status:** complete
- **Started:** 2026-11-26T18:45:24Z
- **Executor:** executor、Technical Writer、Test Engineer
- [ ] V-3.1: VC3（Phase 3 验证契约映射）
- [ ] V-3.2: VC4（Phase 3 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S15 | [P3] Rule 16/34.1/34.2 纠正（Rule 16 改为研究前置并保留 35/39 验收句；34.1 白名单写项目级/用户级/内置三层；34.2 同步纪律加两脚本） | executor | skills/plan-template-kit/references/critical-rules-template.md | VC1 34.1 锚 + VC4 35/39 验收句锚 | 14min | 1f/100l/14min | 无 | - [parallel-group:否] | pending |
| S16 | [P3] Rule 34.4/34.5/34.7/34.8/34.9 纠正（改为研究前置/审后落盘/用户授权；删旧 silent 合法语义并登记变更理由；保留 G1-G4 入库门） | executor | skills/plan-template-kit/references/critical-rules-template.md | VC3 旧句不存在 + VC4 文本链 | 14min | 1f/100l/14min | 无 | - [parallel-group:否] | pending |
| S17 | [P3] kit SOP 与 check-complete 同步（全自动合约改研究前置/审后落盘；warn 文案同步） | executor | skills/plan-template-kit/SKILL.md + skills/task-planner/scripts/check-complete.sh | VC3 文本门 + check-complete 冒烟 | 14min | 2f/100l/14min | 无 | - [parallel-group:否] | pending |
| S18 | [P3] advisor SOP 同步（调研前置/用户授权 SOP 与基底差异标注） | Technical Writer | skills/plan-template-advisor/SKILL.md | VC4 文本链 | 10min | 1f/100l/10min | 无 | - [parallel-group:否] | pending |
| S19 | [P3] selftest 语义断言与 mutation（新断言覆盖研究前置/用户授权/34.1 三层/35/39；mutation 旧语义 FAIL 落 evidence-vc3-mutation.log） | Test Engineer | skills/task-planner/scripts/selftest-template-sense.sh + skills/task-planner/scripts/selftest-registry.tsv | VC3 mutation + registry 门 | 14min | 2f/100l/14min | 无 | - [parallel-group:否] | pending |
| S20 | [P3] SKILL 与 plan-writer 镜像（模板节/映射表同步三层与审后落盘口径） | Technical Writer | skills/task-planner/SKILL.md + skills/task-planner/companion/agents/plan-writer.md | grep 三层/审后落盘命中 | 10min | 2f/100l/10min | 无 | - [parallel-group:否] | pending |
| S21 | [P3] task-planner README 镜像（README 模板段同步三层与描述性配置说明） | Technical Writer | skills/task-planner/README.md | grep 三层命中 | 8min | 1f/60l/8min | 无 | - [parallel-group:否] | pending |

### Phase 4: INDEX 纠正+全链回归+部署合并收口
- **Status:** complete
- **Started:** 2026-11-26T18:46:22Z
- **Executor:** executor、Test Engineer、general-ops、Git Master
- [ ] V-4.1: VC5（Phase 4 验证契约映射）
- [ ] V-4.2: VC6（Phase 4 验证契约映射）
| ID | 目标(≤1 句) | 执行体(subagent_type(model)) | 输入(路径 + ≤10 行摘要) | 验收(可观察) | 预估时长 | 粒度(三值) | 伴飞技能 | 前置依赖 | 状态 |
|---|---|---|---|---|---|---|---|---|---|
| S9 | [P4] INDEX 与历史计划状态纠正（legacy 计划无 JSON 权威源，显式豁免直改 task_plan.md 的 - **Status:** 源行为 pending（parked：未入 master）；禁手改自动生成的 plans/INDEX.md；重跑 sync-todos.sh --index 刷新 INDEX；保留历史分支） | executor | plans/task-tplsys-upgrade-20261117/task_plan.md（唯一源）；plans/INDEX.md=生成物（重跑刷新，禁手改） | VC5 + git branch --list | 10min | 2f/60l/10min | 无 | - [parallel-group:否] | pending |
| S22 | [P4] 全链回归（bash -n/py_compile/基线/--fresh FAIL 脚本名比对/verify） | Test Engineer | tmp/worktrees/ + plans/task-tplsys-systematic-correction-20261127/ | VC6 前半段 | 14min | 2f/100l/14min | 无 | - [parallel-group:否] | pending |
| S23 | [P4] 部署对账与豁免登记（install.sh→逐位 diff=0→第五份 diff 留档；非零则 planctl findings 登记 deploy-waiver） | general-ops | 四位部署位 + ~/.agents/skills/task-planner | VC6 部署段 | 12min | 2f/100l/12min | 无 | - [parallel-group:否] | pending |
| S24 | [P4] 合并回 master 与清理（merge --no-ff wt/tplsys-systematic-correction-20261127→Read/log 复验→worktree remove + branch -d） | Git Master | git refs + tmp/worktrees/ | VC6 清理段 + git worktree list | 10min | 2f/60l/10min | 无 | - [parallel-group:否] | pending |

## 🔒 规范基线（Spec-Baseline）
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 | 槽 | 校验命令 | 适用S-unit | 结果 |
|---|---|---|---|---|---|---|---|---|
| SRC-1 | AGENTS.md | AGENTS.md:1 | grep -q 'skills/' AGENTS.md = canonical 源码面；grep -q 'worktree' AGENTS.md = 隔离强制 | 68be033d5251 |  |  |  |  |
| SRC-2 | CLAUDE.md | CLAUDE.md:1 | grep -q 'CLAUDE.md' AGENTS.md = 机制基线在位；git diff --stat = 改动面可核验 | 7b4f8ef5a526 |  |  |  |  |
| SRC-3 | plans/INDEX.md | plans/INDEX.md:2 | grep -q 'Auto-generated' plans/INDEX.md = 禁手改；grep 'task-tplsys-upgrade-20261117' plans/INDEX.md != complete = 状态纠正成立 | 1b61f30c2719 |  |  |  |  |
| SRC-4 | .zcode/plan-templates/README.md | template | pending | de0171ab28d0 |  |  |  |  |
| SRC-5 | .zcode/plan-templates/knowledge-brief.md | template | pending | 86cb6ef74206 |  |  |  |  |
| SRC-6 | .zcode/plan-templates/rule-clause-cascade-type.md | template | pending | 33b903318d6b |  |  |  |  |
| SRC-7 | CHANGELOG.md | agents-path | pending | 7230e1afb0c7 |  |  |  |  |
| SRC-8 | CONTRIBUTING_zh.md | agents-path | pending | 3f7004d3c7ec |  |  |  |  |
| SRC-9 | INSTALL_zh.md | agents-path | pending | e82fdcf72ecb |  |  |  |  |
| SRC-10 | README_zh.md | agents-path | pending | 1c563a6dc0df |  |  |  |  |
| SRC-11 | RETRIEVAL_EXCLUDE.md | agents-path | pending | e9692de60e9f |  |  |  |  |
| SRC-12 | examples/json-template-upgrade/review.md | agents-path | pending | c14e27132eec |  |  |  |  |
| SRC-13 | plans/task-tplsys-systematic-correction-20261127/findings.md | agents-path | pending | 0b0b843f0706 |  |  |  |  |
| SRC-14 | plans/task-tplsys-systematic-correction-20261127/plan-state.json | agents-path | pending | be5c8bcef3b5 |  |  |  |  |
| SRC-15 | plans/task-tplsys-systematic-correction-20261127/task_plan.md | agents-path | pending | 539b28e5ee4a |  |  |  |  |
| SRC-16 | plans/task-tplsys-systematic-correction-20261127/verification.md | agents-path | pending | b9d2deba36c7 |  |  |  |  |
| SRC-17 | progress.md | agents-path | pending | 71eed07d13de |  |  |  |  |
| SRC-18 | skills/plan-cost-guard/references/billing.md | agents-path | pending | 59677c682062 |  |  |  |  |
| SRC-19 | skills/task-planner/config.json | agents-path | pending | 1000e69e8653 |  |  |  |  |
| SRC-20 | skills/task-planner/install.sh | agents-path | pending | 31c956745fa3 |  |  |  |  |
| SRC-21 | skills/task-planner/lib/verify.sh | agents-path | pending | e986626c1bdc |  |  |  |  |
| SRC-22 | skills/task-planner/references/critical-rules.md | agents-path | pending | a70450c93142 |  |  |  |  |
| SRC-23 | skills/task-planner/scripts/check-drift.sh | agents-path | pending | 07fcd07164e1 |  |  |  |  |
| SRC-24 | skills/task-planner/scripts/run-selftests.sh | agents-path | pending | c238ef9dbf86 |  |  |  |  |
| SRC-25 | skills/task-planner/scripts/session-catchup.ts | agents-path | pending | 3984f52a48ee |  |  |  |  |
| SPEC-1 | AGENTS.md | AGENTS.md:1 | grep -q 'skills/' AGENTS.md = canonical 源码面；grep -q 'worktree' AGENTS.md = 隔离强制 | 68be033d5251 |  |  | all |  |
| SPEC-2 | CLAUDE.md | CLAUDE.md:1 | grep -q 'CLAUDE.md' AGENTS.md = 机制基线在位；git diff --stat = 改动面可核验 | 7b4f8ef5a526 |  |  | all |  |
| SPEC-3 | plans/INDEX.md | plans/INDEX.md:2 | grep -q 'Auto-generated' plans/INDEX.md = 禁手改；grep 'task-tplsys-upgrade-20261117' plans/INDEX.md != complete = 状态纠正成立 | 1b61f30c2719 |  |  | all |  |

## ⚠️ 执行范围限制
| 类别 | 允许的文件 | 禁止 |
|---|---|---|
| 本轮边界 | 创建纠正计划, 示例实物, 裁决登记 | 本轮改生产代码, 部署, 合并, 切分支 |
| 实施边界 | R3/R5 机制, R2/R4 策略链, INDEX/历史计划状态, 必要 selftest/文档 | 扩大到无关技能, 直接合并 3b8a0219, 删除未合并分支 |
| 部署边界 | installer 管理四位逐位 diff, ~/.agents 第五份 diff 留档与豁免登记 | 直接手改自动生成的 plans/INDEX.md, 新增 hook/机器门 |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护 | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |

范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## Decisions Made
| Decision | Rationale |
|---|---|
| [用户裁决 2026-11-27] 全面纠正：采纳 R2/R4，Rule 34.7 改为研究前置/审后落盘/用户授权，并同步门链与 selftest | 用户原话选择全面纠正（Recommended）；只做机制移植会继续留下策略缺口 |
| 禁止直接 merge/cherry-pick 3b8a0219；在 master 现状上等价移植 R3/R5 | 分支落后 master 244 提交；旧 init/check-template 会覆盖 master 的 JSON-first 路由与项目 JSON/MD 双形态白名单 |
| 实施阶段在 tmp/worktrees/task-tplsys-systematic-correction-20261127（分支 wt/...）基于 master 开发；计划创建阶段为纯文档，不开 worktree | 项目 §十一 实现类任务强制 worktree 隔离；避免并行会话互相污染 |
| 历史分支 wt/tplsys-upgrade-20261117 @ 3b8a0219 保留不删；plans/INDEX.md 由 sync-todos.sh --index 重生成，旧计划 Status 改 pending 并带 parked：未入 master 注记（禁手改 INDEX） | §八/既往裁决：未合并分支不得丢弃；INDEX 当前 complete ✓ 与计划正文「合并暂缓」漂移 |
| [template-select] 选 general 模板：本任务为技能源码/门链/计划元数据系统性纠正，非媒体或小说创作类；模板族不适用 | Rule 34 选型登记；避免被场景模板误路由 |
| legacy 计划 task-tplsys-upgrade-20261117 无 plan-state.json，以 task_plan.md 的 Status 源行为权威，显式豁免派生视图禁手改口径；INDEX 由 sync-todos.sh --index 生成，禁直接 Edit | critic C-3：INDEX 头部声明自动生成且 parse_status 不认 parked，手改必被覆盖 |
| R2/R4 本轮以文本规则+advisor/kit SOP+check-complete warn+selftest 断言承载；不新增机器门/hook（文本优先铁律），无调研回执落盘按 SOP 违规处理，机器门留后续独立任务 | critic I-1：全仓无调研回执机器门；用户本轮只授权纠正计划，新增门属范围扩张 |
| 部署对账范围=installer 管理四位 + ~/.agents/skills/task-planner 第五份实体位；第五份 diff 非零时须由 planctl add --section findings 逐文件登记 deploy-waiver（登记格式见 S10），未逐文件登记视为漂移未处置 | critic I-3：AGENTS.md §2 列五位，install.sh 只管四位，漏检会造成端点旧版 |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
| smart-merge-back --deploy rc=1：~/.continue/skills/task-planner slot 缺失导致 SWAP-FAIL；四位已成功，backup 保留人工核对 | 1 | 登记 deploy-waiver FW-33；不新建未授权部署槽位 |  |

## 🧭 指令理解迭代草稿（Rule 28.2.2 — 执行前方向对齐｜粗稿非定稿）
- **① 原始指令复述（锚）**：<逐字/等价复述，冲突以 user-session-log 原话为准>
- **② 模型理解（理解1）**：目标/对象/范围/约束/验收期望；**不做什么**：<排除项>
- **③ 思路与候选（思路2）**：推导与可选路径；**歧义门控**：`明确-按默认路径` / `歧义-待确认`（列 2-4 选项+推荐+理由）
- **④ 大体执行方向（思路3/4）**：阶段/步骤预判与验收口径（草稿，非计划外承诺；后续以计划/VC 为准）

## 🔒 不变量声明区（Rule 73.3 — 声明后改动须走 73.2 对齐三问）
| 三态 | 条目 | 来源锚 |
|---|---|---|
| 🔒 不变量 | <Goal/VC 表/用户需求原文 R 条目/风格与质量约束，逐条列> | <task_plan.md 对应章节锚> |
| 🔀 可变量 | <执行细节/工序排期/工具选型/S-unit 拆分> | - |
| 📈 学得量 | <执行期新事实/教训/锚点→findings.md/notepad-learnings.md；禁反向改写不变量> | findings.md |

## 🔒 规范基线（Spec-Baseline，Rule 51.15 — 含已确立硬约束时必填）
> 维度=开放标签，经 `.source-registry.tsv` 声明，机制零枚举（Rule 114.0）。
| spec_id | 约束原文(verbatim) | 来源锚(path:line) | 双向判定式 | 来源 sha256 |
|---|---|---|---|---|
| <如 SPEC-DUR-01> | <如 单镜头时长 4-12s> | <弧规格:5 / skill:53> | <4s≤单镜≤12s；越界即FAIL，禁NOTE豁免> | <sha256 或 n/a(文本片段)> |
2026-11-24 task-session-regression-20261124：修改既有文件的任务，把必保事实以 `MK<n>` 登记在本表——四列对应：目标文件（`spec_id` 列写 `MK<n>` + 目标文件路径）/ 字面片段（`约束原文(verbatim)` 列写必保事实词原文）/ 真源锚（`来源锚(path:line)` 列写派发材料包或事实源出处）/ sha（`来源 sha256` 列写片段摘要或 n/a）；`双向判定式` 列写固定串查证式（如 `grep -cF` ≥1）。
确无可保事实时登记 `MK-NA` 并写明理由，格式：`MK-NA | 无既有事实需保（理由…） | n/a | none(固定串查证不适用) | n/a`；禁止留空。
MK 与 `MK-NA` 均在计划期登记并随 attest 锁定（Rule 51.15 基线锁定口径）。

## 📦 进度产出基线（Rule 111 进度产出防倒退）
| 基线项 | 动工前快照 | 关键产出/指标 | 禁倒退清单 | 状态 |
|---|---|---|---|---|
| <如 B-01 模板数量与结构> | <动工前可复核快照/证据锚> | <关键产出与指标> | <禁止删除/降级/替换项；净效果<0 禁止> | <已登记/已回填/none-justified> |
> 无候选时：在上表填一行 `none-justified | <理由> | n/a | n/a | 已登记`（禁止留空/静默省略）。

## 🧩 输出示例与格式契约（Rule 113 — 凡声明输出格式必给可直接查看的完整示例）
> **强制**：本计划中任何交付物一旦声明输出格式或结构（JSON / YAML / Markdown 表格 / CSV / 文件树 / API payload 等），必须在此给出至少 1 个完整可读示例 + 1 个同结构可复用模板，并映射至少 1 个已存在 VC。无格式交付物写 `none-justified（理由）`，禁留空。
| id | 交付物 | 格式 | 对应 VC | 完整示例 | 可复用模板 |
|---|---|---|---|---|---|
| OE-1 | article.json | JSON | VC-1 | 见下方「完整示例」代码块 | 见下方「可复用模板」代码块 |
### 示例 OE-1 · article.json
- **格式**：JSON
- **对应 VC**：VC-1
**完整示例（可直接查看；字段/层级/类型必须是真实交付物形态，禁省略号与 TBD）**：
```json
{
  "title": "示例标题",
  "count": 3,
  "tags": ["示例标签"]
}
```
**可复用模板（与示例同字段集、同层级，值用占位符；供执行期直接复制填写）**：
```json
{
  "title": "<TITLE>",
  "count": <INT>,
  "tags": ["<TAG_1>", "<TAG_2>"]
}
```
**示例模板（新任务从这里复制）**：上方 `json` 围栏可替换为 `yaml` / `markdown` / `text`；表格类交付物用 Markdown 表格并保留表头 + ≥1 行数据；文件树类用 `text` 围栏给出完整目录层级。填写纪律见 Rule 113.2 / 113.4。

## 🛡 双轮质检与同步完整性声明（Rule 103 — 计划期设计位，standard/full 必填，mini 豁免）
| 登记项 | 值 |
|---|---|
| 双轮质检适用面 | （派发型实质产出 S-unit 清单或「默认全适用」） |
| 豁免登记 | （逐 S-unit+豁免理由；无则写 none） |
| 多文件变更集预判 | （预判触发 103.6 核对清单的 Phase/S-unit；无则写 none） |

## 🎯 核心目标达成裁决（Rule 58.5 — 含目标型需求([目标]标注)的任务终验必填）
| 字段 | 值 |
|---|---|
| **目标型需求** | （R 行编号，如 R1/R3） |
| **裁决** | `solved` / `partial` / `not-solved`（三选一必填） |
| **解决证据锚** | （file#锚点/取证记录行；solved 必填） |
| **未解决面+原因** | （partial/not-solved 必填） |
| **已排除路径** | （not-solved 必填：试过什么+为何不行） |
| **下一步建议** | （not-solved 必填：可执行的下一步）（按 Rule 70：对象路径+看点+动作） |
> 纯手段型任务（用户只要动作/产物，无问题待解）可填 `n/a（纯手段型任务）`——须与需求区标注一致，禁裸豁免。

## 📋 变更标注表（Rule 74.3 — 修订方案必填，无表=无效方案）
任何对既有文件/条目的变更，制定方案时在此逐条登记；本表兼任验收清单（执行后逐行勾核，新增而产物缺失/增量而旧内容被改=FAIL）。用户新指令到达时先转标注行再动任何文件——先标注后执行。
| 编号 | 对象（文件+锚点） | 类型（新增·修改·删除·更新） | 吸收判定（增量·替代·删除） | 用户原话（逐字） | 依据（证据） | 执行动作 |
|---|---|---|---|---|---|---|
| CA-1 | <示例: 文件:锚点> | 新增 | 增量 | <用户原话> | <证据> | <执行动作> |

## 📚 必要知识储备（任务知识库对齐 — 开工前必填）
> 目的：对齐任务知识库。列出本任务依赖的规范/文档/文献/图书等知识源，Phase 1 开工前逐项确认可获取；`必读` 项无法获取 → STOP 记入 findings.md Errors，禁止凭记忆硬写。
| 类别 | 名称/主题 | 定位（路径/URL/版本/commit SHA） | 必读级别 | 已确认 |
|---|---|---|---|---|
| 规范/标准 |  |  | 必读/参考 | ☐ |
| 官方文档 |  |  | 必读/参考 | ☐ |
| 项目内部文档/知识库 |  |  | 参考 | ☐ |
| 文献/论文 |  |  | 参考 | ☐ |
| 图书/教程 |  |  | 参考 | ☐ |
**填写规则**：① `定位` 必须可唯一定位（绝对路径/URL+版本）；② `必读` 项缺失 → 停止执行并在 Errors Encountered 登记；③ 引用格式对齐 SKILL.md「调研类操作·强制引用格式」。
- [ ] 规范/标准 · 已确认
- [ ] 官方文档 · 已确认
- [ ] 项目内部文档/知识库 · 已确认
- [ ] 文献/论文 · 已确认
- [ ] 图书/教程 · 已确认

## ⚠️ 核心问题定义（强制 - 任务开始前必须回答）
**核心问题**: [解决这个问题后，结果能交付吗？]
**核心问题判断**:
**如果无法回答核心问题，禁止开始任务！**
- [ ] 核心问题解决后，产品/结果能交付吗？
- [ ] 核心问题不解决，其他工作都白费吗？
- [ ] 核心问题的解决方法是清晰的、可执行的？

## 🔍 调研需求与检索计划（Rule 75.1 — 计划期调研需求三态分析）
| S-unit/子目标 | 三态 | 检索关键词（≥2） | 检索渠道（63.2 四步链） | 预期产出形态 | 网络解难评估（R5） |
|---|---|---|---|---|---|
| <S-unit id> | LOCAL-ONLY / NET-RESEARCH / NET-DATA-DEPENDENT | <关键词1>、<关键词2> | WebSearch / Doc Search Agent / research-assistant / GitHub CLI / Forum Search Agent | <findings 小节 / 现成实现 / 媒体参考> | <是/否/不适用> |
> 三态判定：LOCAL-ONLY=本地数据可完全解决（纯机械/簿记/既定步骤）；NET-RESEARCH=需网络调研补充知识/方案/报错解法；NET-DATA-DEPENDENT=必须接入网络数据（实时信息/外部 API/媒体参考/现成实现）。无 NET-* 条目且无豁免声明=计划不完整（check-plan-dispatch 机器校验）。
| 通道层 | 入口/命令 | 失败纪律 | 证据锚 |
|---|---|---|---|
| 0 索引 | `bash <skill>/scripts/project-inventory.sh --root <root> [--check]` | 索引缺失/失败→记录后进声明源扫描 | `[inventory]` |
| 1 声明源扫描 | spec-scan / `.source-registry.tsv` 命中源 | 未命中/失败→进历史层 | `[source-scan]` |
| 2 历史 | plans 历史 / history-miner | 未命中/失败→进知识库层 | `[history]` |
| 3 知识库/corpus | 项目知识库/corpus 检索 | 未命中/失败→进外部层 | `[corpus]` |
| 4 外部 | plan-research-router / WebSearch 降级链 | 失败→换下一外部通道；五层穷尽才可声明受限 | `[external]` |
> Rule 115 通道接线（2026-11-26 task-research-channels-20261126）：调研第 0 步=project-inventory 索引；五层通道失败纪律=当轮换层+留证据，五层穷尽才可声明受限。

## 🔍 证据面清单（Rule 58.1 — 调研/分析/评估/归因类任务计划期必填）
| 证据面 | 取证对象（可指名） | 取证方式 | 落盘锚（54.5 格式） | 状态 |
|---|---|---|---|---|
| ① 自身样本 | （自身内容/产品/数据） |  |  | ☐ |
| ② 对标样本（58.2 强制） | （竞品/同类成功案例/历史基线，≥1 个可指名） |  |  | ☐ |
| ③ 外部约束 | （平台规则/市场环境/算法机制） |  |  | ☐ |
> 归因类结论（为什么没流量/为什么不如人）在 ② 未完成第一手取证前禁止产出（58.2 无对标取证=无据结论）。
- [ ] ① 自身样本 · 状态
- [ ] ② 对标样本（58.2 强制） · 状态
- [ ] ③ 外部约束 · 状态

## Current Phase
Phase 1

## Next Step
[一句话下一步动作]

## 🧰 工具选择与编排（Rule 40 — 计划期主动分析）
| Phase | 命中工具面（40.1 六类） | 选择理由 |
|---|---|---|
| Phase 1 | [如: Agent 子代理 executor(sonnet-1)] | [一句话理由] |
**workflow 编排判定（Rule 40.4）**: [命中 39.8 激活条件（独立并行 ≥3 S-unit 可 fan-out / 长链编排型 / 用户点名）→ 登记『CreateWorkflow 路由（39.8 条件命中）』并执行期按 39.8 三件套主动创建；未命中 → Rule 21.4 独立性守门调度（并行默认+声明制）]
**/goal 对齐（Rule 40.3）**: [本计划 Goal+VC 即 session goal 的证据源;如用户已用 /goal 锚定本任务,在执行范围或 Goal 段注明映射;/goal 为用户侧 harness 命令,技能层不可代调]

## 🛡 防倒退终检（交付/合并前强制）
| 检查项 | 判定方法（机器/可复核） | 证据锚 | 结果 |
|---|---|---|---|
| 既有能力未削弱 | 对照 📦 基线逐项：无未登记删除/降级/替换 | <grep/diff/路径锚> | <PASS/FAIL> |
| 模板解析兼容 | 模板/守卫解析与既有触点兼容（按任务触点验证） | <命令/输出锚> | <PASS/FAIL> |
| 净效果≥0 逐项对照 | 变更涉及既有产出时：消费方影响已登记且净效果≥0（对照 Rule 111.3） | <登记/证据锚> | <PASS/FAIL/不适用> |
| selftest 同集零增量 | 与动工前基线 FAIL 集对比无新增 FAIL | <baseline/final diff> | <PASS/FAIL> |
| 部署位无漂移 | 部署位与产物逐位对照无漂移（按任务部署机制实测） | <diff=0 清单/锚> | <PASS/FAIL/不适用> |
> 净效果判据（Rule 111）：既有产出的删除/降级/替换须登记消费方影响评估且**净效果≥0**，否则 `BLOCK`（禁止拆东墙补西墙，`[PROGRESS-REGRESSION]`）。

## 🔁 收尾回读梳理记录（Rule 84.14 — 迭代环留痕，交付前必填）
| 轮次 | 发现（偏移/遗漏/未利用知识） | 处置（修复动作+证据） |
|---|---|---|
| 1 |  |  |

## 🧹 收尾对齐与清理（交付前必填）
| 类别 | 检查项 | 判据 | 证据 |
|---|---|---|---|
| 对齐 | 口径计数 / 冲突条款 / 行数快照 | 冲突锚 grep 无本任务新增命中 | progress `[align-final]` 行 |
| 清理 | Skill 说明 Markdown（SKILL.md/references/templates）中的历史旁注 / 过期注 / 残留物；**代码文件注释不在清理范围、受保护** | 本任务新增痕迹注为 0（代码注释不计入） | progress `[cleanup-final]` 行 |
范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释不进 Agent 上下文、便于后期理解，属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。

## 🔀 隔离决策（冲突分析 — 实现类默认首选 worktree）
| 字段 | 值 |
|---|---|
| `conflict_scan` | `safe` / `risk`（信号①-⑤ 摘要） |
| `isolation` | `worktree`（实现类默认首选） / `direct`（纯文档/调研或用户否决） |
| `worktree_path` | `<project-root>/tmp/worktrees/{{TASK_ID}}` 或 n/a(Rule 100:tmp/ 入 .gitignore) |
| `branch` | `wt/{{TASK_ID}}` 或 n/a |
| `merge_back` | `pending` / `merged(<commit>)` / n/a |
> 契约详见 `{{TASK_PLANNER_ROOT}}/references/worktree-isolation.md`（决策矩阵/生命周期/合并回合约/反模式）。

## 📊 FMEA 预演（规划期 — v063 方法论引入，指针 {{TASK_PLANNER_ROOT}}/references/methodology.md §R2）
| Phase | 失败模式 | S(1-10) | O(1-10) | D(1-10) | RPN=S×O×D | 预设兜底动作（RPN>100 必填，对齐 22.3 ①-⑤） |
|---|---|---|---|---|---|---|
| Phase 1 | （示例）依赖配置缺失 |  |  |  |  |  |
**填写规则**：RPN>100 的 Phase → 兜底动作列必填（写清走 22.3 哪一档：改派/拆细/降档/主进程接管/AskUserQuestion）；RPN≤100 可留空。本表是规划期预演，执行期实际失败仍走 Rule 22.3 完整兜底链，两者不互相替代。（AskUser/呈报按 Rule 70 四要素）

## 🔁 原生 Todo 同步（S1–S5 强制）
| Phase | Todo 已建 | 最近同步时间 | 备注 |
|---|---|---|---|
| Phase 1 | ☐ |  |  |
| Phase 2 | ☐ |  |  |
| Phase 3 | ☐ |  |  |
| Phase 4 | ☐ |  |  |
| Phase 5 | ☐ |  |  |
**基线组 B1-B11（S1 建组必含，B1-B5 逐字保留；B6-B8 不动；2026-11-24 task-session-regression-20261124）**：
B1 修改后验证 / B2 Phase翻转校验 / B3 终验VC复验 / B4 收尾回读 / B5 Todo终态 / B6 引擎检测（OpenSpec/Superpowers）/ B7 对齐核查 / B8 worktree核验 / B9 任务开始前备份 / B10 修改后备份 / B11 Git差异分析与处置。
B9 基线快照：`bash <skill>/scripts/git-baseline.sh snapshot <plan-dir>`；B10 检查点：`bash <skill>/scripts/git-baseline.sh checkpoint <plan-dir> --label <id>`；B11 差异分析：`bash <skill>/scripts/git-baseline.sh diff <plan-dir>`。B9-B11 完成判据=sidecar 证据 `<plan-dir>/.git-baseline.json`，非 todo 勾选。
门禁：B6 未留痕不得声称按引擎推进；B8 未勾实现类不得直接改主树；B9 无基线证据=受管写入未完成；B10 无检查点=Phase 禁 complete；B11 unresolved>0=Phase 禁 complete 且禁出 outcome；缺失（含 B9-B11）=S3 当次重建。
> 契约详见 `{{TASK_PLANNER_ROOT}}/references/todo-sync.md`（映射规则/工具选择/hook 响应协议/反模式）。
- [ ] Phase 1 · Todo 已建
- [ ] Phase 2 · Todo 已建
- [ ] Phase 3 · Todo 已建
- [ ] Phase 4 · Todo 已建
- [ ] Phase 5 · Todo 已建

## Key Questions
1. [Question to answer]
2. [Question to answer]

## Decisions Made
| Decision | Rationale |
|---|---|
|  |  |

## Errors Encountered
| Error | Attempt | Resolution | Prevention（Rule 31 指针） |
|---|---|---|---|
|  | 1 |  | → progress.md Error Log |

## Notes
- Update phase status as you progress: pending → in_progress → complete
- Re-read this plan before major decisions (attention manipulation)
- Log ALL errors - they help avoid repetition

## 🚨 Drift Log（漂移检测记录）
| 时间 | 检测结果 | 涉及VC | 结论 |
|---|---|---|---|
|  |  |  |  |

## 📦 Batch Report（批量处理质量门控 — Rule 18.6,批量任务必填）
| 字段 | 值 |
|---|---|
| `total` | n/a（非批量任务或填写实际数量） |
| `success` | n/a（非批量任务或填写实际数量） |
| `failed` | n/a（非批量任务或填写实际数量） |
| `failure_rate` | n/a（非批量任务；批量时填实际比率，>5% → STOP;>20% → 熔断回滚） |
| `sampled_pass` | n/a（非批量任务；批量时填运行后抽 10% 结果） |
| `sampled_fail` | n/a（非批量任务；批量时填运行前抽 2 结果，>0 → 整批熔断） |
| `pre_check` | n/a（非批量任务；批量时填 Q1:否/Q2:有/Q3:能） |
| `rollback_point` | n/a（非批量任务；批量时填回滚点，为空 → 禁止批量） |

## 📊 委派统计（Rule 25.4 — 终验前必填）
| 字段 | 值 |
|---|---|
| 子代理执行 Phase 数 / 总 Phase 数 | / |
| 主进程直做 Phase 清单 | （含例外理由） |
| 委派率 | （< delegation_rate_floor 默认 0.7,或含白名单外理由 → 最高 PARTIAL） |
| 激活子代理数（Rule 96.5） | （Agent() 派发总次数） |
| 最大并行宽度（Rule 96.5） | （并行组数 / 最宽组宽,如 2 组 / 最宽 3） |
| 串行化例外理由（Rule 96.4） | （逐组一句话;无则写 none） |

## 🔗 Subagent Handoff 登记表（Rule 22.5 必填）
| # | 时间 | subagent_type | 任务目标(≤1 句) | 状态 | 结论摘要(≤3 行) | 证据(file:line) | findings 落点 | checkpoint 路径 | 备注(rescue/retry/verify_done) |
|---|---|---|---|---|---|---|---|---|---|
| 1 |  |  |  | queued |  |  |  |  | - / 0 / ☐ |
| 2 |  |  |  |  |  |  |  |  | - / 0 / ☐ |
| 3 |  |  |  |  |  |  |  |  | - / 0 / ☐ |
- [ ] 1 · 备注(rescue/retry/verify_done)
- [ ] 2 · 备注(rescue/retry/verify_done)
- [ ] 3 · 备注(rescue/retry/verify_done)

## 🔗 Chain 区块交接配置（可选）
### Chain 模式
| 字段 | 值 |
|---|---|
| **chain_mode** | `single` / `linked`（串行接力）/ `fan-out`（一对多派发） |
| **current_block** | Block 1 |
| **handoff_on_complete** | ✅ 是 / ❌ 否 |
### Block 1: [本块名称]（当前块）
| 字段 | 值 |
|---|---|
| **goal** | [本 block 独立目标] |
| **depends_on** | none |
| **passes_to** | Block 2: `[交接产物路径]` |
| **status** | in_progress / pending / complete |
### Block 2: [下游块名称]
| 字段 | 值 |
|---|---|
| **goal** | [下游 block 目标] |
| **depends_on** | Block 1 → `[交接产物路径]` |
| **passes_to** | Block 3: `[...]` |
| **status** | pending |
### 🔗 Handoff 追踪表
| Block | 状态 | 交接产物路径 | 验证命令 | 实际完成时间 |
|---|---|---|---|---|
| Block 1 | - | - | - | - |
| Block 2 | - | - | - | - |
---
