# 设计：plan-template-kit 对齐 task-planner 规范并补齐模板 spec_version=2（task-kit-align-spec2-20261208）

日期：2026-12-08 · 状态：方案 A 与两项范围裁决已获用户批准 · 关联计划：`plans/task-kit-align-spec2-20261208`

## 背景与用户裁决（原话锚）

- 初始指令：「升级当前项目的 模板 来对齐到最新版本确保执行 确保模板完全支持最新模板规范和 skill」。
- 用户纠正（第 1 次）：「你应该先对齐，确保 plan-template-kit 是否已经对齐到 task-planner 规范，因为如果模板技能都偏移那么升级也是没有意义，先优化 plan-template-kit 再做模板升级」。据此重排顺序：kit 先、模板后；纠正前不改任何模板。
- 已批准裁决：① 目标版本保持 `spec_version=2`（修漂移，不递增规范版本、不做全量 v3 retrofit）；② 仓库源码改完并复验后部署全部 5 宿主位（`~/.zcode`、`~/.claude`、`~/.config/opencode`、`~/.cursor`、`~/.agents`），部署前备份、逐位 diff 判向、部署后 `verify.sh` 对账；③ 采用方案 A「规范源单一化 + 守卫归位」。

## 实态证据（本会话实读与子代理复现，非推测）

- 仓库 canonical `skills/plan-template-kit/SKILL.md:8` 与部署位同名文件均声明 `spec_version=2`；`references/principle-template-registry.md:40` 机器锚 `SPEC_VERSION=2`。部署位与仓库 `diff -rq` EXIT=0，无版本/内容漂移。
- 专用审计报告：`BLOCK-3 / DRIFT-6 / 提示-2`。实态计数：`templates/json/*.json`=35、`templates/variant/*-type.md`=31、`templates/**/*.md`=46、`template-catalog.sh list --json --scope all` → json=35 / legacy=33 / total=68。
- BLOCK-1：`SKILL.md:31` 与 `template-mapping.md:261` 称 130.1a 守卫在 `scan-template-spec.sh`，该脚本实只查 `spec_version/pruned`；两块+三要素断言实住 `check-template-principles.sh`。
- BLOCK-2：`scan-template-spec.sh:94-126` 以 MD 遍历映射 JSON，`rule-clause-cascade.template.json` 无 MD 从不扫描，`decision-point`/`dirty-worktree`（均 `spec_version=1`）因 root-aux 豁免被跳过；实跑仍 `OUTDATED: 0` rc=0（假绿）。
- BLOCK-3：`selftest-template-principles.sh:84` TP-08 调用 kit 目录不存在的 `rules-lookup.sh`（实体在 task-planner），实跑 `Total:8 PASS=7 FAIL=1`；`:86` TP-07 断言 `spec_version=1`，靠注册表历史串假通过。
- DRIFT：计数六处过时/自相矛盾；Rule37 矩阵缺 `longform-continuity` 却多列 `decision-arbiter`；kit 自述「不执行机械动作」与 kit/scripts 内 5 个门控脚本实体相反（task-planner 侧为 14 行转发壳）；`critical-rules-template.md` 指向已删除的 `critical-rules.md` 与 `part01..08`；守卫常量仍 v1；kit 未承接 task-planner「模板执行链 P0」；`rule-clause-cascade` 在 kit references 零记录。
- 已向用户展示的产出示例实物：`inject-template-lineage.sh:198-205`（`ensure_kit()` 把 kit SKILL 回写为 v1）与 `selftest-template-principles.sh:85-90`（TP-07 断言 v1），均附真实片段 + 同结构目标态占位 + 审查命令。

## 根因（单一主断点）

2026-12-05 的 spec_version=2 升级只改了 kit SKILL 声明、注册表与模板区块，未走完 `retrofit-sop.md` 第 2 步（注册表/引用面同步）与第 6 步（版本历史登记），且门控文案与门控实现分家。后果：脚本反向降级权威源、自测反向锁定旧版本、扫描器按 MD 遍历造成 JSON-only 盲区与假绿；下游 2 个模板因此滞留在 v1。其余现象均为该断点的副作用。

## 方案（已选 A）

| 方案 | 做法 | 取舍 |
|---|---|---|
| **A（已批准）** | 以 kit SKILL 的 v2 为唯一源，硬编码 v1 全部改为解析；扫描器改 JSON 目录遍历并承载 130.1a；BLOCK/DRIFT/提示一次对齐；再补模板并部署 | 根治假绿与反向降级；符合项目 §2.6 通用性改造，机制零写死 |
| B | 只改文案指向别的门，修 selftest 与 2 个 JSON | 盲区与计数漂移保留，下次复发，不满足「完全支持」 |
| C | 只修 3 个 BLOCK | DRIFT 与模板留下一轮，「对齐」不完整 |

## 改动清单（What + Why，逐条可追溯）

