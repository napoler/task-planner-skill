---
name: authority-ledger
description: 用户一手指令权威账本维护。把用户明确指令/授权/禁令/裁决按逐字引文收录到仓库根 authority/，供计划启动、恢复、纠偏、收尾检索，防止定位漂移（判例：web3.0 分布式存储项目后期被问“是否将钱包上链”）。当用户说“记住这个决定/以后必须/禁止/项目定位/别再问”，或解决问题前需确认“用户是否已给出决策”时触发。
model: sonnet
user-invocable: true
---

# Authority Ledger — 用户一手权威账本

**定位**：跨会话、跨任务的「用户明确决策」权威库。只收用户一手原话；模型推断、agent 建议、网络结论一律不入库。

## P0 铁律（命中即 STOP）

1. **唯一写入口**：`python3 "<SKILL_DIR>/scripts/authorityctl.py" <subcommand>`（`SKILL_DIR`=本技能安装目录：本仓 `skills/authority-ledger`，宿主部署位 `~/.zcode/skills/authority-ledger`）。禁止直接 Write/Edit `authority/**`；MD/INDEX 是派生视图，手改会被 `check` 判 FAIL。
2. **只收 explicit**：每条必须有用户逐字引文 + provenance；无引文/引文不命中来源文件 → CLI 拒写（exit 3），不得绕过。
3. **采集主源 = user-session-log.md**（Rule 80 逐字原话专档）；`authority/inbox.md` 为用户手写入口；不另造可改写原话副本。
4. **写前授权**：`add/collect --apply/supersede/revoke` 必须带 `--confirm-user`；该 flag 只代表“用户当次明确授权”，不是 agent 自签。
5. **解决问题前先检索**：命中权威条目即遵循；与当前方案冲突 → 停止并引用条目 ID 请用户裁决，禁把已定决策重新包装成选项上抛。

## 目录契约

```
authority/
├── INDEX.md                 # 派生：主题/分片/条目数/字节数
├── inbox.md                 # 用户手写/粘贴入口（agent 禁写）
├── auth-<topic>.jsonl       # 权威源（append-only）
├── auth-<topic>.md          # 派生视图
├── auth-<topic>-partN.*     # 单文件超 64KB 自动滚动
├── archive/                 # 审计日志滚动
└── .render-manifest.json    # 派生视图哈希（防手改）
```

主题由 `config.json#topics` 数据驱动（默认 explicit/forbidden/scope/decision/positioning）；新增主题改配置，不改代码。

## 工作流

| 场景 | 命令 |
|---|---|
| 首次初始化 | `authorityctl.py init --apply` |
| 任务收尾采集 | `authorityctl.py collect --plan-dir plans/<task>` → 用户勾选 → `--apply --select 1,3 --topic <T> --confirm-user` |
| 历史回填 | `authorityctl.py collect --scan plans/`（只列候选） |
| 用户手写 | 编辑 `authority/inbox.md` 的 `>` 引用块 → `collect --from-inbox` |
| 检索 | `authorityctl.py search --query <kw>` / `authorityctl.py brief` |
| 删除/替换 | `supersede --old ID --new ID --confirm-user` / `revoke --id ID --quote "<用户原话>" --source-file <路径> --confirm-user` |
| 自检 | `authorityctl.py check --strict`（手改/悬空/超限/引文漂移） |

## 消费四时点（接入 task-planner）

1. **计划启动**：读 `authority/INDEX.md` + `authorityctl brief`，把相关 active 条目写入计划 R 锚。
2. **会话恢复**：先读 INDEX+brief，再读 user-session-log。
3. **纠偏/偏移检查**：drift-checker 判定前检索；与权威冲突 = BLOCKED + 条目 ID。
4. **任务收尾**：`collect` 列候选 → 用户确认 → 入库 → `check`。

## 判例（web3.0 定位）

用户已定义“数据是 web3.0分布式区块链存储”。后续任何“是否将钱包上链”式方案，必须先 `search --query 钱包`；命中 positioning 条目则直接按定位执行，不得再上抛。

## 交付前必要步骤（P0，Rule 120）

1. 读输入实物：Read `authority/INDEX.md` 与相关 MD，禁凭记忆。
2. 产出回读：Read 本次新增条目与 render 结果。
3. 一致性/对齐核查：JSONL↔MD↔INDEX 三面对齐；关联面（task-planner/drift-guard/文档）无漏改。
4. 验证实跑：`tests/smoke.sh` + `authorityctl check --strict`，失败即修禁 skip。
5. 收口登记：progress 证据行 + 索引/登记同步。

## 宿主机械面（迁移实现，核心转发壳消费）

本技能目录同时承载三条核心门控的实现（`skills/task-planner/scripts/` 保留同名转发壳）：

| 脚本 | 消费方 | 触发 |
|---|---|---|
| `scripts/check-authority-inversion.sh` | `skills/task-planner/scripts/lib/cc-main-gates.sh` 终验门 | 判「用户授权反演」类违规时 |
| `scripts/check-decision-evidence.sh` | `skills/task-planner/scripts/lib/cc-hook-gates.sh` | 判决策证据缺失时 |
| `scripts/check-locked-decisions.sh` | check-complete 同款终验（`references/plan-workflow-part04.md` 流程） | 判既定项被篡改时 |

以上均为只读检查器；写入仍只走 `authorityctl.py`（见 P0 第 1 条）。自测：`scripts/selftest-*.sh` + `tests/smoke.sh`。

## References

| 文档 | 触发 |
|---|---|
| `references/protocol.md`（条目 schema/授权语义/滚动/消费/故障处置） | 收录、纠偏、排障时 |
| `references/critical-rules-authority.md`（Rule 80 用户会话逐字记录/只写不改、Rule 122 用户权威母目录，原核心 critical-rules 按域迁入本卫星） | 触发：命中 Rule 80/122 时按需读取 |
| `examples/demo/`（可审查实物：INDEX/条目/CLI 回执） | 首次使用/评审时 |

## 执行完成总结（S58 强制）
交付前必须以中文输出四字段块：
- 已完成事项：≥3 条，每条附 file:line 或命令输出证据
- 产出文件清单：路径 + sha256 前 8 位
- 遗留问题：未覆盖/未验证项，无则写「无」
- 下一步建议：≥2 条可直接执行的命令
