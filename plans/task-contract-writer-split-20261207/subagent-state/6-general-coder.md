status: done
acceptance: CR-r1 修复清单 7 项（B-1/M-1/M-2/m-1/m-2/m-4/n-2/n-3）全部落地并实跑回归：selftest-contract-writer-split 13/13 PASS、selftest-planctl 22/22、selftest-format-contract 6/6、selftest-template-json 39/0、spec-contract sync+check 5/5（1957B≤2000B）、py_compile 3 py OK；明确不修项（m-3/m-5/B-2）未触碰。
files: skills/task-planner/scripts/selftest-planctl.py (+5/-1 B-1 夹具迁移) ; skills/task-planner/scripts/lib/planctl_entry_check.py (+54/-19 M-1 tier 分支+WARN、M-2 fullmatch、m-1 结构化 good 注释、m-2 注释更正) ; skills/task-planner/spec/format-contracts.json (+7/-7 executor pattern 排纯空白 + 7 条 data 契约 entry_check.good) ; skills/task-planner/scripts/selftest-contract-writer-split.sh (+55/-1 check() 失败保留 stderr(n-3) + CW-09..CW-13 五断言) ; skills/task-planner/lib/install-stub.sh (+4/-4 n-2 头注释「加载期固定格式契约」→「加载期格式契约」，含 sync 刷新区块) ; skills/task-planner/SKILL.md（sync 幂等刷新，sha 5b7f36 未变） ; skills/task-planner/references/format-contracts-full.md（sync 幂等，内容未变）
evidence: |
  py_compile: `python3 -m py_compile spec-contract.py lib/planctl_entry_check.py selftest-planctl.py` → PYCOMPILE_OK；`bash -n selftest-contract-writer-split.sh` → BASHN_OK
  sync+check: `python3 spec-contract.py sync --root skills/task-planner` → sha=5b7f36；`check` → rc=0「5/5 一致」+「瘦身面 PASS（区块 1957B ≤ 2000B）」
  selftest-contract-writer-split: `bash ...` → Total: 13 PASS=13 FAIL=0（CW-01..CW-08 既有 + CW-09 advisory duration=2h rc=0 且 stderr 含 WARN、CW-10 executor=' ' rc=1、CW-11 id='S3\n' rc=1、CW-12 set executor='-' rc=1、CW-13 add findings rc=0 且 stderr 无入口校验）
  selftest-format-contract: → Total: 6 PASS=6 FAIL=0（FC-01 断言 5/5 命中）
  selftest-planctl: → TOTAL 22 PASS 22 FAIL 0（B-1 修前 21/22 的因果已由 CR 基线对照确证，修后与基线一致）
  selftest-template-json: → PASS=39 FAIL=0
  JSON 自洽: 7 条 writer=data 契约 entry_check 全带结构化 good（脚本逐一打印 True）
checkpoint: /mnt/data/dev/task-planner-skill/plans/task-contract-writer-split-20261207/subagent-state/6-general-coder.md
findings_written: /mnt/data/dev/task-planner-skill/plans/task-contract-writer-split-20261207/subagent-state/6-general-coder.md
blockers: none（清单外项按主进程裁决未动：m-3 三契约 writer 口径、m-5 计划面 VC3 文案、B-2 spec-contract render/sync/check 主体；本批未触碰 spec-contract.py 代码行，仅 sync 幂等重写产物）
confidence: HIGH

## 修改明细（逐条对齐 CR-r1）

- **B-1** `selftest-planctl.py:414-419`：`case_new_semantic_sections_roundtrip` 夹具 `duration "10m"→"10min"`、`granularity "file"→"1f/30l/10min"`（同 selftest-template-json.sh 口径），What/Why 注记含 CR-r1 B-1。修后 22/22。
- **M-1** `lib/planctl_entry_check.py`：`check_entry` 读 `contract["tier"]`——advisory 不匹配时 `build_warn_line()` 打单行 `[planctl] WARN 入口校验提示（不阻断）: …` 后放行入库；hard 保持 `build_reject_line()` rc1。新增 `WARN_PREFIX`/`_mismatch_detail()`/`build_warn_line()`（reject/warn 共用同一主体模板，防文案漂移）。
- **M-2** `check_entry` 的 `re.search` → `re.fullmatch`（整串匹配）；`format-contracts.json` executor pattern → `^(?!\s*$)(?!\s*-\s*$).+`（排纯空白）；selftest 新增 CW-10（executor=" " rc=1）与 CW-11（id="S3\n" rc=1）负例。
- **m-1** `format-contracts.json` 7 条 data 契约 entry_check 补结构化 `good`（S1 / code-assistant(haiku-1) / 1f/60l/10min / G1 / bash scripts/check-x.sh 且 rc=0 / 10min / bash scripts/check-x.sh）；`_field_sample` 原已优先 `ec.good`，现为主路径，文本解析仅兜底（docstring 同步）。
- **m-2** `planctl_entry_check.py` 模块 docstring 约束 4 与 `_warn_once_missing` docstring 更正：部署位含 spec/（install-stub rsync 未排除 spec/），缺源=安装损坏，保留放行仅兼容未重装旧部署。
- **m-4** selftest 新增 CW-12（`set executor='-'` rc=1，set 通道同口径）与 CW-13（`add findings` rc=0 且 stderr 无「入口校验」，无契约分节零变化）。
- **n-2** `lib/install-stub.sh:80` 头注释「加载期固定格式契约」→「加载期格式契约」；spec-contract.py 的 sync 头注释源字符串（scripts/spec-contract.py:236）本已为该文案，重跑 sync 后两产物一致且幂等（sha 5b7f36 不变）。
- **n-3** selftest `check()` 由 `eval "$1" 2>/dev/null` 改为 `out=$(eval "$1" 2>&1)`，FAIL 分支回放 `cmd:` 与逐行 `out:` 诊断（禁静默吞）。

## 运行现场（首次 CW-09 红的自纠记录）

首次运行 CW-09 FAIL：WARN_PREFIX 原文案「入口校验提示（不阻断）」不含字面 `WARN`，selftest 断言 `grep -qF WARN` 不命中（adv.err 247B，内容可见）。按 M-1「stderr 单行 WARN」语义将前缀定稿为 `[planctl] WARN 入口校验提示（不阻断）: `，重跑 13/13 全 PASS；断言未放宽，是文案对齐。
