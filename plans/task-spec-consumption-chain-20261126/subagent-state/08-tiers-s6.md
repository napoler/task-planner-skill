# S6 checkpoint — check-tier-consistency.sh / check-template-type.sh 增量

## 2026-11-26T02:30:40+08:00 start
- 执行体: Code Assistant（宿主降级通道 general-purpose）
- 范围: 仅 `$WT/skills/task-planner/scripts/check-tier-consistency.sh`、`check-template-type.sh`（worktree: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-spec-consumption-chain-20261126）
- 规范携带 22.4e: 不加派发前拦截 / 不新增 hook / 不改 cli/config.json；纯 bash，既有退出码语义不破坏；禁碰 git
- MK3 必保: general 恒合法（check-template-type.sh 现有白名单行为保留），本单元只做增量
- 已读: 两文件全文（含头注释 What/Why 与退出码契约）；plan-brief.md §4（4.1-4.8，尤其 §4.8 工程约束）；07-init-s5.md 检查点范式
- 计划: ①F1 反向错配硬错 + 项目模板存在性提示（计入 FAILS、豁免标记）②F2 同一循环并入项目级 `*-type.md` ③bash -n + 5 组夹具 + MK3 回归 ④删夹具并落本检查点

## 2026-11-26T02:32:10+08:00 progress
- 两文件改动落盘（仅此两文件，均在 worktree 内）:
  - F1 `check-tier-consistency.sh`: 头注释增 What/Why（S6 2026-11-26）；新增块在声明抽取后统一初始化 FAILS 并做两项判定——①`grep -o '"template_ref"[^,}]*'` 读同目录 plan-state.json，basename 含 mini-lite/l0-lite 且行首 `plan_tier=standard` → 精确文案 `✗ template_ref=mini-lite(.template.json) 但 plan_tier=standard（反向错配，不受 warn 默认影响）` + FAILS++；②plan-dir 祖先链查 `.claude|zcode/plan-templates` 目录存在 + 三形态抽取 `template_type` ∈ {general, mini-lite} + 无 `[template-select]` 行 → `⚠ 项目级模板存在（...）但 template_type=... 未登记 [template-select] 理由（计入 FAILS；计划期登记 [template-select] <理由> 即豁免）` + FAILS++。SKIP 分支加 `FAILS -eq 0` 守卫；删除原后置 `FAILS=0` 重置（注释说明原因），既有 0/1/2 三态语义与 mini/L0 判定块不变。
  - F2 `check-template-type.sh`: 头注释增 S6 What/Why；既有 `_pj_types` 同一 `ls` 块追加 `ls "$_pj_root"/*-type.md` 并沿用 sed 去 `-type.md` 后缀，无新增向上遍历；general 恒合法与四形态抽取零改动。
- 语法门: `bash -n` 两文件 → BASH_N_OK（rc=0）；`git diff --check` 两文件 → rc=0。

## 2026-11-26T02:33:02+08:00 evidence（夹具 /tmp/s6-fixture-20261126，已删除）
- ① F1 反向错配（mini-lite.template.json + `plan_tier: standard`）→ rc=1，逐字命中「反向错配」与规定文案。
- ② F1 无错配（longform.template.json + standard）→ rc=0，输出无「反向错配」。
- ③ F1 项目模板存在 + 行首 general + 无豁免标记 → rc=1，提示行含「计入 FAILS」与「计划期登记 [template-select] <理由> 即豁免」。
- ④ F1 同夹具加 `[template-select] 项目模板未覆盖本次纯文档场景` → rc=0，提示行消失（豁免生效）。
- ⑤ F2 项目级 `.claude/plan-templates/longform-story-creation-type.md` + `template_type: longform-story-creation` → `[template-gate] OK` rc=0；无效类型仅用于打印 `合法值:`，白名单尾部含 `longform-story-creation`。
- ⑥ MK3 回归: F2 在含项目模板与无项目模板两处 `template_type: general` 均 `[template-gate] OK` rc=0。
- ⑦ 补测: `l0-lite.template.json` + standard → rc=1 命中反向错配；HTML 注释形态 `<!-- template_type: mini-lite -->` + 项目模板无标记 → rc=1 命中提示行。
- ⑧ 自测回归（均 rc=0）: `selftest-tier-consistency.sh` 8/8、`selftest-gate-injection.sh` 11/11、`selftest-template-json.sh` 39/39、`selftest-template-lifecycle.sh` 24/24。
- 约束核对: 未加 hook / 未加派发前拦截 / 未改 cli/config.json / 未执行任何 git 写操作 / 未触碰其他 worktree / 未改 StoryLab。

## 2026-11-26T02:33:20+08:00 done
- 全部验收项通过；夹具已于 2026-11-26T02:33:02+08:00 实测删除（FIXTURE_REMOVED）。
- 未写 `findings.md`: 该文件为 plan-state.json 的 render 派生视图（项目 AGENTS.md §5 禁手工 Edit），本单元证据全部落本检查点，交主进程统一 render 回填。
- 工作树状态仅新增本单元两个 M 项（其余 M/?? 为其他单元既有产出），未做合并或提交（SPEC-3）。
