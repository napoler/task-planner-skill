# 缺陷卡 · P2（33 技能合规审计）

> P2 卡要求：级别 / 状态 / 证据锚 / 取证命令 / 原始结果 / 根因 / 风险 / 改法 / 复验命令 / 回滚（改法可为「改法+验证命令」粒度，不强制全文草稿）。

---

### ANN-01

- 级别：P2
- 状态：仍存在
- 证据锚：`skills/task-planner/SKILL.md` 等 29 个文件（`detector-summary.tsv` purity_cand 列）
- 取证命令：`/home/terry/.bun/bin/bun /home/terry/.zcode/skills/skill-fix/scripts/detect_drift.ts skills/task-planner | python3 -c "import json,sys;d=json.load(sys.stdin);print(d['content_purity']['candidate_count'])"`
- 原始结果：候选数 task-planner 50（N1-paren-date 29 / N1-date-tag 7 / N2-sess-id 3 / N2-task-session 11）、task-discipline 45、task-dispatch 22、plan-template-kit 13、verification-gate 5；其余技能 0-4。仅候选，未定性
- 根因：技能说明 MD 中以 `（2026-XX-XX task-id）`、`[task-xxx]`、`sess_xxx` 形式保留变更出处；随迭代累积
- 风险：杂讯挤占按需加载面；旧日期/会话 ID 对执行无贡献，却诱导「按旧结论执行」
- 改法：保留行为语义、剥离日期/会话/任务 ID——`（2026-11-25 task-x）` → `（判例）`；整段纯历史注记（无行为约束）删除；映射关系写入 commit message。逐文件 diff 审查，禁全局 sed 一次过（§五 写入最小化）
- 复验命令：重跑 detect_drift，`content_purity.candidate_count` 显著下降；被删段落用 `git log -S` 可回溯
- 回滚：`git restore <file>`（逐文件提交，便于单文件回滚）

---

### TPL-01

- 级别：P2（登记豁免为主）
- 状态：仍存在（判定为**豁免** + 1 个补强建议）
- 证据锚：`skills/task-planner/templates/**`（69 个未在 SKILL.md 出现的 .md）
- 取证命令：`/home/terry/.bun/bin/bun /home/terry/.zcode/skills/skill-fix/scripts/detect_drift.ts skills/task-planner | python3 -c "import json,sys;d=json.load(sys.stdin);print(d['lazy_pointers'])"`
- 原始结果：`unrouted=69`，全部位于 `templates/`（无一条在 `references/`）；`templates/` 由 `init-session.sh`/`template-catalog.sh` 机器消费，不经模型惰性加载
- 根因：S90 的「入口留指针」针对模型按需读取的 references，不适用于机器消费模板；detector 未区分
- 风险：若误按 S90 G1 处理会产生 69 条伪缺陷与无意义入口膨胀
- 改法：登记豁免 E1（机器消费面）；补强 1 处——入口保留 `template-catalog.sh list --json` 一行指针，使模板可被发现
- 复验命令：`grep -n 'template-catalog' skills/task-planner/SKILL.md`
- 回滚：不适用

---

### S64-01

- 级别：P2
- 状态：仍存在
- 证据锚：`skills/verification-gate/SKILL.md:40`
- 取证命令：`sed -n '38,42p' skills/verification-gate/SKILL.md`
- 原始结果：`- 验证命令：可运行的 bash 命令（如 \`bash scripts/check-x.sh <plan>\`）…<!-- 示例占位 -->`
- 根因：示例使用 `check-x.sh` 占位符，虽带注释，仍可能被下游直接抄用
- 风险：低——被误抄为真实门命令时产生 127 失败
- 改法：改为 `<skill>/scripts/<门脚本>.sh <plan-dir>` 或指向真实 `../task-planner/scripts/check-complete.sh`
- 复验命令：`grep -n 'check-x.sh' skills/verification-gate/SKILL.md` 应无输出
- 回滚：`git restore skills/verification-gate/SKILL.md`

---

### S90-02

