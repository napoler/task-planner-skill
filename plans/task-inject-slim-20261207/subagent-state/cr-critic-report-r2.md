# Critic Report R2 — task-inject-slim-20261207 3b 契约渲染分层（复审 commit 21237ac6）
维度: 一致性 / 完备性 / 错误处理(门判定) / 回归面 / 兼容性 | 总计: 3（BLOCKER0 / MAJOR0 / MINOR0 / NIT3）
裁决: **APPROVED**（R1 的 2 个 MAJOR 均已修复并经独立复测通过；无未解决 BLOCKER/MAJOR）

---

## R1 发现闭环核验（逐条独立复测）

| 编号 | R1 问题 | 处置 | 独立复测结论 |
|---|---|---|---|
| MAJOR-1 | references 全表用子串 `in`，追加/前置漂移漏检 | 抽 `render_full_doc`（sync 写/check 比同源），check 第5项改精确 `full_txt != render_full_doc(...)` | 已修·复测通过（见下） |
| MAJOR-2 | 四处 stale 4/4（Rule128.2/128.3、check-spec-contract.sh、JSON:137） | 全部同步（三处产物/五项/5/5） | 已修·grep 清零 |
| MINOR-1 | render 输出全表与加载面 digest 不一致 | render 默认 digest + `--full` | 已修·默认==SKILL.md 区段 IDENTICAL |
| MINOR-2 | sync 三处非原子 | 注释披露弱事务性（check 第5项可检出） | 已处置（接受） |
| MINOR-3 | digest 丢弃同门 S-unit 兄弟契约 | 计划 findings F-DIGEST-TRADEOFF 登记 | 已登记（findings.md:15 + plan-state.json） |
| NIT-1 | 任务号硬编码进产物头 | 中性「渲染分层，2026-12-07 注入瘦身批次」 | 已修 |
| NIT-2 | digest 指针裸相对路径 | 改 `${TASK_PLANNER_ROOT}/references/...` | 已修（薄壳 4 位一致；引入源侧 1 处 NIT，见下） |
| NIT-3 | s-unit-row 正例列序错位（pre-existing） | 第3列=输入 a.py / 第4列=执行体归位 | 已修 |

---

## 本 R2 独立复测证据（全部工作树实跑）

### ① MAJOR-1 篡改捕获（精确比对已生效）
对 `references/format-contracts-full.md` 四种篡改形态逐一实跑 `check`：
- T1 追加伪造行 → **rc=3**，报「与 render 全表不一致——JSON 已更新未 sync 或文件被改」
- T2 标题后前置恶意段落 → **rc=3**
- T3 改既有行（outcome） → **rc=3**
- T4 仅改 H1 标题 → **rc=3**
- T5 恢复原文件 → **rc=0 (5/5)**
结论：R1 的子串漏检类（追加/前置/标题漂移）全部被精确整文档比对捕获，MAJOR-1 闭环。

### ② 四处 stale 4/4 清零
- `grep "输出 4/4"` skills/ scripts/ → 0 命中
- `grep "4/4 一致"` → 0 命中
- `grep "0=4/4"` → 0 命中
- `skills/task-planner/references/critical-rules-part07.md:11` Rule 128.2 → 已补「sync 共三处产物 + digest/全表分层」注记
- `:12` Rule 128.3 → 「五项…输出 5/5」
- `scripts/check-spec-contract.sh:10` → `0=5/5 一致`
- `spec/format-contracts.json` goal-verify-column good → 「输出 5/5」；s-unit-row good 列序归位（输入 a.py / 执行体 code-assistant）
- 契约面残留 `4/4` 扫描（spec/format-contracts-full/SKILL/stub/Rule128）→ 0
结论：MAJOR-2 全清。

### ③ sync 幂等 + check/门链
- `py_compile` OK
- `sync` ×2 → SKILL.md / install-stub.sh / references 三文件 git hash 两次完全不变（幂等 PASS）；git status 干净
- `check` → `5/5 一致` rc=0；三产物 sha 一致（SKILL=stub=9ee491）
- `selftest-format-contract.sh` → 6 PASS / 0 FAIL rc=0（FC-01 断言 5/5、FC-02 tamper 自证复归 rc=0）
- `check-spec-contract.sh` → rc=0

### ④ 薄壳三态（回归面）
重生成四薄壳模板：zcode=6058B@BEGIN16 / claude=7084B@BEGIN14 / opencode=8163B@BEGIN42——全部 <15360（薄壳三态判定正确）、BEGIN ≤60（FC-05 阈值）、digest 指针 `${TASK_PLANNER_ROOT}/references/format-contracts-full.md` 在位（各计 1）。引用列序变更后行长度未见异常。

---

## 残留项（NIT，不阻断 APPROVED）
### [NIT-1] 源 SKILL.md 指针风格与同文件其它引用不一致
- 位置: `skills/task-planner/SKILL.md:24`
- 原文: `其余契约…见 \`${TASK_PLANNER_ROOT}/references/format-contracts-full.md\`（sync 同步生成）`
- 说明: 同文件 :29/:35/:36 其它指针用裸相对 `references/…`；本行为修 NIT-2（薄壳一致性）引入 `${TASK_PLANNER_ROOT}/` 前缀。功能上源/薄壳两种部署态均可解析到同一文件（TASK_PLANNER_ROOT 缺省=skill 根），仅源侧风格微偏。可选：源侧保留相对、薄壳侧前缀（需分渲染），或接受现状。不影响正确性。
- 置信度: HIGH

### [NIT-2] render_full_doc 定义位于 sync 之后
- 位置: `skills/task-planner/scripts/spec-contract.py`（`sync` 引用 `render_full_doc`，函数定义在其后）
- 说明: Python 调用期解析，`main()` 运行前两函数均已定义，实跑 sync 正常；仅阅读顺序上“先引用后定义”，非缺陷。
- 置信度: HIGH

### [NIT-3/pre-existing·out-of-scope] selftest-doc-script-paths 2 处 missing（非本次引入）
- `references/critical-rules-part07.md:31 task-planner/scripts/scan-template-spec.sh`、`SKILL.md:11 skill-fix/references/standard-87-entry-budget.md`；父提交 6be00ffa 已存在，确认 pre-existing，不属本任务范围。
- 置信度: HIGH

---

## 维度负结果（未发现新问题）
- 一致性: Rule 128.2/128.3、check-spec-contract.sh、JSON good 与实现（五项/5/5）现已一致；无新漂移。
- 门判定: 精确比对无新增灵异分支；sha 锚双向（SKILL 锚=实算、stub 锚=实算=expect_sha）维持。
- 幂等: 连跑 sync 三产物稳定；半态仍可被 check 第5项 rc=3 检出（不静默）。
- 兼容性: 新薄壳均 <15360；升级旧端点仍需重跑 install.sh（rsync 补 references 全表 + 重生成薄壳），升级路径平滑；未重装前旧端点保持自洽旧版。
- 回归: 未发现因列序/指针文本变化导致的门或 selftest 断言破裂（无 selftest 直接消费 JSON good 字符串）。

---

## 验证摘要
- 复测项 4 大类（MAJOR-1 篡改 4 形态 / 4 处 stale grep / sync 幂等+check+selftest+gate / 薄壳三态）全部 PASS
- 通过率 100%；无 BLOCKER / 无 MAJOR
- 未运行: 完整 install→四宿主 verify.sh 真机（无部署前提；以薄壳生成尺寸/行号 + rsync 逻辑推演覆盖）
