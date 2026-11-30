# S5 checkpoint — init-session.sh 规范基线注入 / 档位单一化 / spec-scan 守卫

## 2026-11-26T02:20:14+08:00 start
- 执行体: general-coder（宿主降级通道 general-purpose）
- 范围: 仅 `$WT/skills/task-planner/scripts/init-session.sh`（1483 行）
- 规范携带: 22.4e（不加派发前拦截/hook/不改 cli/config.json）；CLI 新参带默认；禁碰 git；StoryLab 零改动
- MK4 必保: 非 mini 档既有行为逐字节不变，仅允许新增注入与守卫调用 + 轻量档 JSON 模板显式豁免
- 已读: init-session.sh 290-470（注入函数）、470-590（注入函数后段）、590-700（档位推导）、700-860（模板/JSON 强制区）、1095-1146（注入调用点）、1180-1263（planctl init 接线）、1450-1483（收尾）；planctl.py 2652-2867（spec-scan 契约）；check-spec-baseline.sh 72-296（9 列/锚格式）；plan-brief.md 48-60、107-112
- 计划: ①锚 C 注入 ②轻量档 JSON 显式模板豁免 + 缺省档与模板同源 ③spec-scan 守卫式调用 ④五项验收夹具

## 2026-11-26T02:24:00+08:00 progress
- 基线事实确认: 现有 inject_requirement_block Gate1 只判锚 A/B，Gate2 mini 豁免整函数 return；spec-scan 仅 dry-run 打印 `id=...`/`[spec-scan] n=... (dry-run 未落盘)`，无 plan-state.json 时 rc=2；轻量档 JSON 强制区 840-850 无条件覆盖 JSON_TEMPLATE_ABS。

## 2026-11-26T02:26:09+08:00 progress
- 三处改动落盘（仅 init-session.sh）: ①inject_requirement_block 增锚 C（9 列表格 + 占位说明 + 示例行，插锚 B 之后；Gate1 三锚独立；Gate2 mini 豁免仅清 A/B；l0-lite/trivial 缩减档 INFO 跳过）②轻量档 JSON 覆盖改条件化（_TEMPLATE_SELECTED/_PROJECT_TEMPLATE_SELECTED；显式/项目级模板命中且有 JSON 时沿用）+ `_json_init_tier` 无显式 tier 时内容/项目模板取 standard ③新增 find_project_root + init 收尾 spec-scan dry-run 守卫（单行 WARN fail-open，禁 --write 默认落盘）。
- 语法门: `bash -n .../init-session.sh` → BASH_N_OK（rc=0）。

## 2026-11-26T02:28:55+08:00 evidence（夹具 /tmp/s5-fixture3-20261126，同根前后对照）
- ① standard 档（proj '' standard）: before/after 7 个 MD（task_plan/findings/progress/verification/notepad-learnings/knowledge-brief/user-session-log）`diff -q` 全 SAME；task_plan.md 锚 A=:20、B=:46、C=:66（C 为模板自带，未重复注入）；stdout diff 仅 INFO 三区块文案 + 2 行 spec-scan 新提示。
- ② mini 档（无 tier 自动 mini）: rc=0；task_plan.md:21 = `## 🔒 规范基线（Rule 51.15 — 全档位必填）`，A/B 缺席（原 mini 豁免保留）；日志含原 mini INFO + 新增锚 C 脚手架回显；`[spec-scan] n=1 must=1 ref=0 ... (dry-run 未落盘)` + `--write` 下一步提示；plan-state template_ref=mini-lite.template.json。
- ③ 显式模板轻量档（proj longform-continuity mini）: rc=0；日志 `Template routing: 轻量档沿用所选 JSON 权威源 ... longform-continuity.template.json`，无「改选 mini-lite」；plan-state template_ref=longform-continuity.template.json；MD 走 tier=mini 忽略（variant 定制优先，原行为）。
- ④ fail-open: 无 planctl.py → rc=0，单行 `[init] WARN: planctl.py 缺失，跳过 spec-scan ...` + `Planning files initialized!`；模拟 spec-scan rc=3（planctl init 正常）→ rc=0，单行 `[init] WARN: spec-scan 失败（rc=3）— 不阻断 init ...`，plan-state.json 在位。
- ⑤ 缩减档豁免: TRIVIAL_CODE_TIER=1 与 template_type=l0-lite 两夹具 rc=0，日志 INFO `l0-lite/trivial 三文件缩减档豁免 — 不注入 🔒 规范基线 区块`，task_plan.md 锚 C 计数=0。
- 约束核对: 未加 hook / 未加派发前拦截 / 未改 cli/config.json / 未执行任何 git 命令 / StoryLab 零触碰 / 无 `--write` 默认落盘。
- 未写 findings.md: 该文件是 plan-state.json 的 render 派生视图（项目 AGENTS.md §5 禁手工 Edit），本单元证据全部落本检查点，交由主进程统一 planctl render 回填。

## 2026-11-26T02:29:30+08:00 done
- 全部 5 项验收通过；夹具 /tmp/s5-fixture-20261126、/tmp/s5-fixture2-20261126、/tmp/s5-fixture3-20261126 已删除（2026-11-26T02:29:16+08:00 实测 REMOVED×3）。
- 未做: git 操作（SPEC-3）、findings.md/render 改写（派生视图归主进程）、其他文件改动。
