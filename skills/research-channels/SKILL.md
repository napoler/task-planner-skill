---
name: research-channels
description: 本地调研方法论与防遗漏索引。计划期调研阶段强制调用；用户直呼「调研」「先查什么」「查资料」「本地调研」时触发。承载五层方法（枚举→索引→检索→阅读锚定→外部），研究第 0 步=取项目索引，通道失败必须当轮换下一层并留证据。
user-invocable: true
---

# Research Channels

本地调研方法论与防遗漏索引。机制通用、零写死目录——目录数据归项目自己的索引与注册表。

## §定位

- **本技能**：本地证据通道方法论（L1-L4）+ 外部层转交指针（L5）。
- **plan-research-router**：网络/github 路由 SOP。两者互补不重叠；L5 外部调研转 `Skill(skill="plan-research-router")`。
- **research-assistant**：外部多源检索执行链，由 L5/路由侧调用。

## §五层方法速查

| 层 | 名称 | 何时用 | 速查 | 详情 |
|---|------|--------|------|------|
| L1 | 枚举 | 结构未知/先摸骨架 | `ls -la <root>` / `find <root> -maxdepth 2 -type d` / 全量清单 | [§1](references/research-channels.md#1-l1-枚举层) |
| L2 | 索引 | 研究第 0 步/全局清单 | `bash <skill>/scripts/project-inventory.sh --root <root>` | [§2](references/research-channels.md#2-l2-索引层) |
| L3 | 检索 | 知道关键词/文件名 | `find <root> -iname '*kw*'` / `grep -rnE 'a\|b' <root>` | [§3](references/research-channels.md#3-l3-检索层) |
| L4 | 阅读锚定 | 结论落盘/回执 | 逐字摘录 + `file:line` 锚，禁转译改写 | [§4](references/research-channels.md#4-l4-阅读锚定层) |
| **L4.5** | **历史** | **路径当前缺失 / 查变更史 / 查为何产出垃圾内容** | `git log --all --full-history -- <p>` / `git log --all --diff-filter=D --name-status -- <p>` / `git show <sha>:<path>` / `git log -p --follow -- <p>` | [§4.5](references/research-channels.md#45-l45-历史层vcs-取证) |
| L5 | 外部 | 本地证据不足 | 转 `plan-research-router` / `research-assistant` | [§5](references/research-channels.md#5-l5-外部层) |

- 详见 `references/research-channels.md`（本地调研五层方法论与通道细节速查与判定口径）；触发：需要查阅 L1-L5 各层的详细步骤、失败纪律或回执格式细则时；关键词：research-channels 五层方法 枚举 索引 检索 阅锚 外层。

## §研究第 0 步

`<skill>` = 本技能目录（仓库 `skills/research-channels/`；部署位 `~/.zcode/skills/research-channels/`），`<task-planner>` = task-planner 技能目录；下文命令一律按此基准拼绝对路径，禁按 cwd 相对调用。

任何调研动作前先取项目索引（防遗漏清单完整性保证）：

```bash
# 生成或复用未陈旧索引（exit 0=fresh, 1=stale, 2=missing）
bash <skill>/scripts/project-inventory.sh --root <root> --check || \
  bash <skill>/scripts/project-inventory.sh --root <root>
```

索引 = "全局有什么"的确定性基线；**没进索引 = 没被发现**，索引外区域必须显形处理（补扫或显式排除）。

## §通道失败纪律（P0）

- **任一层命令失败/无结果 → 当轮换下一层并留证据**（失败命令 + 原因一行），禁止停留在单层宣布受限。
- **「路径当前缺失」不是调研终点（L4.5 / Rule 97.8.8 的 A9）**：目标文件/产出物当前不存在时，**必须先跑 L4.5 Git 历史取证**再下结论；裸写「文件不存在 → 无法调研/任务不可达」会被 A9 判 FAIL。取证：`bash <task-planner>/scripts/git-history-probe.sh --path <p> --plan-dir <dir>`（产 `class=history;verified=1` 记录），正文挂 `[hist:<id>]` 锚。
- **一键兜底（首选）**：`bash <skill>/scripts/research-sweep.sh --keywords "a,b" --root <root> --plan-dir <dir> --emit-planctl` 一次跑本地/历史/网络/语料四层，逐层留「命令+rc+耗时+命中数」，空结果也留证；产物按 `local:`/`history:`/`net:`/`corpus:` 前缀写入 `research[]`。
- **网络配额（Rule 97.9.4 的 F4，数据量硬门）**：网络可达时**网络数据量（字节）须 ≥50%**——由 `research-sweep.sh` 写 `research-volume.json` 实测（`META` 第 7 列=bytes）；时间占比仅作一致性校验（偏差 >20pp 告警）。确属离线须先跑 `probe-channel.sh --channel network` 留 `UNREACHABLE` 证据，禁假称没网。
- **语料消费（Rule 97.9.5 的 F5，去重覆盖）**：项目声明了参考语料（`.source-registry.tsv`）就必须实际覆盖——`corpus:` 引用**按文件去重后种类数** ≥ `max(10, 5%)`（同一本重复引用不算），并在 progress/findings 记「语料消费台账」（引用清单 + 未用理由）；只声明不消费或反复引一本=FAIL。
- **宣布"通道不可用"前必须先跑探针**（Rule 97.8）：`bash <task-planner>/scripts/probe-channel.sh --channel <id> --plan-dir <dir>`（配方用 `--registry` 或 `TASK_PROBE_REGISTRY` 显式指定；自动发现需 `TASK_PROBE_AUTO_REGISTRY=1`，缺配方用 `--cmd` 自建）。探针把结果写成 `evidence_faces(face=availability)` 记录，交付断言持 `[avail:<id>]` 锚引用；没有探测记录就不许写「不可用」——sess_9a35ee07 判例（本会话 IAB attach 失败被写成"浏览器不可用"）的直接防线。
- **区分 session 与 global（结构化，不靠措辞）**：探针记录带 `scope=session|global`；交付面断言用锚声明作用域——`[avail:<id>]`=全局断言（必须持 global 记录，否则 A5）、`[avail:<id>|session]`=会话级。注册表 `scope` 是上限，CLI `--scope` 只能收窄。凭证缺失判 `NO_CREDENTIAL`（通道在、凭证不对），不等于不可用；限流（429）与超时判 `UNVERIFIED`（anchor 带 `reason`），也不是不可用。
- **替代手段必须标注**：用别的通道顶替（WebFetch/curl 等）须写明"替代/降级"及顶替者；禁顶替却按原口径声称（事故 G3 原话）。
- 五层穷尽后才可声明"受限"；声明必须附：已尝试层、各层证据、剩余盲区。
- 禁止跳层/乱序/同一方法死磕 ≥2 次；大输出不硬塞主上下文，委派子代理提炼后带锚回收。
- **机器消费面**：计划期权威来源清单与重复失败调研记录由 `../task-planner/scripts/check-research-footing.sh` 在终验 fail-closed 判定（Rule 97.9 F1/F2；F4 网络配比 / F5 语料消费 / F6 通道多样性=WARN）；「路径当前缺失+中止判词」由 `check-availability-claims.sh` 的 A9 判定（Rule 97.8.8）；能力否定类结论须由 `cite-source.sh --class doc|spec` 落 `verified=1` 证据（Rule 97.8.7 A8），运行时探针不足以断言「接口不存在」。

## §执行形态：默认子代理（省主上下文，P0）

> 目的：调研产生的检索/日志/大输出不进入核心任务主上下文；主进程只收「结论 + 锚」。

- **默认派发**：跑 `research-sweep.sh`、多文件检索、Git 历史取证等调研执行动作，默认交给子代理（只读检索用 `Explore`；需多步/跨源用 `general-researcher`；批量提炼用 `general-content-editor` 不适用，改用 `general-summarizer` 仅对已落盘材料）。
- **主进程只做三件事**：① 写派发 prompt ② 回收 ≤15 行简报 ③ 把结论+锚写入 plan/research。
- **大输出不回流**：子代理必须用 `--brief --out <file>`，全量落文件；主进程看到的 stdout 上限 10 行，需要细节时按锚定点 Read，禁止整文件回灌。

可直接粘贴的派发 prompt 模板（子代理用）：

```
你是调研执行体（只读）。工作区=<root>；上下文=本任务只做检索取证，禁改任何文件。
关键词=<kw1,kw2>；缺失路径=<path 或 none>；计划目录=<plan-dir>。
执行：bash <skill>/scripts/research-sweep.sh --keywords "<kw1,kw2>" --root <root> \
  --path "<path>" --plan-dir <plan-dir> --out <root>/tmp/sweep-<id>.tsv --brief
回报格式（≤15 行）：① 四层 hits/bytes 摘要 ② top3 锚（layer:locator） ③ 历史结论（REACHABLE/UNREACHABLE + sha）
 ④ 若涉及“路径当前缺失”结论：附 [hist:<record-id>] 锚（由 git-history-probe.sh 产生） ⑤ 剩余盲区。
禁止：编造相关性；禁称“已查网络”而网络层为 unconfigured；禁把全量 TSV 贴回主进程。
```

## §执行期强化清单（MUST — 执行调研时逐条过，勿依赖主技能上下文）

> 权威条文：Rule 97.8.8（A9）、97.9.4-97.9.6（F4/F5/F6）；本段为执行期自包含强化，语义冲突以权威条文为准。
> Why 重复一份：执行调研时被加载的是本技能，主技能的方法论可能已被上下文冲散。

1. **先索引**：任何调研前跑 `project-inventory.sh`（L2），索引外区域显形处理。
2. **路径缺失→先查历史**：目标文件当前不存在时，禁止直接判「不可调研」；先 L4.5（git log/show）或 `research-sweep.sh`，留 `[hist:<id>]` 锚。
3. **网络≥半**：网络可达时至少一半调研走网络（`net:`/http 条目≥50%）；离线须有 `UNREACHABLE` 探针证据。
4. **语料要消费**：声明了参考语料就实际引用（≥max(10,5%)）并记消费台账，禁只声明不用。
5. **四类工具逐一评估**：本地检索（rg/find）、Git 历史、外部网络、项目语料——每类都要显式判断「用不用/为何不用」。
6. **单层无果即换层**：同层同法最多重试 1 次；禁停留单层宣布受限。
7. **空结果也留证**：记录「命令 + rc + 命中数」，证明跑过且为空。
8. **结论必带锚**：`file:line` / `sha:path` / URL，无锚=未验证。

## §结论锚定

- 每条调研结论必须附源锚：`file:line` 或 `命令 + 输出摘要行`。
- 无锚结论 = 未验证，不得作为决策依据写入 plan/findings。

## §消费回执接线

- L4 阅读层产出 =「声明源扫描回执」，落 plan-state `spec_baseline`（`dimension` 为开放标签，机制不枚举）。
- 回执格式与字段见 [§4](references/research-channels.md#4-l4-阅读锚定层)；与 task-planner 的 `spec-scan` / `spec-brief` / `check-spec-baseline` 消费门衔接由 task-planner 侧完成，本技能只声明分工与产出格式。触发：需要查阅 L4 阅读锚定层回执格式、字段定义或消费门衔接说明时；关键词：research-channels L4 阅读锚定 回执 字段。

## 交付前必要步骤（P0，Rule 120）

产出交付前按 5 步执行，细则见 `../task-planner/references/skill-step-baseline.md`：
1. [M] 读输入实物：Read 目标文件/数据当前全文，禁凭记忆/旧副本作业。
2. [M] 产出回读：Read 本次产出实物，逐条比对预期结果。
3. [M] 一致性/对齐核查：关联面四族（字面/引用/部署镜像/断言面）+ 引用面 + 多副本 diff 零差异。
4. [M] 验证实跑：`bash <skill>/scripts/project-inventory.sh`，贴关键输出；失败即修禁 skip。
5. [M] 收口登记：证据行 + 遗留项 + 索引/登记同步落盘，禁只执行不记录。

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
