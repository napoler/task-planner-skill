# 15 条缺陷修复·三样证据汇总（task-gate-systemic-fix-20261203）

> 每条三样：① 修复前怎样失效 ② 修复后同样操作如何被拦住/记录/不超时 ③ 部署位实测输出。
> 证据来源：plans/task-gate-systemic-fix-20261203/progress.md ACT 链、各 S 单元回执、本目录 logs。
> 汇总日期：2026-12-05。

## ① 写计划

### 条 1：调研检查装在终点（S1-S3，A 轨）
- 修复前：check-research-footing.sh 唯一调用点=check-complete.sh 收口；planctl init/add/update/set 无任何前置校验；没查资料就定方案，收口补一条来源了事。
- 修复后：`planctl.py` 的 add/update/set phases 段入口、attest-plan.sh 锁前（:935-960）、phase-start 首阶段各调 `check-research-footing.sh --only F1 --enforce`；check-complete 收尾保留复核。修复前失效复演=无 resources 的工程计划 phases 写入 rc=0 放行；修复后同一操作 rc≠0 拒写（S2 三入口实弹）。
- 部署位实测：verify.sh `check-research-footing 接线` 项 pass；selftest-planctl-chokepoints 44/44（含调研门四入口，主仓+worktree 双端复跑）。
- 用户裁决锚：#5「写方案前 + 开工前」。

### 条 2：收尾总检查在 ZCode 不自动运行（A 轨 completion gate）
- 修复前：outcome.result=COMPLETE 可直接写入，check-complete.sh 靠 Stop 事件（ZCode 未注册）触发；不跑总检查直接宣布完成无拦截。
- 修复后：planctl 写 outcome=COMPLETE 前强制跑 `check-complete.sh <plan>/task_plan.md`，rc≠0 拒写；`--force-unverified` 可写但标 verified=false 留痕。
- 部署位实测：本计划 P6 收口实弹（写 COMPLETE 被自己的新门拦→真过检查才落）见 VC14；selftest-next-step 22/22（含 --force-unverified 分支）。

## ③ 上锁

### 条 10：计划锁形同虚设（S37+S37b）
- 修复前：attest 锁整文件哈希；正常簿记（render/ACT 写入）必破锁报 TAMPERED（P1 活体判例）；处置=模型自登记重锁，真改目标看不出。
- 修复后：锁语义投影哈希（goals/requirements/vcs/phases/scope_limits/spec_baseline 五数组规范化）；verify 三级判定=整文件一致 exit0 / 语义一致「簿记演进」exit0 / 语义不一致 TAMPERED+写 plan-drift.jsonl；userpromptsubmit 回放「簿记演进」行进注入块（可见可审计）；TAMPERED 分支不缓存（每轮持续暴露）。
- 实弹四场景（S37 回执）：纯簿记→exit0 簿记演进；改 goals→TAMPERED+drift 行；未动→OK；重锁后 drift 不增长。selftest-final-gate-hash 22/22（S37b 适配 ①a/⑥a 判定归类：夹具动空白非语义键）。
- 本计划活体判例收口：planctl render 后 hook 曾报 PLAN TAMPERED（部署位旧门），重锁走 `--skip-dispatch-check` 留痕，无伪完成。

### 条 6：跳过/降级/放行全静默（C 轨 S20-S25）
- 修复前：`*_SKIP=1`/`--skip-*`/rc≠0,1/脚本缺失共 30+ 分支零留痕；check-gate-degraded/check-verdict 零调用方。
- 修复后：`lib/waiver-log.sh`（record/summary，七字段 JSONL）；SKIP/FORCE/DOWNGRADE/FAILOPEN/LEGACY 全分支写 `<plan-dir>/gate-waivers.jsonl`；收尾必跑 waiver summary+未授权 WARN；七关键门脚本缺失改 exit 1（提示重部署）；两零调用门接入 check-complete。
- 部署位实测：verify.sh waiver 相关项 pass；本计划 gate-waivers.jsonl 实际留痕（g/f worktree 运行残留可见 LEGACY 条目含 authorized/sid 字段）；selftest-waiver-log 6 断言。

