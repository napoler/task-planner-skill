# 降复杂度精简报告（Rule 124 / task-analysis-delegation-20261203）

- 时间：2026-12-03（收口期）
- 范围：Rule 126 六子条 + A1 内置步骤 + `analysis-brainstormer` 伴生体 + `analysis-delegation.md` 注册表 + 12 断言 selftest + 两处 task-dispatch 引用面（共 17 文件，worktree 内实现，已合并 9e1e51e3）。
- 方法：先列新增接口面与重复面，再逐项判 KEEP / DEFER；不删代码注释，不借精简减门。

## D1–D4 判定
| 项 | 判定 | 理由 |
|---|---|---|
| D1 复用既有内置步骤 A1 + 既有门（`sync-todos.sh` / `check-complete.sh`），未新增 hook / config 键 / 运行时门脚本 | KEEP | 最小机制面；新增门会扩大 verify/step-baseline/注册级联，收益为零 |
| D2 类别→技能映射放 `references/analysis-delegation.md` 注册表，机制零写死 | KEEP | 项目 §2.6 通用性要求；换项目只改注册表 |
| D3 子代理直调 `Skill()` 不作为主路径 | DEFER | 第一手探针 `Skill name is ambiguous for subagent`；Read-escort 已实证可行，无须为特例增加兼容层 |
| D4 全局 `skill-skill-tool/SKILL.md:43` 文档与探针不符 | DEFER | 仓外文件、未授权；只在本仓机制文档记录判据，不越权修改 |

## E1 行为输出
- `bash skills/task-planner/scripts/selftest-analysis-delegation.sh` → 12 PASS / 0 FAIL，rc=0。
- AD-11 负控制（删 `skill_read_path`）FAIL，证明门不是恒真断言。
- 改动后全量回归 FAIL 集合 == 基线 6 项（基线 148 total / 142 pass / 6 fail；8 项新增 FAIL 已按 A/B 类逐条修复并独立复验）。

## E2 接口面
- A1 内置步骤：`[analysis-delegation:PASS|N/A]` + `analysis-delegation.json`（8 字段 `class/executor/skill/skill_read_path/first_action/mode/result_ref/status`）。
- 新执行体 frontmatter：`model=sonnet-1`；`tools=Read/Grep/Glob/Bash/Write`（无 Skill）；headless 契约 + 首动作 Read + ≤10 行回执。
- 存量计划 fail-open：`if 'A1' in checks`，旧计划不因缺 A1 新增 FAIL。

## E3 引用完整性
- 三面字段一致：`critical-rules-part05.md` Rule 126.4 ↔ `examples` EX-A 8 字段 ↔ selftest REQUIRED 列表（经两轮子代理返工对齐）。
- 计数级联同步：纪元 `1-126`（`plan-constants.sh` / 索引头 / SKILL 三处）、内置步骤 21、`selftest-registry.tsv` 150 行、lean-refine/karpathy/todo-plan-integration/plan-tier 四处断言随动。
- 部署面：五位 `verify.sh` 41 pass / 0 fail；agent 文件在 `~/.zcode`、`~/.claude`、`~/.config/opencode`、`~/.cursor`、`~/.agents` 逐位存在。

## 结论
无新增重复实现或死代码可再删；剩余两项 DEFER 均为仓外/能力特例，属范围边界而非复杂度欠账。精简判定：KEEP 2 / DEFER 2 / DELETE 0。
