# lean-refine 报告 — skill 布局统一（消除 review-library 二级分类）

- 日期：2026-12-09
- 判定：**功能等价 + 结构简化**（净复杂度下降），非"看起来简洁"
- 任务性质：11 个 review skill 从二级平铺到顶层 + 安装/门去池分支 + 规则固化；行为语义（审查维度/清单/输出合约）零改

## S0 基线快照

| 指标 | 改前（基线） | 改后 |
|---|---|---|
| skill 存放层级 | 2 类（顶层 25 + 二级池 11） | 1 类（顶层 36） |
| 宿主位软链 | 5×11=55 个回指 `task-planner/review-library/<n>` | 0（55 个顶层实体目录） |
| 池特例代码 | install-companion 池分发 1 处 + smart-merge-back `install_pool_links` 1 函数/2 调用 | 0 |
| registry review 行 src_path | 11 行指向二级路径 | 11 行 `-`（默认顶层） |
| 安装门断言 | selftest-review-library RL-01..15（池口径，实测 2 PASS/13 FAIL） | RL-01..16（平铺口径，16 PASS/0 FAIL） |
| verify.sh | 36 pass / 5 fail（stub drift） | 41 pass / 0 fail |

## 候选清单（D 类：D2 双源 / D6 冗余分支）

| 位置 | 类别 | 处置 | 证据 | 理由 |
|---|---|---|---|---|
| `install-companion.sh:195-216` 池分发分支 | D6 冗余分支 | SAFE-DELETE | 子代理实证：平铺后通用 `skills/*/`+`find maxdepth 5` 已覆盖 | 与通用分支重复，仅服务于二级布局 |
| `smart-merge-back.sh:984-1011` install_pool_links + 2 调用 | D6 冗余分支 | SAFE-DELETE | 实证：唯一 `ln -s` 处，平铺后软链无意义 | 为弥合"源码二级/部署顶层"身份差而存在 |
| registry 11 行 src_path 二级路径 | D2 双源 | SAFE-MERGE（→`-`） | registry 头注释：`-` = 默认 `<name>/SKILL.md` | 消除"注册表路径 vs 运行时路径"双口径 |
| `selftest-review-library.sh` 池守护断言 | D2 双源 | SAFE-MERGE（重写断言，保留文件+登记行） | 用户裁决"复用门不新建脚本" | 同一门载体覆盖新终态，避免孤儿门 |
| 11 份 SKILL.md "review-library 兜底池"措辞 | D2 双源 | SAFE-MERGE（→顶层通用质量审核） | 措辞指向已删除的目录 | 分类语义残留会误导后续执行 |
| Rule 42.2 "内置兜底池"锚 | D2 双源 | SAFE-MERGE（→顶层通用质量审核技能） | 被 selftest RL-09 断言，需与门同改 | 功能语义保留、目录指向清除 |

## 等价证据（E1/E2/E3）

**E1 行为输出 diff**：
- 安装验收：`verify.sh` 部署位自检 41 pass / 0 fail（`TASK_PLANNER_ROOT` 指向部署位 task-planner）；指向 worktree 源码路径会报 5 项 `drift:references drift:templates`（薄壳 rsync 设计排除 docs/ 等，属源码对账口径差异，合并重装后归零）
- 平铺守护门：`selftest-review-library.sh` → `Total: 16 PASS=16 FAIL=0`
- registry 门：`selftest-registry.sh` → `T01-T05 PASS, rows=120`
- 断言守护：`selftest-assertion-guard.sh <new door>` → OK
- 语法：`bash -n` 7 个改动脚本全通过；`py_compile planctl.py` 通过

**E2 接口面 diff**：
- `skills/` 顶层 skill 数 25→36，11 个新顶层 skill 的 `name`（frontmatter）与改前池成员逐一相同
- 11 份 SKILL.md 的审查清单条目数改前/后均 ≥10（门 RL-07 校验）；四要素标题、输出合约 APPROVED/CHANGES_REQUESTED 保留（门 RL-06/08）
- Rule 42.2 四级检测顺序（①②③④）与"均未命中=缺口"判定保留（门 RL-09）
- registry kind=review 行仍为 11（门 RL-16）

**E3 引用完整性**：
- `grep -rln review-library skills/*/SKILL.md skills/task-planner/lib/ skills/task-planner/scripts/smart-merge-back.sh` → 0 命中
- 5 宿主位 55 个 review skill 全部为顶层实体 `<name>/SKILL.md`，0 软链、0 陈旧回指
- 部署位内容抽样无"兜底池/review-library"措辞；新会话技能列表显示顶层加载路径
- 保留的历史说明（AGENTS.md/Rule133/part04/part13/索引）为有意指向，非悬空引用

## 保留项与理由

- Rule 42.2 第④层"通用质量审核兜底"功能语义：质量门机制，与目录无关，保留（用户裁决范围不含删功能）
- alignment-review 写入前校验闸门 / 变更记录三要素：审查实质，门 RL-11/12/13 守护保留
- 11 个 skill 的审查维度、清单、证据要求、输出合约：一字未改（仅路径与身份措辞）
- 历史说明文字中的 `review-library/` 指向：说明"为何消除"，属可追溯记录，保留

## 回滚方式

- 源码：worktree 分支 `wt/task-skill-layout-unify-20261209`，合并前可整支丢弃
- 部署位：55 个顶层实体目录可删；旧软链可由历史 git 记录重建（`ln -s task-planner/review-library/<n>`），但需先恢复源码池布局
- 文本改动逐文件 git diff 可回滚

## DEFER 清单

- 无。全部候选均为功能等价处置；涉及功能语义的项（Rule 42.2 第四层、审查清单）按 KEEP 保留，未删。
