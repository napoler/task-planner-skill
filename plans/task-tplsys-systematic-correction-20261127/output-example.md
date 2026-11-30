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