## ⑤ 执行

### 条 3：Bash 写文件绕过检查（B 轨 B-2/B-5）
- 修复前：PreToolUse matcher 不含 Bash，sed -i/cp/重定向绕开范围、工作树、委派三检查。
- 修复后：matcher=`Write|Edit|Bash|Agent|CreateWorkflow|AmendWorkflow|SaveWorkflow|EvalWorkflowSnippet`；Bash 路径纯模式匹配判写入形态，非写入立即放行（延迟达标前提）。
- 部署位实测：`~/.zcode/cli/config.json` hooks.events.PreToolUse matcher 含 Bash（P4 注册+三次部署后核对）；本会话主仓直改 skills/ 被 worktree-gate BLOCKED 的活体记录（4 次，S40 合并冲突场景门按设计工作）。

### 条 5：检查太慢超时放行（B 轨 B-1/B-3+缓存减重）
- 修复前：3 天日志 360 次失败/303 次超时；Write PreToolUse 实测 4035ms；超 8s 被放弃且放行。
- 修复后：四 hook 减重（stdin 单次解析/快路径/O(1) 指针检查）；selftest-hook-latency 9 组合断言 p95≤300ms；P5 后 S37 增重致 ups-planned 413ms 回归，加 attest verify 三文件内容键缓存→p95 279ms。
- 实测（R1 批复跑）：`PASS: 9/9 组合在阈值内`，p50/p95 全列（pre-write 204ms / ups-planned 279ms / ss-planned 604ms 等）。

### 条 8：验证通过是自报（S35）
- 修复前：`planctl vc-pass` 只改状态不执行命令；⑥ 不重跑。
- 修复后：`vc-pass --run` bash -c 实跑验证命令（timeout 300s），rc=0 才写 pass+记录输出 sha256；check-complete 复核无 verified 凭证打 WARN。
- 实测：selftest-planctl.py 21/22（phase_done_vc_pass_fail 适配后全过，S42）；本计划 VC 回填走同链路。

### 条 9：已审计是自报（S36+S36b）
- 修复前：audit-add 接受自写 APPROVED；无档位声明直接免审。
- 修复后：audit-add --artifact 必填（文件存在非空含结论词），记录 artifact_sha256；check_audit 重算哈希失效即 AUDIT_ARTIFACT_INVALID。
- 实测：selftest-plan-audit-gate 24/24（S36b 适配）；selftest-analysis-delegation 12/12（含负控制 AD-11）。

### 条 7：档位可自降（S34）
- 修复前：standard 改 mini 即少过检查；check-complete 不复核档位。
- 修复后：档位进锁；降档须 `--downgrade --reason`（_TIER_RANK 拦截非法降档）+留痕；check-complete 复核 check-tier-consistency。
- 实测：selftest-plan-tier 32/32；本计划 attest 锁含 tier 字段（Change #9 重锁实弹）。

## ⑥ 收尾

### 条 11：ZCode 必失败门 I10（B-7）
- 修复前：check-complete 对部署位薄壳精确 grep 四锚，薄壳写「一致性对齐核查」（无斜杠）→ZCode 终验必 FAIL。
- 修复后：install-stub.sh 薄壳含四字面串+事实源行；selftest-deployed-form 7 断言（锚清单从 check-complete 程序化解析防漂移）。
- 部署位实测：五部署位部署后 verify 41/0；deployed-form 于部署位形态实跑过（B 轨回执+S40 后复验 7/7）。

### 条 2 收口关联（重复于②，此处收口面）：check-complete 收尾链接入 gate-degraded/verdict/waiver summary（C-4）；36 处 fail-open 留痕（$_CC_WAIVER_LIB）。

## 全程

