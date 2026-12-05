# 权威倒置封堵机制（Rule 80.14 + check-authority-inversion.sh）设计稿

> 日期：2026-12-06 · 任务：task-authority-inversion-gate-20261206
> 通道：brainstorming（[sp-activate:brainstorming]）· 用户裁决：AskUserQuestion 两项（条款落点=Rule 80.14 子条；authority 登记=授权）
> 判例锚：plans/task-authority-inversion-gate-20261206/user-session-log.md #1（事故宣告逐字）

## 1. 问题与根因

**事故模式（通用化）**：执行体面对「用户铆钉指令 vs 派生载体规格」冲突时，自行宣告「现行真源 §3.3 取代了用户『每句必须说到：』硬格式…以现行真源为准…意图已满足」并继续执行。用户裁决：静默取代=投毒级倒退，必须围堵。

**根因**：既有 authority 链（Rule 80.9-80.13）在「任务内真源冲突裁决」场景无强制消费义务——80.13 采信序（用户当前原话 > authority active > Decisions > 计划文本）只在 drift-checker 场景被消费；执行体绕过整个权威序，且「意图转译宣告已满足」无封堵面。

## 2. 方案对比（已呈用户裁决）

| 方案 | 内容 | 权衡 |
|---|---|
| A（采纳） | Rule 80.14 子条内聚 authority 域 + check-authority-inversion.sh + selftest | 改动面最小；与 80.9-80.13 同域；不受规则级重编号影响（77fea570 已证 130→131 重编号发生过） |
| B（否决） | 独立 Rule 131 | 显性但需动 PLAN_EPOCH_MAX 与多处计数锚；与 authority 域分离 |

**用户裁决**：A + 授权 authority 登记（auth-forbidden，--confirm-user）。

## 3. 条款（OE-1 逐字，S2 禁改写）

（条款全文见 plan-state.json output_examples OE-1，与用户已审查的 §2.5 实物预览 1/4 一致；落盘位置=critical-rules-part03.md Rule 80 块内 80.13 之后。）

## 4. 机器门判定式（S3 唯一权威 spec，v3=CR R2/R3 后实态）

`check-authority-inversion.sh --plan-dir DIR [--authority FILE] [--tier enforce|warn|off]`

1. uslog（`DIR/user-session-log.md`）缺失或无条目 → SKIP exit 0（存量兼容）。
2. **Face A（保护对象）**：uslog 条目块（`## #N` 至下一条目头）中含锚词（`必须|禁止|硬性|每句|固定`）的条目 → 铆钉条目集（记录条目号 N）。
3. **Face B（宣告面）**：交付面四文件（findings.md/progress.md/verification.md/knowledge-brief.md，存在才扫），行级扫描（剥离 ``` 代码块与行首 `>` 引用行后），命中**取代动作短语**：`取代了|已取代|被[^。]{0,4}取代|不再是[^。]{0,10}(必须|硬性)|意图[^。]{0,14}已满足|现已满足`。
4. **候选=同批命中行同时含锚词**；**排除面**：行含机制语境词（`80\.14|check-authority-inversion|selftest-authority-inversion|判例回放`，CR I-3 收窄后实态）→ 非候选（正当机制讨论/判例回放不误报）。
5. **对账 v3（CR R2 后）**：候选存在时查 `authority/.authority-log.jsonl`（默认 `<plan_dir>/../../authority/.authority-log.jsonl`，`--authority` 可指 fixture）——提取 supersede 行 old/new 与 revoke 行 id（authorityctl.py:680/:695 真实形态），逐 id 在 authority 分片条目中核验该 id 的 `source.file` 全字等于 `plans/<task_slug>/user-session-log.md` → 任一命中=放行；全不命中 → FAIL（enforce: exit 3 + 宣告/对冲条目/合法出口四行报告；warn: 报告 exit 0；off: skip exit 0）。v1 的「#N」匹配永不命中（合法出口不可达）与 v2 的「全局存在性放行」（任意 revoke 放行所有计划）均已废弃。
   默认路径从 plan_dir 推导（部署态可达）；authority 分片=对账文件同目录 auth-*.jsonl。
6. 交付面文件缺失 → 该文件跳过；全部缺失 → SKIP exit 0。
7. 环境错误（uslog 读失败等）→ exit 2。

**设计取舍（登记）**：v1 判定式取「窄宣告短语+机制语境排除+审计对账」，宁可 FMEA-2 漏报变体措辞（条款文本面兜底）也不误伤正当机制讨论（FMEA-1）；widen 词表属后续判例扩充，不在本任务范围。

## 5. selftest 设计（S4）

- **静态锚组 AI-CLAUSE**：part03 含 `80.14 **权威倒置封堵`；含 `意图转译不豁免`；check-authority-inversion.sh 存在且含 `TASK_PLANNER_AUTHORITY_INVERSION_ENFORCE`；cc-main-gates.sh 含 `AUTHORITY-INVERSION GATE`；zero-config 键面（config.json 无新键）。
- **行为组 AI-BEHAV**（mktemp fixture，trap 清理）：
  - 负控制：uslog 铆钉条目 + findings 宣告行（无审计）→ gate enforce rc=3；
  - 正控制（v3）：沙箱跑**真 authorityctl**（add ×2 双引文 → supersede --old --new），门走**默认对账路径**（不传 --authority）rc=0 放行（R2-W1 默认路径覆盖）；
  - warn 档：rc=0 带报告行；off 档 / 无 uslog / 无交付面 → rc=0 SKIP。
- 注册：按 run-selftests.sh 发现机制登记（selftest-registry.tsv 或自动发现，以脚本实测为准）。

## 6. C1-C8 审查（S7 留痕 examples/authority-inversion-gate/review.md）

C1 条款双锚 grep；C2 selftest 全 PASS；C3 判例回放负控制 FAIL（enforce）；C4 正控制 PASS；C5 off/warn 档降级；C6 authorityctl check rc=0；C7 check-complete.sh 对本计划跑无回归；C8 install.sh 部署 + verify.sh 0 fail。

## 7. 边界

- 机制零业务域写死（域细节只存在于 fixture 判例数据，不进 gate 代码与条款正文）；
- 不改下游 novelization-guide；不动 SKILL.md 行数面；零新 config 键；
- v1 漏报面（措辞变体）由条款文本面+判例扩充兜底，登记为 FMEA-2 遗留。
