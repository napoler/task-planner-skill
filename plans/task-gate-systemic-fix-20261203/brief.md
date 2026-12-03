# 任务书 — task-gate-systemic-fix-20261203

> 本文件是 Plan Writer 的唯一输入面。用户原话以同目录 `user-session-log.md`（#1–#5）为准。

## 1. 目标卡

- **用户原话**（#2）：「除此之外，是否还有其他设计缺陷？因为连这种弱智的缺陷都存在，那么整个项目的可信度或者可靠度都存在重大嫌疑。所以我希望这一次性的可以挖掘出当前的各种的重大缺陷，设计缺陷都必须进行解决。一次性解决，不要停留，只留，只停留在表面的」
- **用户裁决**（#5）：调研检查放在「写方案前 + 开工前」；已批准《门控体系修复：按一个任务的时间线看（15 条）》。
- **目的**：用户报告的"调研门装在终点"经普查确认是同一根因下的一个实例——管控点没有挂在"不经过它就无法完成对应动作"的位置，且每个修复的正确性都依赖一个没人核实的运行时事实（hook 是否注册、matcher 是什么、部署位是否同步、检查在哪个时点被谁调用）。自测只验证"检查脚本自身逻辑"，从不验证"检查是否被接上"。
- **交付物 + 验收**：15 条逐条修复；每条交三样——修复前它怎样失效的证据、修复后同样操作被拦住/被记录/不再超时的证据、部署位上的实测输出。全量自测失败集合不超过 master 基线。五个部署位 `verify.sh` 0 fail。部署后 24 小时 ZCode 日志里检查超时次数为 0（基线 303 次/3 天）。
- **不做**：不重写技能家族；不改 agent 模型档；不做 Stop 阻断（用户 12-03 裁决）；不新增独立检查（只把既有检查接到该在的步骤）；删除任何既有脚本前先列清单问用户。

## 2. 批准的修复清单（问题 → 后果 → 改动）

### ② 写计划
**1. 调研检查的时机**（用户已定：写方案前 + 开工前）
- 现在：只在 ⑥ 收尾查；查不过时补一条来源就能过，任务不重来。
- 改动：`planctl.py` 写"阶段拆分"的三个入口（`add`/`update`/`set` 的 phases 段）调用 `check-research-footing.sh --only F1 --enforce`（新增 `--only` 参数，默认行为不变），工程类任务无来源则拒绝写入（rc=3）；`attest-plan.sh` 锁前、`planctl phase-start` 首个阶段各再调用一次。⑥ 保留作复核。Rule 97.9.3（`skills/task-discipline/references/critical-rules-discipline-part10.md:36`）接线说明同步。

**7. 档位可以自己降**
- 改动：档位进锁；降档须 `--downgrade --reason` 并留痕；`check-complete.sh` 复核 `check-tier-consistency.sh`。

**9. "已审计"是自报的**
- 改动：`planctl audit-add` 须绑定审计子代理输出文件路径且文件含结论词，否则拒绝。

### ③ 上锁（可选）
**10. 计划锁形同虚设**
- 改动：锁对象改为语义投影（goals/requirements/vcs/phases/scope/spec）；锁后语义变更自动写 `plan-drift.jsonl`，交付摘要列出；重锁须附变更清单。

**6. 跳过、降级、没跑起来全是静默的**
- 改动：新增 `scripts/lib/waiver-log.sh`，各跳过/降级/放行分支自写 `<plan-dir>/gate-waivers.jsonl`；收尾报告必列；关键检查脚本缺失改为失败；`check-verdict.sh`、`check-gate-degraded.sh` 两个无调用方脚本接上（删除先问用户）。

### ⑤ 执行
**3. 用 Bash 写文件不经过任何检查**
- 改动：第 5 条减重达标后，把 Bash 加入 ZCode PreToolUse 触发列表。

**5. 检查太慢，超时就被放行**
- 改动：`zcode-pretooluse.sh`、`zcode-posttooluse.sh`、`zcode-sessionstart.sh`、`zcode-userpromptsubmit.sh` 减重（单次解析、快路径退出、去掉每次全目录扫描）；新增 `selftest-hook-latency.sh`，p95 超 300ms 即失败。

**8. "验证通过"是自报的**
- 改动：`planctl vc-pass --run` 实跑该验证命令，rc=0 才写 pass 并记输出哈希；收尾重跑已通过的验证命令。

