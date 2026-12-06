# checkpoint: CR-r1 修复轮 — spec-contract.py 4 处精准修改

- 任务: task-inject-slim-20261207（CR-r1 修复轮）
- 时间: 2026-12-07
- 文件: `/mnt/data/dev/task-planner-skill/tmp/worktrees/task-inject-slim-20261207/skills/task-planner/scripts/spec-contract.py`（唯一编辑目标）

## 4 处修改（已生效）

1. 新增 `render_full_doc(data, tier)`，定义在 `def atomic_write` 之前（sync/check 同源，返回含谱系头整文档，供精确比对；CR-r1 MAJOR-1）。
2. sync 第 3 段改为调用 `render_full_doc(data, tier)`，删除原 `full_body`/`full_doc` 独立构造；补 MINOR-2 弱事务性注释；保留 print 行。
3. check 第 5 项 else 分支改为 `full_txt != render_full_doc(data, tier)` 精确整文档比对（原子串判定漏检修复，CR-r1 MAJOR-1）。
4. main 新增 `--full` 参数；render 分支改为 `digest=not args.full`（默认 digest 与加载面一致，MINOR-1）。

## 验证证据（全部在 worktree skills/task-planner 下执行）

- `python3 -m py_compile scripts/spec-contract.py` → rc=0
- `python3 scripts/spec-contract.py sync` 连续两次 → rc=0/0；输出逐字相同（diff rc=0）：`v=3 sha=9ee491`
- `python3 scripts/spec-contract.py check` → rc=0，`5/5 一致`
- `python3 scripts/spec-contract.py render` → 3 条 digest 数据行（grep `^|` 计 5 = 表头+分隔+3 行）；`render --full` 计 17（全表）；head -3 为 BEGIN 锚行+标题+空行
- `TASK_PLANNER_ROOT=<worktree>/skills/task-planner bash scripts/selftest-format-contract.sh` → `Total: 6 PASS=6 FAIL=0`，rc=0
- 篡改复测（MAJOR-1 自证）：向 `references/format-contracts-full.md` 追加伪造行 → check rc=3，报 `FAIL references/format-contracts-full.md 与 render 全表不一致——JSON 已更新未 sync 或文件被改`；随后 `sync` 恢复 + `check` rc=0（5/5）

## 备注 / 风险

- 只 Edit 了 spec-contract.py 一个文件。sync 验证按请求重生成 SKILL.md / lib/install-stub.sh / references/format-contracts-full.md（其中全表谱系头按新 `render_full_doc` 文案更新为「渲染分层，2026-12-07 注入瘦身批次」），属授权范围内生成产物，非手工编辑。
- worktree 中另有计划前期既有未提交变更（SKILL.md、install-stub.sh、critical-rules-part07.md、check-spec-contract.sh、spec/format-contracts.json 等）及一个 untracked 研究产物，均非本轮改动。
- `git diff -- skills/task-planner/scripts/spec-contract.py` 显示第 92 行 `${TASK_PLANNER_ROOT}` 前缀为前期既有变更，非本轮所改。
- 未发现与既有门/消费链冲突；无需跨项目写入；无 blocker。
