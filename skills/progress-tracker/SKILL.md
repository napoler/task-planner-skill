---
name: progress-tracker
description: 项目级任务进度追踪账本。维护当前项目平台配置目录（.zcode/ 或 .claude/，跟随既有；皆无默认 .zcode/）下 ledger/ 中按主题组织的结构化进度记录，跨会话累积，防止重复更新，支持进度回查与效果评估。当用户提到"进度追踪"、"追踪文件"、"长期维护任务"、"任务进度记录"、"进度账本"、"ledger"、"记录这次更新做了什么"、"查看上次更新到哪了"、"避免重复更新"、"追踪维护效果"时触发。适用于网站长期维护、开发功能路线图、内容批量更新等跨会话项目任务。
model: haiku
---

# Progress Tracker

项目级任务进度追踪账本。在当前项目根的平台配置目录（`.zcode/` 或 `.claude/`，跟随既有；皆无默认 `.zcode/`）下的 `ledger/` 中按主题维护结构化进度记录，跨会话累积。

## 核心原则

1. **先查后写**：追加条目前，先读该主题 ledger 文件，防止重复记录相同进度
2. **一事一条**：每次有意义的进度变更追加一条记录，不覆盖历史
3. **项目级优先**：数据存当前项目的平台配置目录（`.zcode/ledger/` 或 `.claude/ledger/`，不写用户级）；项目专属内容归项目所有，保持项目仓库可移植
4. **机器可查 + 人可读**：JSONL 行格式，一行一事件，可用 `grep`/`jq` 快速定位
5. **效果可评估**：条目包含"做了什么"和"预期效果/验证信号"，供后续回查

## 定位与存储路径

**项目级优先**：数据写入**当前项目根目录**（CWD 或其 git 根）的 `ledger/` 目录（位于平台配置目录内，多平台通用命名）。

**平台配置目录选取规则（多平台通用化）**：项目根已存在 `.zcode/` 或 `.claude/` 任一目录时，账本 ledger/ 跟随**已存在的那个**（`.zcode/ledger/` 或 `.claude/ledger/`）——跟随既有平台目录，禁止另造第二套；两者皆无时默认 `.zcode/ledger/`（ZCode 平台）；平台配置目录若被项目 gitignore 忽略 → 账本随仓库可移植性受损，记项目 progress/notes 一行「账本未入库」提醒，不阻塞写入。

```
<project-root>/<平台配置目录>/ledger/
├── INDEX.md              # 所有主题的简要索引
├── site-maintenance/     # 主题目录，kebab-case 命名
│   └── site-maintenance.jsonl
├── feature-roadmap/
│   └── feature-roadmap.jsonl
└── content-batch/
    └── content-batch.jsonl
```

- 项目根目录 = 执行时 CWD，或 `git rev-parse --show-toplevel` 解析出的 git 根
- 无 git 仓库时 = 当前 CWD
- 账本随项目仓库提交（平台配置目录在仓库内时），团队/其他机器可复用；被 gitignore → 记「账本未入库」提醒
- 不存在时自动 `mkdir -p`

**用户级回退**（仅当无明确项目上下文且调用方显式传入 `LEDGER_DIR` 时；未传报 `LEDGER_DIR_NOT_SET`）：

数据写入 `$LEDGER_DIR`，目录结构与项目级相同；宿主目录由调用方按运行环境显式传入，skill 文本禁写死宿主前缀。

## 目录布局

- 主题名 = kebab-case，由任务性质决定（如 `site-maintenance`、`feature-roadmap`、`content-batch`）
- 每个主题一个 JSONL 文件，文件名 = 主题名

## 条目格式

每行一条 JSON 记录（完整字段说明与示例见 `references/ledger-format.md`；触发：需要查阅 ledger 条目字段定义/示例/查询场景时；关键词：ledger-format JSONL 条目格式）：

```json
{"ts":"2026-09-14T10:00:00Z","topic":"site-maintenance","target":"https://example.com","action":"更新首页文章链接","changed":["src/index.html"],"status":"done","effect":"链接 301 正常，首页访问数 +2"}
```

