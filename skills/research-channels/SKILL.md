---
name: research-channels
description: 本地调研方法论与防遗漏索引。计划期调研阶段强制调用；用户直呼「调研」「先查什么」「查资料」「本地调研」时触发。承载五层方法（枚举→索引→检索→阅读锚定→外部），研究第 0 步=取项目索引，通道失败必须当轮换下一层并留证据。
allowed-tools: "Read, Bash, Grep, Glob, Write, Edit, Agent, Skill"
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
| L5 | 外部 | 本地证据不足 | 转 `plan-research-router` / `research-assistant` | [§5](references/research-channels.md#5-l5-外部层) |

- 详见 `references/research-channels.md`（本地调研五层方法论与通道细节速查与判定口径）；触发：需要查阅 L1-L5 各层的详细步骤、失败纪律或回执格式细则时；关键词：research-channels 五层方法 枚举 索引 检索 阅锚 外层。

## §研究第 0 步

任何调研动作前先取项目索引（防遗漏清单完整性保证）：

```bash
# 生成或复用未陈旧索引（exit 0=fresh, 1=stale, 2=missing）
bash <skill>/scripts/project-inventory.sh --root <root> --check || \
  bash <skill>/scripts/project-inventory.sh --root <root>
```

索引 = "全局有什么"的确定性基线；**没进索引 = 没被发现**，索引外区域必须显形处理（补扫或显式排除）。

## §通道失败纪律（P0）

- **任一层命令失败/无结果 → 当轮换下一层并留证据**（失败命令 + 原因一行），禁止停留在单层宣布受限。
- **宣布"通道不可用"前必须先跑探针**（Rule 97.8）：`bash <task-planner>/scripts/probe-channel.sh --channel <id> --plan-dir <dir>`（配方用 `--registry` 或 `TASK_PROBE_REGISTRY` 显式指定；自动发现需 `TASK_PROBE_AUTO_REGISTRY=1`，缺配方用 `--cmd` 自建）。探针把结果写成 `evidence_faces(face=availability)` 记录，交付断言持 `[avail:<id>]` 锚引用；没有探测记录就不许写「不可用」——sess_9a35ee07 判例（本会话 IAB attach 失败被写成"浏览器不可用"）的直接防线。
- **区分 session 与 global（结构化，不靠措辞）**：探针记录带 `scope=session|global`；交付面断言用锚声明作用域——`[avail:<id>]`=全局断言（必须持 global 记录，否则 A5）、`[avail:<id>|session]`=会话级。注册表 `scope` 是上限，CLI `--scope` 只能收窄。凭证缺失判 `NO_CREDENTIAL`（通道在、凭证不对），不等于不可用；限流（429）与超时判 `UNVERIFIED`（anchor 带 `reason`），也不是不可用。
- **替代手段必须标注**：用别的通道顶替（WebFetch/curl 等）须写明"替代/降级"及顶替者；禁顶替却按原口径声称（事故 G3 原话）。
- 五层穷尽后才可声明"受限"；声明必须附：已尝试层、各层证据、剩余盲区。
- 禁止跳层/乱序/同一方法死磕 ≥2 次；大输出不硬塞主上下文，委派子代理提炼后带锚回收。
- **机器消费面（2026-11-30）**：计划期权威来源清单与重复失败调研记录由 `../task-planner/scripts/check-research-footing.sh` 在终验 fail-closed 判定（Rule 97.9 F1/F2）；能力否定类结论须由 `cite-source.sh --class doc|spec` 落 `verified=1` 证据（Rule 97.8.7 A8），运行时探针不足以断言「接口不存在」。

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
4. [M] 验证实跑：`bash scripts/project-inventory.sh`，贴关键输出；失败即修禁 skip。
5. [M] 收口登记：证据行 + 遗留项 + 索引/登记同步落盘，禁只执行不记录。