### ⑥ 收尾
**2. 收尾总检查在 ZCode 上不会自动运行**
- 改动：`planctl.py` 所有写 `outcome.result=COMPLETE` 的路径，写入前先执行 `check-complete.sh`，不过则拒绝；`--force-unverified` 可写但标记"未经终验"并留痕。删除入口模板（`lib/install-stub.sh` 薄壳生成处）里无效的 hooks 声明。不碰 Stop。

**11. 一道检查在 ZCode 上必然失败（I10）**
- 改动：`lib/install-stub.sh` 薄壳模板补齐 `一致性/对齐核查` 等四锚字面串；新增 `selftest-deployed-form.sh` 在部署位实跑一遍夹具计划。

### 全程
**4. "哪些事件触发哪些检查"的配置不在仓库里**
- 改动：新增 `skills/task-planner/config/hooks.zcode.json`；`install.sh` 加 `--register-hooks zcode [--dry-run]`（按 command 去重合并、保留第三方条目、原子写）；`lib/verify.sh` 不一致即失败（删除 :301-303 的 hint-only）。

**12. 一批已知缺陷登记后没修**
- I8（`check-research-footing.sh:469-490` F4 适用性跟随 F1 的 SKIP）、I6（`check-availability-claims.sh:124-156` 扫描面排除缺陷描述段）、I9（`git-baseline.sh` 对本计划目录簿记文件自动豁免）、I12（render 输出全量终验专用块）、I2（`lane-detect` fallback 收窄到本计划 scope）；动手前逐条复核。
- `skills/verification-gate/SKILL.md:71`、`skills/longform-continuity/SKILL.md:68` 悬空引用改对路径；task-dispatch / plan-resume / progress-tracker 部署位随全量部署同步。

**13. 自测只测"检查脚本本身"，不测"有没有接上"**
- 改动：新增 `config/gate-schedule.tsv` + `selftest-gate-schedule.sh`：对每道检查构造应被拒的例子，真跑那一步的命令断言被拒；再做"去掉接线"的变异副本，断言测试自身失败。新增 `selftest-hook-contract.sh`。

**14. 约束设计的裁决只在会话记忆里**
- 改动：有原话的裁决经 `authorityctl.py collect --confirm-user` 入账（执行时请用户确认引文）；无原话的列入 `inbox.md` 待用户粘贴。

**15. 单文件体量超标**
- 改动：`check-complete.sh`（3300 行）、`planctl.py`（5306 行）、`init-session.sh`（1931 行）按功能拆文件，命令行用法不变，以全量自测为准。放最后。

## 3. 执行结构（分期建议）
- P1 准备：master 基线自测、建计划、上锁。
- P2 止血·三轨并行（各自独立工作树，分支从当前 master 分叉）：
  - 轨道 A 状态机：条 1、条 2 + I8、I12。文件：`planctl.py`、`check-research-footing.sh`、`attest-plan.sh`、规则条款。
  - 轨道 B hook：条 3、4、5、11。文件：四个 `zcode-*.sh`、`config/hooks.zcode.json`、`install.sh`、`lib/verify.sh`、`lib/install-stub.sh`、两个新 selftest。
  - 轨道 C 留痕：条 6 + I6、I9、I2 + 两处悬空引用。文件：`scripts/lib/waiver-log.sh`、各 `check-*.sh` 的跳过/放行分支、`check-complete.sh` 汇总、`git-baseline.sh`、`lane-detect.sh`。
- P3 接线测试（条 13）：A/B/C 全部合并后做，避免三轨各自半套接线。
- P4 止血收口：合并、全量自测对比基线、部署五位并对账、运行时口径复测；完成即汇报并继续。
- P5 深度阶段：条 7、8、9、10、14、15。
- P6 终验：逐条三样证据、收尾检查、完成。

## 4. 资源锚（F1 用；均经主进程亲自读过源码或日志）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-complete.sh:522`（调研门唯一调用点）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py:2917`（`phase-start` 无任何门）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py:2939`（`vc-pass` 只写状态）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py:2828`（`phase-done` 有五道硬门，正确范式）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py:560`（`outcome` 为普通可写字段）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/attest-plan.sh:884`（锁整文件哈希）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/attest-plan.sh:51`（八个 `--skip-*`）
- `/home/terry/.zcode/cli/config.json:53`（PreToolUse matcher 不含 Bash）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/register-hooks-cj.ts:139`（把 Bash 交给"ZCode 位 matcher"的注释）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/install.sh:193`（安装器不改 ZCode hook 配置）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/lib/verify.sh:301`（Stop 缺失仅提示）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/zcode-pretooluse.sh:38`（永不执行的 Bash 分支）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/zcode-posttooluse.sh:36`（每次工具调用扫全部计划目录）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-research-footing.sh:41`（"未被机器校验"）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-complete.sh:520`（门脚本缺失即放行）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-complete.sh:2557`（对部署位入口精确 grep）
- `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/check-plan-audit-gate.sh:46`（档位声明决定是否必审）
- 日志证据：`/home/terry/.zcode/cli/log/zcode-2026-12-02.jsonl`（`hook.run.failed timed_out` → 20ms 后 `tool.call.started`，会话 sess_127fd1b4，UTC 2026-12-01T17:04–17:06）