- 级别：P2
- 状态：仍存在（部分豁免）
- 证据锚：`skills/task-planner/SKILL.md` 28 处散落「→ 详见 references/…」
- 取证命令：`bash skills/task-planner/scripts/check-lazy-refs.sh --root . | tail -1`
- 原始结果：`106 pass / 28 fail`；28 条均为同行缺 `触发：` token（详见 S90-01，P1 已卡）
- 根因：指针以「详见」散落正文，无统一路由表
- 风险：与 S90-01 同源；本卡仅记录「模板类 69 条应豁免」的判定，避免误报
- 改法：见 S90-01（合并为路由表）；豁免 69 条 templates
- 复验命令：同 S90-01
- 回滚：不适用

---

### S86-01

- 级别：P2
- 状态：仍存在
- 证据锚：`sem-review.md` REV-COM-03（11/11 无可复制报告模板）；`sem-plan.md` PLAN-08（7 技能缺最小骨架，仅 template-kit 部分满足）
- 取证命令：`grep -n '## 输出合约' skills/task-planner/review-library/*/SKILL.md; ls skills/plan-template-advisor/references 2>&1`
- 原始结果：11 个 review 技能有输出合约（APPROVED/CHANGES_REQUESTED + P0/P1/P2 行格式）但无示例成品；plan-template-advisor 无 references 目录
- 根因：S86 只要求「判定/输出」，未给「最小可复制骨架 + 填写说明」
- 风险：不同执行体输出格式漂移，审查结果难以机读汇总
- 改法：新增共享模板 `skills/task-planner/references/review-report-template.md`（≤60 行：结论行/维度表/问题清单行格式/证据索引），11 个 review 技能入口各加一行路由指针；plan 族在各自 references 补 5-10 行骨架
- 复验命令：`test -f skills/task-planner/references/review-report-template.md && grep -c 'review-report-template' skills/task-planner/review-library/*/SKILL.md` 11/11
- 回滚：删除模板 + `git restore` 入口

---

### S88-01

- 级别：P2
- 状态：仍存在（候选已抽样核实）
- 证据锚：`sem-discipline.md` DISC-05（task-discipline 45 候选，抽样 12 条区分判例锚/可删注记）；`sem-plan.md` PLAN-07；`sem-review.md` REV-AR-02（`alignment-review/SKILL.md:44` N1-paren-date）
- 取证命令：`sed -n '44p' skills/task-planner/review-library/alignment-review/SKILL.md`
- 原始结果：`（用户 2026-09-30 原话,闸门级纪律）` 等日期/会话注记；纪律族 45 条中抽样显示多数为「判例锚」（保留理由，可去日期）
- 根因：变更注记与判例证据混写，日期/会话 ID 无执行价值
- 风险：噪声累积；按旧日期误判「当前结论」
- 改法：保留判例理由、剥离日期/会话/任务 ID；纯历史注记删除；逐文件 diff（禁全局 sed）
- 复验命令：重跑 detect_drift `content_purity.candidate_count` 下降；`git log -S` 可回溯
- 回滚：逐文件 `git restore`

---

### S76-01

- 级别：P2（detector 标 P1；主进程复核降级：已有 tmp+rename 原子替换，无损坏风险，仅并发丢更新）
- 状态：仍存在
- 证据锚：`skills/task-planner/scripts/register-hooks-cj.ts:78-104`；`drift/task-planner.json` `parallel_safety.issues[0]={type:state_rmw_no_lock,file:scripts/register-hooks-cj.ts,severity:P1}`
- 取证命令：`grep -n "readFileSync\|renameSync\|writeFileSync" skills/task-planner/scripts/register-hooks-cj.ts`
- 原始结果：读 settings → 修改 hooks → 写 tmp → rename（原子替换已实现，见 :99-104 注释）；无 lockfile/O_EXCL，两个进程并发时后写覆盖前写
- 根因：读-改-写窗口未加互斥（原子替换只防半写，不防丢更新）
- 风险：并发注册/卸载 hooks 时一条变更丢失；非配置文件损坏
- 改法：在 read 前获取 `settings.local.json.lock`（`openSync(path,'wx')`，失败重试 N 次后报错退出），rename 后 unlink；或写后重新读取比对 `hooks` 期望集，不一致则重试一次
- 复验命令：两个并发进程各注册不同 hook，结束后 `jq '.hooks'` 两条都在；或跑 `selftest-verify-hooks.sh`
- 回滚：`git restore skills/task-planner/scripts/register-hooks-cj.ts`

---


