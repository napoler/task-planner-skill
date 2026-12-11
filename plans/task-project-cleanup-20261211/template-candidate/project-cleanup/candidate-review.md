# project-cleanup 候选实物审查记录（Rule 34.4/34.8/34.10）

> 候选目录：`<plan-dir>/template-candidate/project-cleanup/`
> 候选文件：`project-cleanup.template.json`（JSON 权威源）、`project-cleanup-type.md`（MD 教学视图）、`research-record.md`（调研依据）、本文件。
> 权威示例（审查既有 research 模板用）：`examples/json-template-upgrade/review.md`（已向用户展示；该文件的 C1–C3 本轮实跑通过，其 C4–C8 为权威文档留存的 2026-11-25 实测输出，非本轮）。
> 本候选的 C1–C8 见本文第 2 节，全部为本轮 worktree 实跑，与上句对象不同，不得混读。

## 1. 候选设计摘要

- `template_type`: `project-cleanup`，中文名「项目清理」，standard 档，derived(parent/base=`../task_plan.md`, `spec_version=2`)。
- summary 首句含连续短语「清理临时文件」，scenarios 6 条、features 仅领域词，保障 `template-catalog.sh recommend` 可发现且不稀释区分度。
- 核心合约 C1–C5：盘点复用 `sweep-report.json` category token + 项目侧 `.cleanup-registry.tsv`；保留判据四问；四态处置（删除永不自动）；from→to 回滚登记（Path/DeletionDate）；验证门复用既有门，不新造脚本。
- 与 `sync-cleanup` 分工：本模板=规划层，sync-cleanup=执行引擎；只消费 `--dry-run`，禁 `--execute`。

## 2. C1–C8 对新候选的实跑记录

| # | 命令 | 预期 | 本轮实测 |
|---|------|------|----------|
| C1 | `python3 -m json.tool project-cleanup.template.json` | exit 0 | **PASS**：`C1 PASS: candidate JSON valid` |
| C2 | MD 机读头 `template_type` vs JSON `meta.template_type` | 同值 | **PASS**：两者均为 `project-cleanup` |
| C3 | `template-catalog.sh list --json --scope all` 过滤 `type=project-cleanup` | `source=json` 且 `preferred=true` | **PASS**：`source=json, preferred=True, file=project-cleanup.template.json, tier=standard`（另有 legacy 教学视图 preferred=false） |
| C4 | `TASK_PLAN_TIER=standard TASK_TEMPLATE_TYPE=project-cleanup bash init-session.sh` | 路由到 JSON；plan-state.json 含 template_ref/doc/checks，无 template_body | **PASS**：`Template routing: JSON 权威模板 <- json/project-cleanup.template.json`；checks=22；`has template_body: False` |
| C5 | `planctl.py set --section template_checks --id KN-知识源已确认 --field checked --value true` + render + grep 命中 | 渲染视图出现勾选行 | **PASS**：`133:- [x] KN-知识源已确认` |
| C6 | 只手改 MD 勾态后跑 `check-state-consistency.sh <plan-dir>` | **FAIL**（负控制） | **FAIL（负控制达成，rc=1）**：`[state-mismatch] S-3 check KN-知识源已确认: JSON checked=1 但 task_plan.md 勾态=[ ]` |
| C7 | `planctl.py render` 回正后重跑同门 | PASS | **PASS**：rc=0（仅 S0/B6/B8/B9/B12 无对应勾选行的既有 warn） |
| C8 | `check-template-type.sh <plan-dir>/task_plan.md` | exit 0 | **PASS**：rc=0，`[template-gate] OK: template_type=project-cleanup` |

**PASS 标准达成**：C6 负控制 FAIL，其余 7 条 PASS。C1–C8 全部实跑于本轮 worktree，未冒充权威文档的 2026-11-25 实测。

## 3. G1–G4 门禁状态