| 字段 | 必填 | 说明 |
|------|------|------|
| `ts` | 是 | ISO8601 时间戳（UTC） |
| `topic` | 是 | 主题名（kebab-case，= 目录名） |
| `target` | 是 | 操作对象（URL/文件路径/功能模块名等） |
| `action` | 是 | 做了什么（一句话，动词开头） |
| `changed` | 否 | 受影响的文件/资源列表（JSON 数组） |
| `status` | 是 | `done` / `in_progress` / `blocked` / `reverted` |
| `effect` | 否 | 预期效果或验证信号（供后续回查） |
| `note` | 否 | 补充说明 |

## 执行流程

### Step 0：解析项目根目录 + 平台配置目录 [M]

```bash
# 有 git 仓库时
PROJECT_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
# 平台配置目录选取（多平台通用）：已存在 .zcode/ 跟随 .zcode；否则已存在 .claude/ 跟随 .claude；皆无默认 .zcode/
if [ -d "$PROJECT_ROOT/.zcode" ]; then
  LEDGER_DIR="$PROJECT_ROOT/.zcode/ledger"
elif [ -d "$PROJECT_ROOT/.claude" ]; then
  LEDGER_DIR="$PROJECT_ROOT/.claude/ledger"
else
  LEDGER_DIR="$PROJECT_ROOT/.zcode/ledger"
fi
mkdir -p "$LEDGER_DIR/<topic>"
```

无项目上下文且用户显式要求用户级时：`LEDGER_DIR=/<ledger-root>/ledger`（由调用方经参数或 env 显式传入；无默认，缺失报 `LEDGER_DIR_NOT_SET`）。

### Step 1：识别或创建主题 [A]

根据任务性质选主题名（kebab-case）。不确定时问用户。
若 `$LEDGER_DIR/INDEX.md` 不存在，按 `references/ledger-format.md` §INDEX.md 格式创建（触发：初始化索引或确认 INDEX 格式时）。

### Step 2：先查后写 [M]

```bash
LEDGER_FILE="$LEDGER_DIR/<topic>/<topic>.jsonl"
# 查该 target 最近 5 条记录
grep -F "<target>" "$LEDGER_FILE" 2>/dev/null | tail -5
```

若已有相同 `target` + `action` 的 `done` 记录，提示用户"该进度已记录，是否仍要追加？"（防止重复）

### Step 3：追加条目 [M]

**唯一写入口 = `bash scripts/ledger-append.sh <topic> ...`**（脚本内统一做字段校验 + `jq --arg` 构造 + 锁内追加 + 落盘复核；禁手写 JSON/禁 `echo >>`）。

```bash
# 含 changed（受影响文件/资源，逗号分隔）
bash scripts/ledger-append.sh <topic> \
  --target "<target>" --action "<action>" --status done \
  --effect "<预期效果/验证信号>" --changed "src/a.html,src/b.html"

# 无 changed 的简单条目
bash scripts/ledger-append.sh <topic> --target "<target>" --action "<action>" --status done

# 预演（不写盘，先看将追加的行）
bash scripts/ledger-append.sh <topic> --target "<target>" --action "<action>" --dry-run
```

- 退出码：0=已追加 / 1=输入错误（topic 非 kebab-case、status 非法、缺 target/action）/ 2=环境错误（缺 jq）。非 0 即按报错修参重跑，禁改用手写 JSON 绕过。
- 脚本按项目根自动解析平台配置目录（既有 `.zcode/` → 既有 `.claude/` → 默认 `.zcode/`）；需覆盖时传 `--ledger-dir <dir>`（用户级回退，`LEDGER_DIR_NOT_SET` 语义由调用方保证）或 `--project-root <root>`。
- 并发安全：有 `flock` 时锁内追加，无 flock 环境退回单写。
- 写入后复核：脚本尾部 `jq -e` 校验末行并打印「共 N 行」；再 `tail -3 "$LEDGER_FILE"` 人工确认。

> 字段定义与查询场景见 `references/ledger-format.md`；其中 `jq -cn` 片段仅作脚本内部行为的实现参考，**不是执行路径**。

### Step 4：更新 INDEX.md [M]

若该主题在 INDEX.md 中无条目，追加一行（只写主题 + 一句话描述；**不维护记录数**——记录数由 `grep -c ''` 现算，禁把派生值落库）：

```
- **<topic>** — <一句话描述>
```

需要记录数时现算：`grep -c '' "$LEDGER_DIR/<topic>/<topic>.jsonl"`。

## 查询接口

用户问"上次更新到哪了" / "查看进度" / "之前改过哪些"时：