## 5. 产出示例实物（Rule 113.10；须进 `output_examples`，内容为将落盘的真实形态）

`skills/task-planner/config/gate-schedule.tsv`（节选，TAB 分隔）：
```
# gate	checkpoint	mode	protected_action	fails_when
check-research-footing.sh--F1	write-phases;attest;phase-start(first)	enforce	写阶段拆分;上锁;开工	工程面计划无 resources 或 locator 不可解析
check-complete.sh	outcome=COMPLETE	enforce	声明完成	任一硬门 rc=1
check-tier-consistency.sh	attest;outcome=COMPLETE	enforce	上锁;声明完成	档位与体量错配
check-gate-degraded.sh	outcome=COMPLETE	enforce	声明完成	存在未留痕的降级
```

`<plan-dir>/gate-waivers.jsonl` 一行样例：
```
{"at":"2026-12-03T10:00:00+08:00","gate":"check-research-footing.sh","kind":"SKIP","via":"RESEARCH_FOOTING_SKIP=1","authorized":false,"sid":"cec009fa"}
```

`skills/task-planner/config/hooks.zcode.json`（节选）：
```
{"events":{"PreToolUse":[{"matcher":"Write|Edit|Bash|Agent|CreateWorkflow|AmendWorkflow|SaveWorkflow|EvalWorkflowSnippet","hooks":[{"type":"command","command":"bash ${TASK_PLANNER_ROOT}/scripts/zcode-pretooluse.sh","timeout":8}]}]}}
```

审查命令与预期输出：
```
bash skills/task-planner/scripts/selftest-gate-schedule.sh
# 预期：[gate-schedule] PASS（含变异负控制），rc=0
bash skills/task-planner/scripts/selftest-hook-latency.sh
# 预期：[hook-latency] pretooluse p95=<≤300ms> posttooluse p95=<≤300ms> PASS，rc=0
TASK_PLANNER_ROOT=$PWD/skills/task-planner bash skills/task-planner/lib/verify.sh
# 预期：[verify] summary: N pass / 0 fail
```

## 6. 对 Plan Writer 的产出要求
- 结构范本：`/mnt/data/dev/task-planner-skill/plans/task-stop-causes-20261203/plan-state.json`（standard / L2 / general，12-03 通过全部门）。
- 全部经源仓 `planctl` 写入：`python3 /mnt/data/dev/task-planner-skill/skills/task-planner/scripts/planctl.py <子命令> --plan-dir /mnt/data/dev/task-planner-skill/plans/task-gate-systemic-fix-20261203 ...`；写入后 `render`。禁止直接编辑四个派生视图，禁止直接改写 plan-state.json。
- 必含：requirements（R 条目，type 仅"目标|手段"）、goals、phases（按第 3 节 P1–P6）、vcs（每个 phase ≥2 条，Verify command 必须是可执行的非真空命令并引用本 VC 产出物）、s_units（单 S-unit 粒度 ≤100 行改动；编号纯数字；Executor 用真实 agent 类型名：general-coder / executor / Code Assistant）、resources（第 4 节，绝对 path:line）、research（≥3 条带锚）、decisions（D1 调研检查位置=写方案前+开工前，用户原话 #5；D2 不注册 Stop，用户 12-03 裁决；D3 不新增独立检查）、output_examples（第 5 节）、isolation（工作树）、spec_baseline（`planctl spec-scan --write` 后登记）、scope（第 2 节涉及文件）。
- 自检：写完后依次运行 `check-plan-dispatch.sh`、`check-template-type.sh`、`check-tier-consistency.sh`、`check-vc-nonvacuous.sh`、`check-rvc-coverage.sh`、`check-step-placeholders.sh`、`check-spec-baseline.sh`（均在 `/mnt/data/dev/task-planner-skill/skills/task-planner/scripts/`），修到 rc=0。不要运行 `attest-plan.sh`（由主进程上锁）。
- 回报：写入摘要、各检查 rc、未尽事项。