| ID | 级别 | 路径 | 当前 | 目标 | 验收 |
|---|---|---|---|---|---|
| B1 | BLOCK | `skills/plan-template-kit/scripts/scan-template-spec.sh`；`SKILL.md:31`；`references/template-mapping.md:261` | 130.1a 文案在 scan，断言在另一脚本 | scan 增两块 id/anchor 与 note 三要素（规格/执行体/产出落点）真断言；文案随之归位 | 缺块夹具 rc=1；全量 rc=0 |
| B2 | BLOCK | `skills/plan-template-kit/scripts/scan-template-spec.sh:94-126` | MD 遍历映射 JSON，JSON-only 免扫 | 以 `templates/json/*.json`（35）为遍历权威，MD 仅教学映射；豁免显式登记而非静默跳过 | 输出证明覆盖 35，JSON-only 被判定 |
| B3 | BLOCK | `skills/plan-template-kit/scripts/selftest-template-principles.sh:84-90` | TP-08 路径不存在；TP-07 断言 v1 | 路径改指 task-planner 侧 `rules-lookup.sh`（复用脚本内 CORE_SCRIPTS 解析）；TP-07 断言 `SPEC_VERSION=2` + 禁 v1 负控制 | 8/8 PASS |
| D1 | DRIFT | `SKILL.md:23,26`；`template-guide.md:29,110,143`；`critical-rules-template.md:8,13,30,43,70,80` | 33/29/45 与自相矛盾的 35/31 | 统一 JSON=35、variant=31、MD=46、知识储备=35/46 | grep 计数无旧值残留 |
| D2 | DRIFT | `references/template-mapping-mechanism.md`；`critical-rules-template.md:30` | 矩阵缺 `longform-continuity`、多列 `decision-arbiter`，行数写 30 | 补该行、标注 `decision-arbiter` 无变体、行数改 31+general | 矩阵逐项与变体目录对账 |
| D3+D6 | DRIFT | `skills/plan-template-kit/SKILL.md:13,24,49-52` | 自述「不执行机械动作」；仅两条旧使用入口 | 重写为「知识权威层 + 门控实现层（kit/scripts 实体、task-planner 14 行转发壳）」；新增「模板执行链 P0 五步」映射节，kit 承担第 2 步 | 与 `task-planner/SKILL.md:53-60` 五步逐条对应 |
| D4 | DRIFT | `references/critical-rules-template.md:4,6,30,63,67,92,114` | 指向已删 `critical-rules.md` 与 `part01..08` | 改指 `task-planner/scripts/rules-lookup.sh path critical-rules` 合成源，清除幽灵指针 | 全仓 grep 无死链 |
| D5 | DRIFT | `scripts/check-template-principles.sh:2,160,286`；`skills/task-planner/scripts/template-catalog.sh:414,524,529-536` | 版本常量/derive 默认 v1 | 常量升 2；derive 默认改为解析 kit 当前 spec | 派生模板不再产出 v1 |
| S1 | 提示 | kit references（清单节） | `rule-clause-cascade.template.json` 零记录 | 补一条清单记录 | 清单与 JSON 目录对账 |
| T1 | 模板 | `skills/task-planner/templates/json/decision-point.template.json`、`dirty-worktree.template.json` | `spec_version=1`，缺两块 | `spec_version=2` + `sec-research-local`/`sec-research-net` + 三要素 note（按 JSON blocks 结构） | JSON 校验 + scan 判 v2 |
| T2 | 登记 | `references/retrofit-sop.md` 版本历史、`CHANGELOG.md` | 历史仅 v1；CHANGELOG 无 v2 | 补 2026-12-05 spec_version=2 行与 CHANGELOG 条目 | 与 SKILL 声明一致 |

## 顺序与依赖

1. worktree：`tmp/worktrees/task-kit-align-spec2-20261208`，分支 `wt/task-kit-align-spec2-20261208`；基线 master 当前 HEAD。
2. kit 对齐 B1→B3、D1→D6、S1（含 task-planner 侧 D5 的 derive 默认值最小联动）；**不触碰任何模板**。
3. kit 守卫复验：scan、selftest-template-principles、check-template-principles 全绿；未全绿不得进入第 4 步（这是本次纠正的核心约束）。
4. 才做 T1/T2 模板补齐与登记。
5. 全量回归：`run-selftests.sh --fresh`、`verify.sh`、`bash -n`、`py_compile`；FAIL 集与动工前基线对比零新增。
6. worktree 干净 → 合并回 master → 备份 5 宿主位 → `install.sh` 部署 → 逐位 `diff -rq` + `verify.sh` 对账 → 清理 worktree/分支。

## 验收命令与预期输出

```bash
bash skills/plan-template-kit/scripts/scan-template-spec.sh --target-spec 2
# CURRENT-SPEC: 2 / OUTDATED: 0 / rc=0，且输出可数出 35 个 JSON 判定

bash skills/plan-template-kit/scripts/selftest-template-principles.sh
# Total:8 PASS=8 FAIL=0（当前 7/1）

bash skills/task-planner/scripts/check-template-principles.sh <任一受管计划>
# PRINCIPLES-COVERAGE PASS / rc=0

bash skills/task-planner/scripts/template-catalog.sh list --json --scope all --include-installs
# json=35 / legacy=33 / total=68

bash skills/task-planner/scripts/run-selftests.sh --fresh
# 零新增 FAIL（与基线对比）

TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh
# N pass / 0 fail，rc=0
```

## 风险、回滚与不做

- 风险：扫描器改遍历源会放大覆盖面，旧计划/辅助模板可能新报 OUTDATED → 处理方式是显式登记豁免理由，不用静默跳过；D4 改指针可能影响既有引用 → 改后全仓 grep 复核。
- 回滚：全部改动在独立 worktree；未合并前 `git worktree remove` 即丢弃；部署前逐位备份，对账失败按备份回滚。
- 不做：不递增 `spec_version`（用户裁决）；不在 kit 未复验前改模板；不把单一案例写死进机制（项目 §2.6）；存量 17 处 `plans/*` 历史 v1 与 format-contract 元信息缺口不在本轮范围；不部署到未列出的宿主位。
