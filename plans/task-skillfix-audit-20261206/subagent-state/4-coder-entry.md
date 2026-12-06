status: done
acceptance:
  1. `wc -c skills/task-planner/SKILL.md` = 19482B（≤19500B，S87 20000B 硬门 PASS，余量 518B）。
  2. S90 孤儿清零：`critical-rules-part01.md`…`critical-rules-part08.md` 8 个文件名 stem 全部在 SKILL.md 正文出现（逐个实测 True×8）。
  3. `python3 /tmp/rescan.py`：violations=1，仅 S92 `templates/task_plan.md`（55573B，已登记 N/A 豁免=init 机器消费面）；S87/S90 violations=0。
  4. 落点体积：`references/plan-workflow-details.md` 3397B、`references/plan-workflow-part02.md` 29574B，均 <30000B。
  5. `bash -n skills/task-planner/scripts/*.sh` rc=0；`python3 -m py_compile skills/task-planner/scripts/planctl.py` PASS；`python3 skills/task-planner/scripts/spec-contract.py check` 4/4 一致 rc=0（未动 SPEC-INLINE 区段）。
  6. 三要素指针完整：F3/H2/I2 外迁块在入口均留「路径+简介+触发谓词」；细则原文分别落 `references/critical-rules-part08.md`（既有 Rule 132 全文，未改）、`references/plan-workflow-details.md` §python-json-exec、`references/plan-workflow-part02.md` §inbound-instruction-screen。
files:
  - `skills/task-planner/SKILL.md` +24/-19（S87/S88/S89/S90/S93/S94 全部入口改动）
  - `skills/task-planner/references/plan-workflow-details.md` +9/-2（索引头修订 + §python-json-exec 承载 L66 原文）
  - `skills/task-planner/references/plan-workflow-part02.md` +13/-0（§inbound-instruction-screen 承载 L71-72 原文）
  - worktree commit `9a3c908b`（父 `bd74ad1a`），worktree `git status` 干净。
evidence:
  - 修复清单逐项：①删 5 处变更痕迹注释（L95/L96×3/L130），主句与 B 批八卷句保留；②补 S87 预算摘要行+Standard 87 路由行；③H2 987B→300B、I2 1159B→约 600B、F3 364B→220B 并补触发谓词；④L117 跨技能脚本补 `../sync-cleanup/scripts/`，L106 补技能根限定，L57/L58/L74/L132-134 补 `references/`/`scripts/` 前缀；⑤References 表 part01-08 逐卷 8 行，含 `${TASK_PLANNER_ROOT}` 路径与 Rule 编号触发；⑥L11 P0 改四组三联；⑦删 L112 同义行。
  - 字节轨迹：基线 20757B → 19703B（逐卷表展开后）→ 19482B（I2/索引行表述压缩后）。
  - `git diff --numstat` 与 `git log -2 --oneline` 已复核；SPEC-INLINE 区段未触碰，sha=8d88ec 未变。
checkpoint: /mnt/data/dev/task-planner-skill/plans/task-skillfix-audit-20261206/subagent-state/4-coder-entry.md
findings_written:
  - 入口预算余量仅 518B（相对 19500B 目标）；后续任何追加条款须先压缩表述或继续外迁，否则将破目标线。
  - `plan-workflow-details.md` 现为「索引 + §python-json-exec 单源细节」混合形态，文件头已同步修订；完整 recipe 仍在 `plan-workflow-part04.md` 同节，两处不冲突。
  - 未迁 CHANGELOG.md：变更记录由 git commit `9a3c908b` 承载，正文零日期痕迹（S88 要求），无遗留变更痕迹注释。
blockers: none
confidence: high
残余风险（3 条）：①入口余量 518B，后续条款追加空间有限；②I2 入口只留步骤名+Rule 号，「逐字引文+--confirm-user」等操作细节需按需读 part02（已在触发谓词中给出路径）；③主仓 plans/ 存在协调者侧的既有未提交变更，本批未触碰，仅在指定绝对路径新增本 checkpoint 文件。
