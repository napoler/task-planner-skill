# Ledger 条目格式与查询参考

## 路径解析（项目级优先）

```bash
# 项目级：git 仓库根目录下的平台配置目录（跟随既有 .zcode/ 或 .claude/；皆无默认 .zcode/）
PROJECT_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
if [ -d "$PROJECT_ROOT/.zcode" ]; then
  LEDGER="$PROJECT_ROOT/.zcode/ledger"
elif [ -d "$PROJECT_ROOT/.claude" ]; then
  LEDGER="$PROJECT_ROOT/.claude/ledger"
else
  LEDGER="$PROJECT_ROOT/.zcode/ledger"
fi

# 用户级回退（仅当无项目上下文且用户显式指定）
# LEDGER="${LEDGER_DIR:?LEDGER_DIR_NOT_SET}"  # 调用方显式传入，无宿主默认
```

下文所有查询命令中的 `$LEDGER` 均指向上述解析结果。

## 完整条目字段说明

每行一条 JSON。写入唯一入口 = `bash ../scripts/ledger-append.sh <topic> --target … --action …`（内部用 `jq --arg` 构造，禁字符串拼接）；本节字段表用于核对脚本产出。

| 字段 | 类型 | 必填 | 说明 | 示例 |
|------|------|------|------|------|
| `ts` | string | 是 | ISO8601 UTC 时间戳 | `"2026-09-14T10:00:00Z"` |
| `topic` | string | 是 | 主题名（kebab-case，= 目录名） | `"site-maintenance"` |
| `target` | string | 是 | 操作对象（URL / 文件路径 / 模块名） | `"https://example.com"` |
| `action` | string | 是 | 做了什么（动词开头，一句话） | `"更新首页文章链接"` |
| `changed` | array | 否 | 受影响文件/资源列表 | `["src/index.html"]` |
| `status` | string | 是 | 枚举：`done` / `in_progress` / `blocked` / `reverted` | `"done"` |
| `effect` | string | 否 | 预期效果或验证信号（供后续回查） | `"访问数 +2，链接 301 正常"` |
| `note` | string | 否 | 补充说明（可选） | `"等待下周数据确认"` |

## 完整示例

### 网站维护场景

```json
{"ts":"2026-09-14T09:00:00Z","topic":"site-maintenance","target":"https://mysite.com/about","action":"更新关于页面联系方式","changed":["pages/about.html"],"status":"done","effect":"新邮箱已上线，旧链接 301 跳转正常"}
{"ts":"2026-09-14T14:30:00Z","topic":"site-maintenance","target":"https://mysite.com/pricing","action":"调整定价表第三档价格","changed":["templates/pricing.jinja"],"status":"done","effect":"价格从 $49 改为 $39，已同步 Stripe 定价"}
{"ts":"2026-09-14T16:00:00Z","topic":"site-maintenance","target":"https://mysite.com/blog","action":"批量发布 3 篇新文章","changed":["blog/post-1.html","blog/post-2.html","blog/post-3.html"],"status":"done","effect":"3 篇全部上线，Sitemap 已更新"}
```

### 开发功能路线图场景

```json
{"ts":"2026-09-10T10:00:00Z","topic":"feature-roadmap","target":"auth-module","action":"实现 JWT 登录流程","changed":["src/auth/login.ts","src/auth/token.ts"],"status":"done","effect":"单元测试 12/12 通过，登录耗时 <200ms"}
{"ts":"2026-09-12T09:00:00Z","topic":"feature-roadmap","target":"auth-module","action":"实现 refreshToken 自动续期","changed":["src/auth/refresh.ts","src/auth/middleware.ts"],"status":"in_progress","effect":"续期逻辑完成，待 E2E 测试验证"}
{"ts":"2026-09-13T11:00:00Z","topic":"feature-roadmap","target":"user-profile","action":"设计用户资料表 schema","changed":["migrations/002_user_profile.sql"],"status":"done","effect":"schema 已 review，含 8 个字段，索引 2 个"}
```

> 注意：`changed` 中的文件路径用**项目内相对路径**，便于仓库可移植。

## INDEX.md 格式

`$LEDGER/INDEX.md` 结构（**只登记主题与描述，不落记录数/最近更新等派生值**——现算即可，避免手工维护漂移）：

```markdown
# Ledger 索引

- **site-maintenance** — 网站长期内容维护（文章/链接/定价）
- **feature-roadmap** — 开发功能实现追踪（auth/profile）
- **content-batch** — 批量内容创作进度
```

需要记录数时现算：`grep -c '' "$LEDGER/<topic>/<topic>.jsonl"`（行数）；需要最近更新时间时取末行 `ts`：`tail -1 <file> | jq -r .ts`。

## 常用查询命令

