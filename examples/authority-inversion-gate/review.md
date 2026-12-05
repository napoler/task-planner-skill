# 权威倒置封堵机制：产出实物与 C1-C8 审查清单

> 2026-12-06 · 任务 task-authority-inversion-gate-20261206 · worktree f239（基点 master 39ddeb0e）
> §2.5 产出示例实物纪律：本目录=可审查实物（条款/门/selftest/判例回放/登记条目），C1-C8 全部实跑留真输出。
> 逐字源锚：plans/task-authority-inversion-gate-20261206/user-session-log.md #1/#2；条款文本=plan-state output_examples OE-1（attest 锁定）。

## 1. 机制面（做了什么）

| 组件 | 位置 | 形态 |
|---|---|---|
| Rule 80.14 权威倒置封堵条款 | skills/task-planner/references/critical-rules-part03.md:36 | 830 字符逐字（OE-1） |
| 机制门 | skills/task-planner/scripts/check-authority-inversion.sh | 174 行纯 bash；uslog 铆钉条目 ×交付面取代宣告 ×.authority-log.jsonl 对账；enforce/warn/off 三档 env-only |
| selftest | skills/task-planner/scripts/selftest-authority-inversion.sh | AI-CLAUSE×6+AI-BEHAV×7=13 断言（正控制=沙箱真 authorityctl supersede 链） |
| 终验接线 | skills/task-planner/scripts/lib/cc-main-gates.sh:1598-1632 | SESSION-LOG GATE 后插入，L0 跳过+warn 默认+enforce 阻断 |
| authority 登记 | authority/auth-forbidden.jsonl AUTH-20261206-001 | 引文=uslog #2 引用块逐字，--confirm-user，CHECK PASS |

## 1b. 通用性三问（§2.6 判据）

1. **换项目成立吗**：机制零业务域写死（gate 代码无小说/剧集/「说到」字样；域细节只在 selftest fixture 判例数据）✅
2. **互认吗**：复用 80.10/80.13 supersede/revoke 通道与 .authority-log.jsonl 审计（CR C-1 修复后对账可达 canonical 通道），无第二套口径 ✅
三问③部署位形态实测=C8 ✅（install.sh+verify.sh 41/0）

## 2. C1-C8 审查命令与实测（全部实跑）

| # | 命令（RT=仓库根） | 预期 | 实测输出（摘要） |
|---|---|---|---|
| C1 | `grep -nF "80.14 **权威倒置封堵" skills/task-planner/references/critical-rules-part03.md` | 命中 | `36:80.14 **权威倒置封堵…` 命中行 36；`grep -c 意图转译不豁免`=1 |
| C1b | `grep -c "意图转译不豁免" …part03.md` | ≥1 | 1 |
| C2 | `bash skills/task-planner/scripts/selftest-authority-inversion.sh` | 全 PASS | `summary: 13 pass / 0 fail (PASS=13 FAIL=0)` |
| C3 | 判例回放负控制（fixture：uslog 铆钉条目+交付面取代宣告，无审计） | FAIL | `[auth-inversion] FAIL: 检出权威倒置宣告（交付面 findings.md:1）…唯一合法出口…` rc=3（evidence/VC-3.out 全文） |
| C4 | 正控制：沙箱真 authorityctl（add×2→supersede）+门走默认对账路径 | PASS | `[auth-inversion] OK 对账放行（…authority 登记条目在案且存在 supersede/revoke 动作…）` rc=0（evidence/VC-4.out，v3 判定式） |
| C5 | `--tier off`（同 fixture 无审计） | 静默 SKIP | rc=0 无输出（evidence/VC-4.out C5 段） |
| C6 | `python3 skills/authority-ledger/scripts/authorityctl.py check` | rc=0 | `CHECK PASS: 5 entries, all files <= 65536 bytes` |
| C7 | `bash skills/task-planner/scripts/check-complete.sh <本计划>/task_plan.md` | 输出含 `[auth-inversion] OK PASS (tier=warn)` | 实测在链上出现（cc15 轮）；CR-GATE 为当时唯一剩余拦点。C7 判据=该行在链上真实出现，非自宣告（CR I-4 纠偏） |
| C8 | `install.sh --no-backup` + `TASK_PLANNER_ROOT=~/.zcode/skills/task-planner bash skills/task-planner/install.sh…/lib/verify.sh` | 0 fail | install verified；`[verify] summary: 41 pass / 0 fail` |

**PASS 标准**：C1-C8 全部符合；C3 必须 FAIL（负控制），C4/C5/C6/C7/C8 PASS。

## 3. 已知边界（FMEA 登记面）

- **CR 修复轮（2026-12-06）**：C-1 合法出口不可达（审计对账认 #N 但 authorityctl 真实行无 #N；部署态 REPO_ROOT 解析错位）→ 对账 v2=「审计含 supersede/revoke 动作 ∧ 分片存在本计划 uslog 来源登记」+ 默认对账路径改 plan_dir 推导；I-1 正控制改真 authorityctl 沙箱链；I-2 接线 fail-open 补 FAILOPEN 留痕；I-3 排除面收窄（条款/权威倒置/封堵/判例→机制 token+判例回放精确短语）。
- v1 判定式=窄宣告短语+审计对账：措辞变体漏报=FMEA-2 遗留（条款文本面兜底）；扫描面不含 task_plan.md（R/锚面在 uslog 侧保护）=设计取舍登记；排除面残余吞真阳性风险已收窄登记。
- run-selftests runner 只解析大写 `PASS=N FAIL=N` token：selftest 末行已补双形态汇总（13 pass/0 fail (PASS=13 FAIL=0)）。
- 部署 canonical 指向工作树：本次 C8 由 worktree 源部署，合并后须从主仓重部署纠偏（已列入 S10）。
- SL-05（selftest-session-log）存量 FAIL：Rule 130→131 重编号波及 SKILL.md 纪元窗，非本任务改动面（登记不修）。

## 3b. 泛化判例（换域回放）

换域 fixture 已由 selftest AI-BEHAV-06/07 覆盖（无 uslog/无交付面 SKIP）；换域判例数据示意（判例=数据非机制）：
> uslog 铆钉：「正文每章必须固定字数区间」；宣告：「指南 §5.2 已取代了该硬性要求，现已满足」→ 门 enforce 档 rc=3，唯一合法出口=用户显式裁决或 supersede --confirm-user。
