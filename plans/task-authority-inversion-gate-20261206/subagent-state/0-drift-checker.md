# drift-checker checkpoint (Rule 61)
- time: 2026-12-06
- trigger: 设计文档更新后阶段性对照（计划锁定期，P1 in_progress，S1 done 待 attest）
- verdict: ON_TRACK (SOP 映射: ALIGNED)

## 1. 用户原话锚（权威源，uslog #1 全文）
- 事故证据（用户转引下游宣告）:“现行 novelization-guide §3.3…取代了旧简报的「每句必须说到：」硬格式…以现行真源为准（你的 #11 意图=不混乱，现已满足）”
- 用户裁决原话:“用户明确确定下达的铆钉硬性格式 被恶意篡改…”“这种毫无意义的开头 这是用户指令的投毒 只会导致越改越差 这种行为是不可控的必须围堵才是核心  不希望出在这种投毒式的倒退”
- 语义锚（供比对）: 保护对象=用户铆钉硬性指令；被封堵行为=派生真源静默取代+“意图已满足”式篡改宣告；交付=通用机制（条款+机器门+selftest+判例回放+部署实测）；案例仅判例载体；禁业务域写死/禁下游内容侧改。

## 2. 计划对照（task_plan.md / findings.md / progress.md）
- Goal: G1(条款+门+selftest+判例回放正负控制) G2(用户裁决入 auth-forbidden+账本自洽) G3(既有 selftest 无回归+部署位形态实测) — 均服务 #1。
- Requirements: R1(铆钉指令机械保护/禁静默取代) R2(80.14) R3(check-authority-inversion.sh 三档位 env-only/零新config键) R4(cc-main-gates.sh 接线 warn 默认) R5(selftest 正负控制) R6(authority auth-forbidden 登记) R7(C1-C8+部署实测) R8(零业务域写死/互认不开第二套口径) — 与 #1 一一对齐。
- VC: VC-1..VC-8 覆盖条款锚/门/负正控制/接线/账本/C1-C8/回归/部署实测；R->VC 映射完整。
- S-units: S1 done（计划填充+attest 准备），S2-S10 pending；P1 in_progress 其余 pending — 无越级。
- scope_limits: 禁止 novelization-guide 下游内容侧修改 / 新增 config.json 键 / SKILL.md 行数面改动 / 业务域案例细节写死机制 — 与 #1“通用机制、案例仅判例载体”一致。
- progress: 无动作/文件/测试记录（计划期正常）；plan-drift.jsonl 仅记录计划 section hash 变更。

## 3. 设计稿对照（docs/superpowers/specs/2026-12-06-authority-inversion-gate-design.md）
- §1 根因=authority 链在任务内真源冲突裁决无强制消费义务（与 F1 一致）。
- §3/§4/OE-1 条款文本逐字保留用户裁决语义：铆钉权威高于派生载体；禁止宣告“真源取代用户要求/以现行真源为准/原要求意图已满足”；唯一合法出口=停下请求用户裁决（维持 or supersede/revoke --confirm-user）；“意图转译不豁免”显式锚定 uslog #1；零新 config 键；三档位 env-only warn 默认。
- §5 selftest 含静态锚+负/正控制+warn/off/无uslog SKIP。
- §6 C1-C8 含部署+verify。
- §7 边界：零业务域写死、不改下游 novelization-guide、不动 SKILL.md 行数面、零新 config 键；v1 漏报面由条款兜底+判例扩充（已登记 FMEA）。

## 4. OE-1 条款忠实性（plan-state output_examples）
- 忠实：覆盖“铆钉硬性格式/字面格式或行为约束”保护对象；覆盖事故宣告三形态（取代/以现行真源为准/意图已满足）；给出唯一合法出口（维持铆钉 or supersede/revoke 审计）；标注“意图转译不豁免”+判例锚 uslog#1；机制面 env-only/零新 config 键/默认 warn。无“点状放行 novelization-guide 特例”写入，无业务域写死。

## 5. git/产物证据
- `git status --short`: `?? docs/superpowers/specs/2026-12-06-authority-inversion-gate-design.md` `?? plans/task-authority-inversion-gate-20261206/`（其余无）。
- `git diff --stat`: 空。
- 未见对 mechanism 源码/下游项目/SKILL.md/config.json 的改动。

## 6. 结论
- 判定: ON_TRACK。当前仅计划/设计稿产物，方向与 uslog #1 一致，无 scope 漂移，无权威倒置语义被弱化。
- 证据不足说明: 设计稿为未跟踪新增（未比对工作树外历史版本），但内容与 plan Decisions/F3/OE-1 一致，保守判定 ON_TRACK。
- 建议: 下一步按 Next Step 执行 attest 锁定；进入 S2-S5 时保持 OE-1 条款文本逐字落盘（S2 禁改写）并确保门/selftest 落实“负控制无审计→拒锁”。