```bash
# 该主题全部记录
cat "$LEDGER_DIR/<topic>/<topic>.jsonl"

# 该 target 最近 3 条
grep -F "<target>" "$LEDGER_DIR/<topic>/<topic>.jsonl" | tail -3

# 某 action 是否已完成
grep -F "<action关键词>" "$LEDGER_DIR/<topic>/<topic>.jsonl" | grep -F '"status":"done"'
```

更多查询场景与示例见 `references/ledger-format.md`（触发：需要更多 ledger 查询示例或场景时；关键词：ledger-format 查询示例）。

## 闭环保障：自动创建 Todo 防止遗忘

**核心原则：追加 `in_progress` 条目 = 任务尚未完成，必须创建对应 Todo，完成后回来更新账本。**

### 何时触发

追加条目时 `status` 为 `in_progress` 或 `blocked` → 立即触发。

### 执行步骤

**Step A：追加账本条目**（`bash scripts/ledger-append.sh <topic> --target … --action … --status in_progress`，effect 字段写"完成后需更新为 done + 实际效果"） [M]

**Step B：创建 Todo**（同一轮内完成，不可跳过） [M]

```
TodoWrite 或 TaskCreate：
- subject: "[progress-tracker] 完成 <target> <action> 后更新 ledger 为 done"
- status: pending
- description: 完成后执行 progress-tracker 更新（Step 3，status=done + 实际 effect）
```

**Step C（任务完成后回来时）**： [M]

1. 按 SKILL.md Step 2-4 更新账本：追加新条目（status=`done`，effect=实际验证结果）
2. 完成 Todo

> 若任务已完成才追加（status 直接 = `done`），则无需创建 Todo，直接完成 Step 4 即可。

## 脚本

| 脚本 | 用途 |
|------|------|
| `scripts/ledger-append.sh <topic> --target … --action … [--status/--effect/--changed/--note/--dry-run]` | 账本 JSONL 唯一写入口：字段校验 + `jq --arg` 构造 + 锁内追加 + 落盘复核；rc 0/1/2 |

## 与其他 skill 的边界

| skill | 职责 | 与 progress-tracker 的区别 |
|-------|------|--------------------------|
| `session-kv` | 会话级临时 KV（/tmp，重启即焚） | progress-tracker 是项目级长期账本（`.zcode/ledger/` 或 `.claude/ledger/`，跨会话持久） |
| `task-planner` | 单次任务计划（plans/task-xxx/progress.md） | progress-tracker 跨任务累积，按主题归类 |
| ~~plan-bookkeeper~~（已移除，task-v116 v107 C-P5 清账：仓内无此技能）→ task-planner 主进程簿记职能（ledger-append.sh+plan-bookkeeper 职责并入三文件回填） | task-planner 三文件机械回填 | progress-tracker 独立于 task-planner，直接追加 JSONL |
| `todo-skill` | 单任务步骤拆解 + TaskCreate 推进 | progress-tracker 记录历史进度，不管当前任务拆解 |

## 卫星路由：progress-tracker — 域=共享内容认领（Rule 30）

规则全文见 `references/critical-rules-progress.md`（Rule 30）；触发：涉及共享内容认领/跨任务进度复用/认领防冲突/共享追踪账本登记时 Read 该文件；关键词：critical-rules-progress Rule30 共享认领 进度账本。

调用条件：涉及共享内容认领/跨任务进度复用/认领防冲突/共享追踪账本登记时 Read 该文件。

## 交付前必要步骤（P0，Rule 120）

产出交付前按 5 步执行，细则见 `../task-planner/references/skill-step-baseline.md`：
1. [M] 读输入实物：Read 目标文件/数据当前全文，禁凭记忆/旧副本作业。
2. [M] 产出回读：Read 本次产出实物，逐条比对预期结果。
3. [M] 一致性/对齐核查：关联面四族（字面/引用/部署镜像/断言面）+ 引用面 + 多副本 diff 零差异。
4. [M] 验证实跑：`bash scripts/ledger-append.sh <topic> --target <本次 target> --action <本次 action> --dry-run`（构造合法即 rc=0）→ 实跑追加后 `jq -e . "$LEDGER_DIR/<topic>/<topic>.jsonl"` rc=0 且 `grep -c ''` 行数 +1；贴命令与输出，非 0 即修禁 skip。
5. [M] 收口登记：证据行 + 遗留项 + 索引/登记同步落盘，禁只执行不记录。

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
