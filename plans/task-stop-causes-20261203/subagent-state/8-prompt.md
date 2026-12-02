# S17/S18 派发材料包：planctl 自愈子命令（逐字采用）

## 1. 目标
planctl.py 新增两个幂等自愈子命令 migrate-builtin 与 repair-tier。关联 VC5。
需求锚：R1:「我发现最近经过更新后…频繁在没有真正解决问题前就停止…总是停在没有完成时候」；双锚=专档 #1。

## 2. 输入(计划四文件必传,绝对路径)
- task_plan: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203/task_plan.md — 只读(状态由主进程翻转,禁止修改)
- findings: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203/findings.md — 可写=仅追加 `#### [sub:8-Migrate] <标题>` 到 `## Research Findings` 段末,禁改既有内容
- progress: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203/progress.md — 可写=仅当前 Phase 段「Actions taken」下追加 `  - [sub:8] <摘要>`,禁改 Status/Started
- knowledge-brief: 同目录 knowledge-brief.md — 只读
- 唯一可改文件: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/skills/task-planner/scripts/planctl.py

## 3. 实现规格 A：migrate-builtin 子命令（--plan-dir required）
1. read_state → doc；收集 template_checks 中 section=="builtin_steps" 的既有 id 集合。
2. 解析 Path(__file__).resolve().parent.parent/config/builtin-steps.tsv（跳过#行，制表符分列：id/gate/group/title/evidence_kind/command_tmpl/note）。
3. tier 映射：plan_tier∈{standard,full}→全部行；mini→仅 gate∈{lock,final}；l0-lite/trivial→emit {"migrated":[],"noop":"l0-lite/trivial 零 attest 通道，无需迁移"} rc=0。
4. 缺失 id → 追加检查项 {"id":<id>,"section":"builtin_steps","block":<gate>,"text":<title>,"checked":false,"note":<note>,"tags":["builtin","gate:<gate>","group:<group>"]}。
5. 有补种 → 追加 decision {"id":"D-BUILTIN-MIGRATE","decision":"[builtin-migrate] 已补种缺失内置步骤: <逗号ids>","rationale":"存量计划迁移（迁移而非 SKIP，D3）"}；commit_state 后调 render（子进程调自身 `render --plan-dir`）；emit {"migrated":[ids]}；无缺失 emit {"migrated":[],"noop":true}。幂等：二次运行 migrated=[]。

## 4. 实现规格 B：repair-tier 子命令（--plan-dir required）
1. tier→身份映射 {"l0-lite":("templates/json/l0-lite.template.json","l0-lite"),"mini":("templates/json/mini-lite.template.json","mini-lite"),"standard"/"full":("templates/json/task_plan.template.json","general")}。
2. 比对 doc.template_type/template_ref；仅不一致才改：template_type=映射值；template_ref=repo 相对形式 `skills/task-planner/templates/json/<文件名>`（先 Read 本计划 plan-state.json 的 template_ref 字段确认既有格式再写）。
3. 若计划目录存在 `.plan-attestation` → unlink 并在 emit 与 decision 中注明"已清旧 attestation，须重跑 attest 重锁"。
4. 有改动 → 追加 decision {"id":"D-REPAIR-TIER","decision":"[repair-tier] 档位身份对齐: <旧>→<新>","rationale":"消除半升级态"}；commit+render+emit {"repaired":{...}}；无改动 emit {"repaired":null,"noop":true}。幂等：二次运行 noop。
5. CLI 注册：add_cmd 两行，help 文案简短；新增代码带 What/Why 注释（对齐 125 区块风格）。

## 5. 验收标准
- [ ] `python3 -m py_compile <planctl.py>` rc=0
- [ ] `--help` 含 migrate-builtin 与 repair-tier
- [ ] 实弹幂等：对 §2 计划目录运行 migrate-builtin 两遍（第二遍 migrated=[]）、repair-tier 两遍（第二遍 noop）
- [ ] render 后 Decisions 表可见 [builtin-migrate]/[repair-tier]（按实际是否触发）

## 6. Scope 禁改清单
- 范围=仅 planctl.py 新增两子命令与 CLI 注册；禁改既有函数/行；禁 git add/commit/checkout/reset（只读 git diff 允许）

## 7. 工作路径 / 时长预算
- worktree: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203
- 45 分钟；超时返回 partial

## 8. 返回格式(严格 8+1 字段)
```
status: done | partial | failed | timeout
acceptance: <n>/<total> - [1:PASS 2:PASS 3:PASS 4:PASS]
files: <绝对路径>(+N/-M); ...
evidence: <命令→关键输出行>; ...
checkpoint: <绝对路径> (status: done|failed)
findings_written: #### [sub:8-Migrate] | none
blockers: none | <一句话>
confidence: HIGH | MED | LOW
spec_receipt: none
```

## 9. checkpoint 落盘路径(强制)
- /mnt/data/dev/task-planner-skill/tmp/worktrees/task-stop-causes-20261203/plans/task-stop-causes-20261203/subagent-state/8-Migrate.md（头部 status: 行；T5 最终结论=同一 8 字段块）

## 10. 上下文预算
- ≤3000 字符主 prompt；防幻觉契约：全部事实性输出带来源锚（file:line/命令→输出），无锚=违规退回。
