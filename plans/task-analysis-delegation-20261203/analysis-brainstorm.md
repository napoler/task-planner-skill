# 分析提案：将分析调研拆入子代理，brainstorming 子代理化

## ① 首动作证据（Read-escort）
- 路径：`/home/terry/.zcode/skills/brainstorming/SKILL.md`
- 行号：L1-L40（已读）
- 原文锚：L13-15 `<HARD-GATE>Do NOT invoke any implementation skill...until you have presented a design and the user has approved it.`；L28 `4. **Propose 2-3 approaches** — with trade-offs and your recommendation`

## ② 方案与权衡（2 个）
| 方案 | 做法 | 优点 | 代价/风险 |
|---|---|---|---|
| A. 主进程编排 + 分析子代理 | 主进程只做目标卡与审批；子代理执行上下文探索、方案比较、反例与验证命令产出，回传结构化分析包 | 主上下文干净；分析可复核；失败可隔离重试 | 委派开销；子代理 prompt 质量决定产出 |
| B. brainstorming 全量子代理化 | 将 brainstorming 全流程（含提问、设计呈现、审批交互）整体放入子代理 | 主进程最轻 | 子代理无法可靠承载与用户的多轮澄清/审批；易违背 L13-15 审批门语义 |

## ③ 推荐 + 反例
- **推荐：方案 A**。理由：符合 §一“读得多、要得少”委派边界，保留 brainstorming 的 HARD-GATE 审批在父进程可见面。
- **反例**：任务仅涉及单文件≤3行且路径已知的小修（§一 主进程直做边界），强行委派反增延迟与上下文损耗，应主进程直做。

## ④ 可证伪验证命令
```bash
# V1: 产物存在且含关键字段
test -f /mnt/data/dev/task-planner-skill/plans/task-analysis-delegation-20261203/analysis-brainstorm.md \
  && rg -n "首动作证据|方案 A|方案 B|推荐|反例|审批上移父进程|可证伪验证命令" \
  /mnt/data/dev/task-planner-skill/plans/task-analysis-delegation-20261203/analysis-brainstorm.md
# V2: 首动作证据可复现
sed -n '13,15p;28p' /home/terry/.zcode/skills/brainstorming/SKILL.md
```

## ⑤ 审批上移父进程声明
- 本子代理产出仅为分析提案，**不构成设计批准**；任何设计审批、范围变更确认、实现放行必须由**父进程向用户呈报并获得明确批准**后生效。