### 条 4：触发配置不在仓库（B-4/B-5/B-6）
- 修复前：hook 配置人工维护；仓库三份模板各说各的；代码按「配好了」写。
- 修复后：`config/hooks.zcode.json` 唯一事实源（${TASK_PLANNER_ROOT} 占位、无 Stop 裁决写入 $comment）；install.sh `--register-hooks zcode [--dry-run]`（所有权合并+幂等+备份）；verify.sh 契约对账不一致即 fail（占位展开根=部署位优先）。
- 部署位实测：verify 41/0 含契约对账；P4 期间对账门现场拦截两类真实不符（canonical 根 vs 部署位根）后修正——门按设计工作的活体证据。
- 用户裁决锚：不加 Stop、Bash 加入 matcher。

### 条 12：已知缺陷登记未修（C-5/C-6+部署同步）
- 修复前：I8/I6/I9/I12 登记后未修；verification-gate:71/longform-continuity:68 指向不存在路径；三卫星部署位旧版。
- 修复后：I6 复现后修（缺陷登记面掩码）；I9 复现后修（本计划自身目录簿记自动豁免）；I2 复现后修（scope 回退按 scope 路径）；I8 于 S1 一并修；两处路径改正确；部署同步五位。
- 实测：C 轨回执含 I6/I9/I2 各自复现原始输出；verify 41/0。

### 条 13：自测不测接线（S32/S33）
- 修复前：37 个检查脚本 34 个有自测，无一断言「某检查在某步真被调用」。
- 修复后：`config/gate-schedule.tsv` 七门位声明（TAB 五列）+`selftest-gate-schedule.sh` 30 断言：对每门构造应拒例真跑该步命令断言被拒+4 个变异负控制（删接线→放行→测试自身失败）。
- 实测：gate-schedule 30/30（S39/S40 锚迁移后重跑全过）；本计划合并冲突场景（S40 worktree-gate 拦主仓直改 4 次）=接线有效的运行时活体证据。

### 条 14：裁决只在会话记忆
- 状态：**阻塞于用户确认引文（合法未完成，非伪完成）**。authorityctl collect 已抽 5 条候选并呈用户（建议入账 [5] 授权根+[2] 深度要求）；无逐字引文的 Stop 否决/禁重型门待用户粘 authority/inbox.md（agent 禁写）。按授权④「写入前请确认引文」保持阻塞态。
- 机器面已具备：collect/search/brief/supersede/revoke 全链（S 权威账本既有机制）。

### 条 15：单文件体量超标（S38-S45）
- 修复前：check-complete.sh 3553 行 / planctl.py 5883 行 / init-session.sh 1955 行。
- 修复后：159 行（+lib/cc-{hook-gates,scope-porcelain,main-gates,final-gates}.sh 558/74/2598/179）/ 2468 行（+lib/planctl_{common,gates,render,recovery}.py 206/1364/974/1332）/ 988 行（+lib/is-{render-inject,baseline-lane,finalize}.sh 519/137/328）。每刀纯机械搬移+归一化等价哈希一致+关联自测零新增。
- 实测：py_compile/bash -n 全过；四次全量回归终态 144/6（零本任务回归，6 项=并行任务连带 5+并发超时 1，详见 VC9-baseline-diff.md）。

## 总量证据
- 四次全量回归：129/21 → 129/21（归因批）→ 142/8 → **144/6（终态）**；基线 5 项中净修复 3（evidence-anchor/git-commit/locked-decisions FAIL→PASS）。
- 五部署位 verify：41 pass / 0 fail（三次部署后均为 41/0）。
- 合并链：0965171a（P5 全量）→547110e7（R1+R2+缓存）→aefd9496 merge（R3）→master 含并行任务融合（A1+投影/alignment-fix/Rule 127）。
- 留置 6 项归属：enumerate-first EN-06+template-json TJ-01a/02a+agent-coverage AC-05+dual-qc DQ-08+media-agents MA-08=并行会话（task-analysis-delegation/alignment-fix/63f7a1a2）未同步文档面；deploy-sync=并发超时单跑 5/5。
