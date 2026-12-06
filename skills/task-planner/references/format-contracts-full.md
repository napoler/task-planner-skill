<!-- 由 scripts/spec-contract.py sync 从 spec/format-contracts.json 渲染（禁手工编辑）；
     加载面 digest 版嵌入 SKILL.md 与 lib/install-stub.sh（task-inject-slim-20261207 渲染分层） -->

# 加载期固定格式契约·全表

### 加载期固定格式契约（P0 — 与机器门同源；写计划前必读）

| 契约 | 格式要求 | 正例 | 反例（写出即 attest 拒锁返工） |
|---|---|---|---|
| task_plan.md 派发型 Phase S-unit 表数据行 | 行首必须为 \| S<纯数字> \|（S 后紧跟纯数字，禁字母前缀/后缀/连字符） | `\| S1 \| 实施 \| code-assistant(haiku-1) \| a.py \| PASS \| 10min \| 1f/60l/10min \| 9列含粒度三值 \| pending \|` | `\| SU1 \|` `\| S-1 \|` `\| S1a \|` |
| S-unit 表头行 | 表头行以 \| ID \| 开头且整行含「执行体」字样，缺任一不计为有效表头 | `\| ID \| 目标 \| 输入 \| 执行体 \| 验收 \| 时长 \| 粒度 \| 风险 \| 状态 \|` | `\| ID \| 目标 \| 输入 \| （整行无执行体字样） \|` |
| S-unit 数据行执行体列（第 4 列） | 执行体列非空且不能写 -（继承或具体类型） | `code-assistant(haiku-1)` | `（空）` `-` |
| S-unit 数据行粒度三值列（第 8 列） | JSON 原生计划必填实值 Nf/Nl/Nmin，且 ≤2f/≤100l/≤15min；超限须行内「例外登记」放行 | `1f/60l/10min` | `（空，JSON 原生计划=拒锁）` `2h（格式不可解析）` `3f/60l/10min（超 2f 上限无例外登记）` |
| task_plan.md 🎯 Goal 单元表区块 | standard/full 档必须有 🎯 Goal 单元表区块；表头行含 goal-id 且六列关键词齐（goal-id/任务名/目标/完整验证方式/对应 S-unit/状态） | `## 🎯 Goal 单元表\n\| goal-id \| 任务名 \| 目标 \| 完整验证方式 \| 对应 S-unit \| 状态 \|` | `（standard 档缺整个区块）` `表头缺「完整验证方式」列关键词` |
| Goal 单元表数据行 goal-id 列 | goal-id 匹配 ^G([0-9]+)$ 且从 G1 起连续，禁 GU1/G-1/G1a | `G1` | `GU1` `G-1` `G2（跳号）` |
| Goal 单元表「完整验证方式」列（第 5 列） | 非空/非 - / 非 <占位符> / 禁含「检查没问题」类无据表述 | `bash scripts/check-spec-contract.sh → rc=0 且输出 4/4` | `（空）` `<TBD>` `检查没问题` |
| 子代理回执块（subagent-state 回执） | 回执块必须包含 8 字段（status/acceptance/files/evidence/checkpoint/findings_written/blockers/confidence），行首锚定 ^[[:space:]]*<field>:；缺字段/契约外字段/块尾附加/值域越界均违规 | `status: done
acceptance: 1/1 pass
files: none
evidence: bash -n ok
checkpoint: /p/subagent-state/1.md
findings_written: none
blockers: none
confidence: HIGH` | `缺 status 行（8 字段不全）` `status 与 acceptance 之间插入 summary: 契约外字段` |
| Subagent Handoff 登记表 failed/timeout 行（task_plan.md） | Handoff 登记表中状态含 failed 或 timeout 的行必须回填 checkpoint 路径且对应检查点文件存在，并填写 rescue 挽救档位留痕；enforce 档违规 exit 1 | `\| 1 \| executor \| failed \| /abs/subagent-state/1-executor.md \| ①改派:done \|` | `failed 行 checkpoint 列为空或 -（无检查点续跑证据）` `failed 行 rescue 列空（无挽救档位留痕）` |
| sync-cleanup changes 处置登记（action 字段） | 命中已声明旧方案关键词后，changes 段必须登记处置：resolved: 后证据剥空格非空，或 keep: 清单与命中路径有前缀/子串交集；enforce 档未处置 exit 1 | `resolved: 已删除旧符号引用并通过 grep 复核` | `unresolved:...（仅子串含 resolved: 但非段首标记，不算处置）` `resolved:   （证据为空壳）` |
| plan-template-kit 模板谱系头（template-lineage spec_version） | 模板文件必须携带 template-lineage: 头且 spec_version=N 与当前 kit spec_version 一致；OUTDATED/MISSING 判为失败（exit 1） | `<!-- template-lineage: plan-template-kit@x.y.z spec_version=3 ... -->` | `缺 template-lineage: 头（MISSING）` `spec_version=1 但当前 spec_version=3（OUTDATED）` |
| verification.md 终验结论行（outcome） | verification 文本必须包含真实 outcome 行（跳过含 ` / ` 的模板示例行）；取最后一个真实 outcome；BLOCKED 必须紧邻 confirmed:true，否则 rc1 | `outcome: COMPLETE` | `缺 outcome 行（无真实结论）` `outcome: BLOCKED 但无 confirmed:true（未获用户确认）` |
| verification.md VC 条目与 Verify command 成对绑定 | 每个 VC-N 条目必须存在成对的 **Verify command**: 行且命令文本非真空（可判定）；缺命令/真空命令为违规 | `- [x] VC-1 ...
  - **Verify command**: `bash scripts/check-x.sh`` | `VC-1 条目存在但无 **Verify command**: 行` `**Verify command**: （空/真空命令）` |
| task_plan.md R/VC 映射表与 VC 段解析行格式 | R/VC 覆盖核对依赖可解析的 R 行、映射表行、VC 行；行格式须匹配解析正则，否则 R→VC 双向覆盖无法机械判定 | `- **R1**: ...
\| R1 \| VC-1, VC-2 \|
- [ ] VC-1 ...` | `R 行不符合 - **R<n>**: 格式（解析漏检）` `映射表行 R 列不可解析或 VC 列为空` |
| evidence/*.out 机器落盘痕迹头（VC 编号 + ISO8601 时间戳） | evidence/*.out 机器落盘痕迹必须在头 3 行内包含 VC 编号与 ISO8601 时间戳；缺任一则判定不可辨识（degraded） | `# VC-1
# 2026-12-05T10:00:00Z
<command output>` | `头部缺 VC-N（无法绑定到具体 VC）` `头部缺 ISO8601 时间戳（无法判定新鲜度/时序）` |

反例即门拒锁判例（如 SU1 不被门正则识别→数据行 0→拒锁）；提示级（不阻断）契约用 `python3 scripts/spec-contract.py list` 查看。权威源 `spec/format-contracts.json`，本区块由其渲染（sync 写入），禁手工编辑本区段。