```bash
# 解析路径（同 §路径解析：跟随既有 .zcode/ 或 .claude/，皆无默认 .zcode/）
PROJECT_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
if [ -d "$PROJECT_ROOT/.zcode" ]; then LEDGER="$PROJECT_ROOT/.zcode/ledger"
elif [ -d "$PROJECT_ROOT/.claude" ]; then LEDGER="$PROJECT_ROOT/.claude/ledger"
else LEDGER="$PROJECT_ROOT/.zcode/ledger"; fi

# 1. 列出所有主题及记录数
for f in "$LEDGER"/*/*.jsonl; do echo "$(dirname "$f" | xargs basename): $(grep -c '' "$f") 条"; done

# 2. 某主题全部记录（按时间正序）
cat "$LEDGER/site-maintenance/site-maintenance.jsonl" | jq -r '[.ts,.target,.action,.status] | @tsv' | column -t -s $'\t'

# 3. 某 target 的最近 5 条
grep -F "https://mysite.com/pricing" "$LEDGER/site-maintenance/site-maintenance.jsonl" | tail -5

# 4. 某 action 关键词是否有 done 记录（先查后写用）
grep -F "更新首页" "$LEDGER/site-maintenance/site-maintenance.jsonl" | grep -F '"status":"done"' && echo "已记录" || echo "未记录"

# 5. 查找所有 in_progress 条目（待办）
grep '"status":"in_progress"' "$LEDGER"/*/*.jsonl

# 6. 查找所有 blocked 条目（需跟进）
grep '"status":"blocked"' "$LEDGER"/*/*.jsonl

# 7. 某主题按 target 分组统计
cat "$LEDGER/site-maintenance/site-maintenance.jsonl" | jq -r '.target' | sort | uniq -c | sort -rn

# 8. 最近 7 天所有更新
find "$LEDGER" -name "*.jsonl" -mtime -7 | xargs grep -l . 2>/dev/null
```

## 追加条目（唯一入口：ledger-append.sh）

```bash
# 用法（从技能目录或任意 cwd，用技能内绝对/相对路径调用）
bash <skills-root>/progress-tracker/scripts/ledger-append.sh <topic> \
  --target "<操作对象>" --action "<做了什么>" \
  [--status done|in_progress|blocked|reverted] [--effect "<预期效果>"] \
  [--changed "a.html,b.html"] [--note "<补充>"] \
  [--ledger-dir <账本根>] [--project-root <项目根>] [--dry-run]

# 示例
bash <skills-root>/progress-tracker/scripts/ledger-append.sh site-maintenance \
  --target "https://mysite.com" --action "更新首页链接" --status done \
  --effect "访问数 +5" --changed "src/index.html,src/about.html"
```

脚本行为：topic 仅允许 kebab-case；status 枚举校验；`--changed` 逗号分隔后在脚本内转 JSON 数组；全部字段走 `jq --arg`（含双引号也安全）；有 `flock` 时锁内追加；写后 `jq -e` 校验末行并打印总行数。退出码 0/1/2 = 成功/输入错误/环境错误。

> 下列 `jq -cn` 片段仅为**脚本内部实现参考**（教学用），执行时一律走脚本，禁复制到 SOP 当写路径。

```bash
# 实现参考（等价于脚本内部构造，勿作为执行路径）
jq -cn \
  --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  --arg topic "site-maintenance" \
  --arg target "https://mysite.com/pricing" \
  --arg action "调整第三档价格" \
  --arg status "done" \
  --arg effect "已同步 Stripe 定价" \
  --argjson changed '["templates/pricing.jinja"]' \
  '{ts:$ts, topic:$topic, target:$target, action:$action, status:$status, effect:$effect, changed:$changed}'
```

## 注意事项

- **项目级优先**：默认写入 `<project-root>/<平台配置目录>/ledger/`（`.zcode/` 或 `.claude/`，跟随既有）；仅当无项目上下文且调用方显式传 `LEDGER_DIR` 时回退（缺失报 `LEDGER_DIR_NOT_SET`），skill 文本禁写死宿主用户目录
- **`changed` 路径用项目内相对路径**：便于仓库可移植，团队其他成员 clone 后仍有效
- **不存在手写 JSON 路径**：所有写入走 `scripts/ledger-append.sh`（内部 `jq --arg`，双引号安全）；禁 `echo '{"…"}' >>` 拼接
- 主题名变化（如重命名）时，旧文件保留，新建新主题文件，不合并历史
- `reverted` 状态用于记录"某操作被回滚"，保留历史条目不删除
- 平台配置目录在仓库内且未被 gitignore 时，账本随仓库提交，团队共享进度；被 gitignore 忽略 → 记「账本未入库」提醒一行，不阻塞写入