- G1（结构 lint / check-template-principles.sh）：**已跑**；发现并修复「候选 pretty-print JSON 使门按紧凑单行正则解析失败」的形态问题；生产位改为紧凑 JSON 后 `fail=1 warn=0`，与基线完全一致（唯一 FAIL=base 存量缺示例段），**零新增 FAIL**。
- G2（init/render 冒烟）：**已跑**，与 C4/C5 同批，无 `{{}}` 残留。
- G3（独立审查，Rule 34.5 双闸门 + 调研充分性）：待派发全新独立 critic/agent-quality-auditor；结论行 `[candidate-audit] PASS/FAIL` 将记入本文件第 5 节。
- G4（canonical 专属：登记 + 计数 + selftest FAIL 集差分）：动工前基线已落 `plans/task-project-cleanup-20261211/baseline/`（全量 `120 PASS=91 FAIL=29` 存量红）；候选期在 worktree 预跑，授权后再定稿。
- VC-6 发现性实测：`template-catalog.sh list --scope all --recommend '清理临时文件' --json` 首位为 `project-cleanup`，**PASS**。

## 4. 已知残余风险（Rule 109 终审 W 项，不阻断）

1. VC-8 是 denylist 守卫而非沙箱；任意解释器（`python3 -c`）或未列入包装器不在保证范围。后续方向=Phase 顶层命令 allowlist，不属本次范围。
2. wrapper flag 元数表（`sudo -u root git`/`nice -n 10 git`）、`bash -c 'echo x; git clean -fd'` 复合串、行内兜底正则对 `git diff clean.md` 的潜在误伤——在候选期 C1–C8 前尽量消除；若保留须在本节登记。
3. `PROJECT_ROOT` 用 `git rev-parse --show-toplevel`，相对 `to` 以 `$ROOT` 锚定，绝对 `to` 分支处理；子脚本 trace 通过 `BASH_XTRACEFD`/`2>>commands.log` 合并。
4. `35/46` 计数为存量漂移（selftest-template-sense.sh:186 字面锁死），本次不改，仅披露。
5. **JSON 形态约束（本轮实证）**：`check-template-principles.sh` 按紧凑单行 JSON 做正则解析；候选目录的 pretty-print JSON 仅供人读审查，落生产位必须是 `json.dumps(..., separators=(',', ':'))` 紧凑形态，二者须语义等价（同 review.md 既有口径）。pretty 版直接落库会新增 5 条 FAIL，已修复。
6. **Rule 34.4「≤100 行」口径差异**：本候选 MD 约 202 行；邻近 variant 最高 279 行且无脚本强制该上限。按存量口径不重构，登记披露。

## 5. G3 独立审查结论

`[candidate-audit] PASS`

证据摘要（全新独立 critic，两轮增量复审）：
- 查重闸门 PASS：既有 35 JSON / 31 variant / 既有 template_type / sync-cleanup 无 cleanup 类重复；规划层模板与执行引擎分工成立。
- 调研充分性 PASS：8 源实际抓取、URL/标题/引文/日期可解析；通道 3 次 404 与 SERP junk 池如实记录；`[unverified-reference]` 项如实标注。
- 治理合规 PASS：meta 六项齐备、scenarios=6、features 领域词、lineage spec_version=2+pruned 27 条、三强制锚未被 pruned 掩蔽、MD/JSON 同值、示例段 8 fenced 且无禁用词、checklist id 唯一。
- C1–C8 实证 PASS：本轮 worktree 实跑，C6 负控制 rc=1；checks=22 = 21 builtin + 1 KN 已对账；未把历史实测冒充本轮。
- 阻断项闭环：首轮 2 HIGH（vc-check.py 不存在 / 仓库相对路径不可移植）+ 悬空临时指针均修复；增量轮 VC-1a no-op 假阳性改为逐项成员判定并经逻辑实测闭合。
- 门控复核：`check-template-principles.sh` fail=1（仅 base 存量）、候选零新增 FAIL；`check-template-type.sh` rc=0；`--recommend '清理临时文件'` 首位命中；生产 MD/紧凑 JSON 与候选一致且语义等价。

残留（非阻断，登记）：①VC-1a 的 `grep -Fq -- "$p"` 为子串匹配，路径前缀关系下可误命中，可选加固为行锚定 `| $p |`，本轮不改；②JSON `sec-research-local.rows=[]` 而 MD 有 5 行教学示例，属预存双源不对称；③≤100 行口径差异见 §4 第 6 条。
