# review-library 11 技能语义合规审计（只读）

- 审计时间：2026-11-29
- 审计范围：`skills/task-planner/review-library/{alignment-review,code-quality-review,content-quality-review,data-quality-review,documentation-review,general-review,image-review,release-review,security-review,test-quality-review,ui-quality-review}/SKILL.md`（11 个，均无 `references/` 目录）
- 标准来源（已 Read）：`/home/terry/.zcode/skills/skill-fix/SKILL.md`、`references/standard-87-entry-budget.md`、`standard-88-content-purity.md`、`standard-89-prohibition-lists.md`、`standard-90-lazy-pointers.md`、`standard-91-qc-alignment-gate.md`、`standard-92-subdoc-budget.md`、`references/audit-workflow-details.md`
- 机器结果（已 Read）：`plans/task-skill-compliance-audit-20261129/drift/review-*.json`（11 份）
- 约束：只读审计；未修改 `skills/**` 与任何部署位；仅写本文件。

## 0. 取证摘要

| 技能 | bytes | S87>10K | [M]/[A] | S88候选 | S89三联 | S90 unrouted | S92 over | Rule120指针文本 |
|---|---:|:---:|:---:|---:|:---:|:---:|:---:|---|
| alignment-review | 14302 | YES | 23/10 | 1(N1-paren-date L44) | 无 | [] | [] | `task-planner/references/skill-step-baseline.md` (L124) |
| code-quality-review | 8801 | no | 19/7 | 0 | 无 | [] | [] | 同上 (L90) |
| content-quality-review | 9419 | no | 19/8 | 0 | 无 | [] | [] | 同上 (L99) |
| data-quality-review | 7512 | no | 16/5 | 0 | 无 | [] | [] | 同上 (L81) |
| documentation-review | 7289 | no | 15/4 | 0 | 无 | [] | [] | 同上 (L76) |
| general-review | 8620 | no | 19/8 | 0 | 无 | [] | [] | 同上 (L93) |
| image-review | 10580 | YES | 17/10 | 0 | 无 | [] | [] | 同上 (L107) |
| release-review | 8416 | no | 15/6 | 0 | 无 | [] | [] | 同上 (L84) |
| security-review | 8691 | no | 18/7 | 0 | 无 | [] | [] | 同上 (L88) |
| test-quality-review | 10460 | YES | 18/10 | 0 | 无 | [] | [] | 同上 (L101) |
| ui-quality-review | 9887 | no | 21/9 | 0 | 无 | [] | [] | 同上 (L106) |

证据命令：
```bash
wc -c skills/task-planner/review-library/*/SKILL.md
python3 - <<'PY'  # 汇总 drift/review-*.json 字段
... entry_budget/content_purity/prohibition_scan/lazy_pointers/subdoc_budget/drift_issues ...
PY
grep -rn "为何错\|正确替代\|禁止项" skills/task-planner/review-library/*/SKILL.md  # 无命中
```

## 1. Rule120 指针可达性（S90/G1，实测）

### 结论：**部署位断链（11/11）**；源码位按“字面路径”亦不可达，但相对正确目标存在。

**实测证据 A — 指针字面文本（源码与部署一致）**
```bash
$ grep -n "skill-step-baseline" /home/terry/.zcode/skills/alignment-review/SKILL.md
124:<!-- 细则见 task-planner/references/skill-step-baseline.md（Rule 120 共享 SOP；不要在本文件重复五步全文） -->
$ grep -n "skill-step-baseline" skills/task-planner/review-library/alignment-review/SKILL.md
124:<!-- 细则见 task-planner/references/skill-step-baseline.md（Rule 120 共享 SOP；不要在本文件重复五步全文） -->
```

**实测证据 B — 目标文件实际存在位置**
```bash
$ find /home/terry/.zcode/skills -name 'skill-step-baseline.md'
/home/terry/.zcode/skills/task-planner/references/skill-step-baseline.md
$ find /mnt/data/dev/task-planner-skill -name 'skill-step-baseline.md'
/mnt/data/dev/task-planner-skill/skills/task-planner/references/skill-step-baseline.md
```

**实测证据 C — 从部署技能目录解析字面路径（11/11 MISSING）**
```bash
$ python3 - <<'PY'
import os
for s in ['alignment-review','code-quality-review','content-quality-review','data-quality-review','documentation-review','general-review','image-review','release-review','security-review','test-quality-review','ui-quality-review']:
    base=f'/home/terry/.zcode/skills/{s}'
    p=os.path.normpath(os.path.join(base,'task-planner/references/skill-step-baseline.md'))
    print(s, 'EXISTS' if os.path.exists(p) else 'MISSING', '->', p)
PY
alignment-review MISSING -> /home/terry/.zcode/skills/alignment-review/task-planner/references/skill-step-baseline.md
... (11/11 同型 MISSING)
```

**实测证据 D — 从源码 review-library 目录解析**
```bash
# 字面路径：MISSING
/mnt/data/dev/task-planner-skill/skills/task-planner/review-library/alignment-review/task-planner/references/skill-step-baseline.md
# 源码实际正确相对路径应为 ../../references/skill-step-baseline.md -> EXISTS
/mnt/data/dev/task-planner-skill/skills/task-planner/references/skill-step-baseline.md
```

**实测证据 E — 部署位不存在同级 task-planner review-library 兄弟**
```bash
$ ls /home/terry/.zcode/skills/alignment-review/
SKILL.md
# 无 references/，无 task-planner/；部署位 task-planner 是独立 skill dir：/home/terry/.zcode/skills/task-planner/
```

**判定**：Rule120 共享 SOP 指针在部署形态下不可达（G1 断链）。原因是指针写成 `task-planner/references/skill-step-baseline.md`，该路径既不相对 review skill 目录成立，也不相对源码 review-library 目录成立；源码正确相对路径应为 `../../references/skill-step-baseline.md`，部署位正确相对路径应为 `../task-planner/references/skill-step-baseline.md`。同一字面路径无法同时满足源码树与部署扁平树——需要部署感知改法。

## 2. 每技能缺陷矩阵

| 技能 | P0 | P1 | P2 | 合计 | 主要缺陷ID |
|---|---:|---:|---:|---:|---|
| alignment-review | 2 | 3 | 1 | 6 | REV-AR-01..06 |
| code-quality-review | 1 | 2 | 1 | 4 | REV-CQ-01..04 |
| content-quality-review | 1 | 2 | 1 | 4 | REV-CT-01..04 |
| data-quality-review | 1 | 2 | 1 | 4 | REV-DQ-01..04 |
| documentation-review | 1 | 2 | 1 | 4 | REV-DOC-01..04 |
| general-review | 1 | 2 | 1 | 4 | REV-GR-01..04 |
| image-review | 2 | 3 | 1 | 6 | REV-IR-01..06 |
| release-review | 1 | 2 | 1 | 4 | REV-RR-01..04 |
| security-review | 1 | 2 | 1 | 4 | REV-SR-01..04 |
| test-quality-review | 2 | 3 | 1 | 6 | REV-TR-01..06 |
| ui-quality-review | 1 | 2 | 1 | 4 | REV-UR-01..04 |

合计：14 P0 / 25 P1 / 11 P2 = 50 条缺陷卡（含按技能实例化的共性缺陷；共性根因在卡内标注“共性模式”）。

## 3. 缺陷卡

> 字段固定：级别 / 状态 / 证据锚 / 取证命令 / 原始结果 / 根因 / 风险 / 改法 / 复验命令 / 回滚。只报不改。

### REV-COM-01（共性，实例化到 11 技能）
- 级别：P0
- 状态：OPEN
- 证据锚：`skills/task-planner/review-library/*/SKILL.md` Rule120 尾注；部署位 `/home/terry/.zcode/skills/<skill>/SKILL.md` 同行；目标存在 `/home/terry/.zcode/skills/task-planner/references/skill-step-baseline.md`、`skills/task-planner/references/skill-step-baseline.md`。
- 取证命令：
  ```bash
  grep -n "skill-step-baseline" /home/terry/.zcode/skills/<skill>/SKILL.md
  python3 -c "import os; base='/home/terry/.zcode/skills/<skill>'; p=os.path.normpath(os.path.join(base,'task-planner/references/skill-step-baseline.md')); print(p, os.path.exists(p))"
  find /home/terry/.zcode/skills -name skill-step-baseline.md
  ```
- 原始结果：部署位 11/11 解析为 `/home/terry/.zcode/skills/<skill>/task-planner/references/skill-step-baseline.md` 且 MISSING；真实目标为 `/home/terry/.zcode/skills/task-planner/references/skill-step-baseline.md`（EXISTS）。源码字面路径同样不指向 `skills/task-planner/references/skill-step-baseline.md`，源码正确相对路径应为 `../../references/skill-step-baseline.md`。
- 根因：Rule120 共享 SOP 指针使用了单一字面相对路径 `task-planner/references/skill-step-baseline.md`，未覆盖两种布局：源码在 `skills/task-planner/review-library/<skill>/`，部署在 `~/.zcode/skills/<skill>/`（扁平同级，且无 task-planner 子目录）。S90 要求拆出/引用文件在加载后可见面可达；该指针在部署形态不可达。
- 风险：审查型技能在部署位执行时，Rule120 五步基线不可按指针加载，导致提交边界质检门名存实亡；模型可能跳过“读输入实物/产出回读/四族对齐/验证实跑/收口登记”中的关键步骤，形成无证据 APPROVED 或漏检。
- 改法：
  - P0（推荐，部署感知双路径）：在 11 个 SKILL.md Rule120 块替换指针为“源码/部署双可达”写法，并保留一句可执行摘要，避免纯指针。
    ```md
    ## 交付前必要步骤（P0，Rule 120）
    本技能为审查型（kind=review），提交边界前必须执行五步：1)读输入实物 2)产出回读 3)四族对齐核查 4)验证实跑 5)收口登记。任一缺失不得标 APPROVED/COMPLETE。
    <!-- 细则（按加载形态择一可达路径；读不到则 STOP 并报告断链）：
         - 源码(review-library): ../../references/skill-step-baseline.md
         - 部署(~/.zcode/skills/<skill>/): ../task-planner/references/skill-step-baseline.md
         - 绝对回退: ~/.zcode/skills/task-planner/references/skill-step-baseline.md
         Rule 120 共享 SOP；不要在本文件重复五步全文 -->
    ```
  - P1（结构化备选）：新增 `skills/task-planner/review-library/references/skill-step-baseline.pointer.md` 或安装时复制共享 SOP 到部署位公共可达位置，并由 `install.sh/smart-merge-back.sh` 校验；需改部署链路，属授权后实施。
  - P1（不推荐单独使用）：仅改为 `../../references/skill-step-baseline.md` 可修源码，但部署位仍断。
- 复验命令：
  ```bash
  # 源码
  for s in skills/task-planner/review-library/*/SKILL.md; do d=$(dirname "$s"); grep -q "../../references/skill-step-baseline.md" "$s" && test -e "$d/../../references/skill-step-baseline.md" && echo OK:$s; done
  # 部署
  for s in /home/terry/.zcode/skills/*/SKILL.md; do d=$(dirname "$s"); grep -q "skill-step-baseline.md" "$s" && python3 - <<PY
import os,sys
base='$d'
for rel in ['../task-planner/references/skill-step-baseline.md','task-planner/references/skill-step-baseline.md']:
    p=os.path.normpath(os.path.join(base,rel))
    if os.path.exists(p):
        print('OK',base,p); break
else:
    print('BROKEN',base)
PY
  done
  ```
- 回滚：`git restore -- skills/task-planner/review-library/*/SKILL.md`（仅源码）；部署位回滚按部署备份恢复对应 `SKILL.md`。

### REV-COM-02（共性，实例化到 11 技能）
- 级别：P1
- 状态：OPEN
- 证据锚：11 个 `SKILL.md` 全文检索无 `为何错`/`正确替代` 三联表；各文件均有“禁止/不受理/不得/P0”散落禁令（见第0节矩阵 ban_lines）。
- 取证命令：
  ```bash
  grep -rn "为何错\|正确替代\|禁止项" skills/task-planner/review-library/*/SKILL.md
  python3 - <<'PY'  # 统计 [M]/[A]、禁止词、triad
  ...
  PY
  ```
- 原始结果：`grep` 无命中；脚本显示 11/11 `triad_table=False`。示例：`alignment-review/SKILL.md:89`“目测检查不受理”、`:90`“禁止混入完成表述”；`image-review/SKILL.md:81`“禁未查看即下结论”；`test-quality-review/SKILL.md:39`“禁止静默跳过”；`security-review/SKILL.md:26` 硬编码密钥=P0。
- 根因：审查技能有正面清单与零散禁令，但未按 S89 将高危审查面整理为“禁止项/为何错/正确替代”三联；机械 `prohibition_scan.candidates` 为空不代表 S89 合规（智能层需判三联）。
- 风险：高危误审行为（无证据 APPROVED、放行 P0、伪造 file:line、审查未完标 APPROVED）缺少就近、可执行替代路径，小模型/子代理易在边界外自创行为。
- 改法：P1，在每个技能 `## 证据要求` 或 `## 输出合约` 前新增“高危禁止项（S89）”三列表，至少覆盖四类审查高危面。
  ```md
  ## 高危禁止项（S89，审查类）
  | 禁止项 | 为何错 | 正确替代 |
  |---|---|---|
  | 无证据给出 APPROVED/通过结论 | 结论不可复核，等同虚构审查通过 | 仅当清单全过且 P0/P1=0，并附逐维度命令/Read/file:line 证据摘要后才给 APPROVED |
  | 放行 P0/P1 或将其降级为“建议”而不阻断 | 把阻断缺陷带入交付，违反输出合约 | P0/P1 任一命中即 CHANGES_REQUESTED；降级需用户显式裁决并登记豁免证据 |
  | 伪造 file:line、命令输出、截图/日志证据 | 伪证污染审计链，后续修复基于假事实 | 只引用本次实际 Read/执行得到的证据；无法取证则标“未验证”并阻断结论 |
  | 审查未完成（未读实物/未跑关键判定）即标 APPROVED | 未覆盖维度可能包含阻断缺陷 | 按 Rule120 五步执行；未完成项写入问题清单并返回 CHANGES_REQUESTED/BLOCKED |
  ```
- 复验命令：
  ```bash
  grep -n "为何错" skills/task-planner/review-library/*/SKILL.md
  grep -n "正确替代" skills/task-planner/review-library/*/SKILL.md
  grep -n "无证据给出 APPROVED" skills/task-planner/review-library/*/SKILL.md
  ```
- 回滚：`git restore -- skills/task-planner/review-library/*/SKILL.md`。

### REV-COM-03（共性，实例化到 11 技能）
- 级别：P1
- 状态：OPEN
- 证据锚：各技能有 `## 输出合约`，但无可复制报告模板/示例骨架；`template_like=True` 仅因正文出现“模板/示例”词，不代表提供可直接落盘模板（抽样：`general-review/SKILL.md:74-82`、`test-quality-review/SKILL.md:82-91`、`alignment-review/SKILL.md:105-114`）。
- 取证命令：
  ```bash
  for f in skills/task-planner/review-library/*/SKILL.md; do grep -n "报告模板\|模板骨架\|示例报告\|## 审查报告" "$f" | head; done
  ```
- 原始结果：11/11 无“报告模板/模板骨架/示例报告”标题命中；仅有输出合约文字。
- 根因：S86 要求高频交付物提供最小可复制模板；审查技能输出格式写了规则，但未给可直接粘贴的报告骨架，执行者需自行拼装。
- 风险：报告字段漂移（缺审查对象清单、缺证据摘要、缺逐条 P0/P1/P2、结论位置不固定），影响机械解析与复核。
- 改法：P1，在每个技能末尾或 `输出合约`后追加最小报告模板骨架。
  ```md
  ## 审查报告模板（S86 最小骨架）
  ```markdown
  # <skill-name> 审查报告
  结论：APPROVED | CHANGES_REQUESTED
  审查对象：
  - <absolute-path> — <一句话>
  证据摘要：
  - <维度>：<命令/Read> -> <关键输出>
  问题清单：
  - [P0|P1|P2] <file:line> — <问题> — <建议修法>
  未验证项：
  - <项> — <原因> — <阻断/不阻断>
  ```
  ```
- 复验命令：
  ```bash
  grep -n "审查报告模板" skills/task-planner/review-library/*/SKILL.md
  ```
- 回滚：`git restore -- skills/task-planner/review-library/*/SKILL.md`。

### REV-COM-04（共性，实例化到 11 技能）
- 级别：P2
- 状态：OPEN
- 证据锚：11 份 drift JSON `entry_budget.wiring_missing` 均含 `frontmatter references / routing: standard-87-entry-budget.md`、`entry routing: Standard 87`、`entry summary: 10000-byte hard budget`；`drift_issues` 含 `config_not_externalized`（因无 @config.json，属机制性噪音，需人工判定）。
- 取证命令：
  ```bash
  python3 - <<'PY'
  import json,glob,os
  for p in glob.glob('plans/task-skill-compliance-audit-20261129/drift/review-*.json'):
      d=json.load(open(p)); print(os.path.basename(p), d['entry_budget']['over_budget'], d['entry_budget']['wiring_missing'], d['drift_issues'])
  PY
  ```
- 原始结果：11/11 wiring_missing 三项齐全；over_budget 仅 alignment/image/test-quality 为 true；`config_not_externalized` 11/11 出现。
- 根因：review-library 技能未接入 skill-fix 的 S87 wiring 约定（frontmatter references + 入口路由 + 10K 摘要）。其中 8 个未超预算但也缺 wiring；`config_not_externalized` 对无 config 轻技能可能是误报/不适用。
- 风险：P2。缺少统一预算路由会让后续维护者忽略 S87/S92 门控；但不直接阻断当前审查功能。`config_not_externalized` 若盲修会引入无意义 config。
- 改法：P2，分层处理。对 3 个超限文件先做 S87 瘦身（见各自卡）；对 8 个未超限文件，仅在确认 skill-fix S87 适用于 review-library 后补最小 wiring 行；`config_not_externalized` 标为“未验证/不适用候选”，除非该技能实际需要外置阈值，否则不加空 config。
- 复验命令：
  ```bash
  bun scripts/detect_drift.ts <skill-dir> --output /tmp/drift.json  # 需在 skill-fix 环境运行
  jq '.entry_budget.wiring_missing,.drift_issues' /tmp/drift.json
  ```
- 回滚：`git restore -- skills/task-planner/review-library/*/SKILL.md`。

### REV-AR-01（alignment-review, S87）
- 级别：P0
- 状态：OPEN
- 证据锚：`skills/task-planner/review-library/alignment-review/SKILL.md`（14302B, 125行）；`drift/review-alignment-review.json:entry_budget.over_budget=true`。
- 取证命令：
  ```bash
  wc -c skills/task-planner/review-library/alignment-review/SKILL.md
  jq '.entry_budget' plans/task-skill-compliance-audit-20261129/drift/review-alignment-review.json
  ```
- 原始结果：`14302` bytes > 10000；`wiring_missing` 三项；section sizes: 触发条件1089B/写入前校验闸门3341B/审查清单5402B/证据要求852B/变更记录输出656B/输出合约1171B/交付前必要步骤877B。
- 根因：入口承载了完整闸门流程、十维清单、变更记录格式与输出合约；未按 S87 三层加载拆分。
- 风险：审查技能被加载时一次性注入 14K+，挤占上下文；小模型易丢失后半段约束（证据/输出合约）。
- 改法：P0，瘦身映射（目标：入口 ≤10K，保留判定流程+输出合约+P0摘要+Rule120指针）。
  | 迁出内容 | 目标 references | 入口保留 |
  |---|---|---|
  | 写入前校验闸门五步详细展开（3341B） | `references/write-gate.md` | 5行摘要：扫描五维→标记→确认→整理→变更记录；触发=任何既有文档写入前 |
  | 审查清单十维度逐项展开（5402B，可拆为“核心6+扩展4”） | `references/checklist.md` | 保留维度名+P0判据+“详见 references/checklist.md；触发=执行审查清单时” |
  | 变更记录输出表（656B） | 并入 `references/write-gate.md` | 1行：三要素（范围/冲突处理/当前状态） |
  | 机械示例 grep 命令长样例 | `references/checklist.md` | 每维度保留一句可执行判据 |
  入口必须保留：触发条件、P0闸门摘要、结论二值/级别定义/证据要求摘要、Rule120块、报告模板骨架。
- 复验命令：
  ```bash
  wc -c skills/task-planner/review-library/alignment-review/SKILL.md
  test -f skills/task-planner/review-library/alignment-review/references/checklist.md
  test -f skills/task-planner/review-library/alignment-review/references/write-gate.md
  grep -n "references/checklist.md" skills/task-planner/review-library/alignment-review/SKILL.md
  ```
- 回滚：`git restore -- skills/task-planner/review-library/alignment-review/`。

### REV-AR-02（alignment-review, S88）
- 级别：P1
- 状态：OPEN
- 证据锚：`alignment-review/SKILL.md:44`；`drift/review-alignment-review.json:content_purity.candidates[0]`。
- 取证命令：
  ```bash
  sed -n '40,48p' skills/task-planner/review-library/alignment-review/SKILL.md
  jq '.content_purity' plans/task-skill-compliance-audit-20261129/drift/review-alignment-review.json
  ```
- 原始结果：`**未经一致性校验，不直接追加新内容。**（用户 2026-09-30 原话,闸门级纪律）`；候选 `N1-paren-date`。
- 根因：日期标注混入运行时规则正文，触发 S88 N1；虽有行为价值，但日期应下沉 commit/记忆。
- 风险：S88 噪音；后续机械审计反复命中；日期无执行价值。
- 改法：P1，保留行为语义删日期：`**未经一致性校验，不直接追加新内容。**（闸门级纪律）`
- 复验命令：`grep -n "2026-09-30" skills/task-planner/review-library/alignment-review/SKILL.md`（期望无输出）
- 回滚：`git restore -- skills/task-planner/review-library/alignment-review/SKILL.md`。

### REV-AR-03（alignment-review, S91）
- 级别：P1
- 状态：OPEN
- 证据锚：`alignment-review/SKILL.md:87-93,105-114` 有证据要求/输出合约，但缺显式“提交边界质检门”三要素表述；Rule120 指针断链（REV-COM-01）。
- 取证命令：
  ```bash
  sed -n '87,114p' skills/task-planner/review-library/alignment-review/SKILL.md
  ```
- 原始结果：有“证据要求/输出合约/二值结论/P0-P2”，但未显式声明“提交/上报 APPROVED 前必须满足触发点+判据+失败处置”；关键门依赖断链 Rule120。
- 根因：S91 Q1 质检门被外置到 Rule120，但外置指针不可达；入口未保留最小可执行摘要。
- 风险：执行者在部署位看不到 Rule120，可能直接输出 APPROVED。
- 改法：P1，在 Rule120 块内加入三要素摘要（见 REV-COM-01 替换草稿）并加失败处置：`证据缺失/未实测/有P0P1 -> CHANGES_REQUESTED，不得 APPROVED`。
- 复验命令：`grep -n "不得 APPROVED\|CHANGES_REQUESTED" skills/task-planner/review-library/alignment-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/alignment-review/SKILL.md`。

### REV-AR-04（alignment-review, S82）
- 级别：P1
- 状态：OPEN
- 证据锚：`alignment-review/SKILL.md:46-86` 清单项含 [M]/[A] 与部分命令，但多个 [A] 项缺“验证失败处置/证据形态”；如 L47-52、L63-72、L80-85 为判定类无明确命令。
- 取证命令：
  ```bash
  sed -n '46,86p' skills/task-planner/review-library/alignment-review/SKILL.md
  ```
- 原始结果：23 个 [M]、10 个 [A]；[A] 项多为“判定…”但未给最低证据形态或失败分支。
- 根因：S82 要求每步有验证手段与可靠性判据；判定项当前依赖执行者自由发挥。
- 风险：不同执行者对“漂移/互斥/可豁免”判定不一致，报告不可复核。
- 改法：P1，为每个 [A] 项补“证据最小形态 + FAIL处置”行，例如：`证据：列出 file:line+差异原文；FAIL：判 P1 并给修法`。
- 复验命令：`rg -n "FAIL|失败处置|证据最小形态" skills/task-planner/review-library/alignment-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/alignment-review/SKILL.md`。

### REV-AR-05（alignment-review, S86）
- 级别：P1
- 状态：OPEN（共性实例）
- 证据锚：`alignment-review/SKILL.md:105-114`。
- 取证命令：`grep -n "报告模板" skills/task-planner/review-library/alignment-review/SKILL.md`
- 原始结果：无模板骨架。
- 根因/风险/改法/复验/回滚：同 REV-COM-03，模板标题用 `alignment-review 审查报告`。

### REV-AR-06（alignment-review, S89）
- 级别：P2
- 状态：OPEN
- 证据锚：`alignment-review/SKILL.md:89-90` 已有“目测检查不受理/禁止混入完成表述”，但非三联表。
- 取证命令：`sed -n '87,93p' skills/task-planner/review-library/alignment-review/SKILL.md`
- 原始结果：存在禁令，但缺“为何错/正确替代”结构化列。
- 根因：从散落禁令到 S89 三联的结构化升级未完成。
- 风险：执行者看到“禁止”但缺替代动作时易停摆或自行发明流程。
- 改法：P2，将现有禁令并入 REV-COM-02 三联表，不重复散落多处。
- 复验命令：`grep -n "目测检查" skills/task-planner/review-library/alignment-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/alignment-review/SKILL.md`。

### REV-IR-01（image-review, S87）
- 级别：P0
- 状态：OPEN
- 证据锚：`image-review/SKILL.md` 10580B；`drift/review-image-review.json` over_budget true；sections 触发951B/机械SOP757B/审查清单5214B/证据969B/输出1028B/Rule120 877B。
- 取证命令：
  ```bash
  wc -c skills/task-planner/review-library/image-review/SKILL.md
  jq '.entry_budget' plans/task-skill-compliance-audit-20261129/drift/review-image-review.json
  ```
- 原始结果：10580B > 10000B。
- 根因：清单10维+机械SOP+证据/输出合约全在入口。
- 风险：图片审查加载成本高；证据要求长文可能被截断。
- 改法：P0 瘦身映射。
  | 迁出 | 目标 | 入口保留 |
  |---|---|---|
  | 审查清单 10 维详细项（5214B） | `references/checklist.md` | 维度表+P0触发条件+指针 |
  | 机械 SOP 详细命令（757B） | `references/mechanical-sop.md` | 6步一行摘要 |
  | 证据要求长段（969B） | `references/evidence.md` | “未查看即无效；附图片路径+查看方式”两行摘要 |
- 复验命令：`wc -c skills/task-planner/review-library/image-review/SKILL.md && find skills/task-planner/review-library/image-review/references -maxdepth 1 -type f`
- 回滚：`git restore -- skills/task-planner/review-library/image-review/`。

### REV-IR-02（image-review, S90/S91 via Rule120）
- 级别：P0
- 状态：OPEN
- 证据锚：`image-review/SKILL.md:107`；REV-COM-01 实测。
- 取证命令：同 REV-COM-01。
- 原始结果：部署位断链 11/11，含 image-review。
- 根因：同 REV-COM-01。
- 风险：图片审查未读 Rule120 时易出现“未看图下结论/无证据 APPROVED”。
- 改法：同 REV-COM-01；额外在入口保留“未查看图片=结论无效”P0摘要。
- 复验命令：同 REV-COM-01。
- 回滚：同 REV-COM-01。

### REV-IR-03（image-review, S89）
- 级别：P1
- 状态：OPEN
- 证据锚：`image-review/SKILL.md:81-83` 有强禁令但无三联；`triad_table=False`。
- 取证命令：`sed -n '79,86p' skills/task-planner/review-library/image-review/SKILL.md`
- 原始结果：“禁未查看即下结论/未查看即无效/未验证禁止混入完成表述”；无“为何错/正确替代”表。
- 根因：同 REV-COM-02。
- 风险：图片审查高危面（未看图、伪造截图证据、P0伪迹放行）需要明确替代动作。
- 改法：同 REV-COM-02，补 image 专属禁令：未看图即结论/伪造截图来源/忽略生成伪迹P0。
- 复验命令：`grep -n "为何错" skills/task-planner/review-library/image-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/image-review/SKILL.md`。

### REV-IR-04（image-review, S82）
- 级别：P1
- 状态：OPEN
- 证据锚：`image-review/SKILL.md:30-78`，[A] 项较多（10项）且多为目视判定。
- 取证命令：`sed -n '30,78p' skills/task-planner/review-library/image-review/SKILL.md`
- 原始结果：存在“放大100%目视/构图判定/可读性判定”等主观项，但未定义最低证据（截图路径、查看工具、放大倍率、失败处置）。
- 根因：S82 对主观判定缺少“可复核证据形态”约束。
- 风险：审查结论不可复现。
- 改法：P1，为 [A] 项增加“证据最小形态：截图/Read记录+观察结论；FAIL处置：CHANGES_REQUESTED + 重拍/重生成建议”。
- 复验命令：`rg -n "证据最小形态|FAIL处置" skills/task-planner/review-library/image-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/image-review/SKILL.md`。

### REV-IR-05（image-review, S86）
- 级别：P1
- 状态：OPEN
- 证据锚：`image-review/SKILL.md:87-97` 无模板。
- 取证命令：`grep -n "报告模板" skills/task-planner/review-library/image-review/SKILL.md`
- 原始结果：无命中。
- 根因/风险/改法：同 REV-COM-03，模板需包含“图片文件路径+查看方式+截图证据”。
- 复验命令：`grep -n "查看方式" skills/task-planner/review-library/image-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/image-review/SKILL.md`。

### REV-IR-06（image-review, S91）
- 级别：P1
- 状态：OPEN
- 证据锚：`image-review/SKILL.md:87-97` 输出合约有二值，但缺提交前质检门三要素显式摘要。
- 取证命令：`sed -n '87,107p' skills/task-planner/review-library/image-review/SKILL.md`
- 原始结果：有 APPROVED/CHANGES_REQUESTED、P0-P2，但未写“未实测/未看图/无证据=不得APPROVED”的门控失败处置摘要。
- 根因：依赖 Rule120 外置，且 Rule120 指针断链。
- 改法：P1，在输出合约前加 Q1 三要素：触发=提交审查结论前；判据=所有P0/P1已判定且每条有证据；失败处置=CHANGES_REQUESTED+未验证项。
- 复验命令：`grep -n "不得 APPROVED\|未实测" skills/task-planner/review-library/image-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/image-review/SKILL.md`。

### REV-TR-01（test-quality-review, S87）
- 级别：P0
- 状态：OPEN
- 证据锚：`test-quality-review/SKILL.md` 10460B；drift over_budget true；审查清单6379B。
- 取证命令：`wc -c skills/task-planner/review-library/test-quality-review/SKILL.md`
- 原始结果：10460B > 10000B。
- 根因：14维测试清单全部内联。
- 风险：审查上下文膨胀，关键“恒真断言/flaky/回归防护”P0规则可能被淹没。
- 改法：P0 瘦身映射。
  | 迁出 | 目标 | 入口保留 |
  |---|---|---|
  | 审查清单14维（6379B） | `references/checklist.md` | 14维名称+P0判据+指针 |
  | [A] 判定思路长列表 | `references/checklist.md` | 仅保留判定结论要求 |
  | 证据/输出合约详细重复 | 合并为摘要 | 保留二值、P0定义、证据三选一 |
- 复验命令：`wc -c skills/task-planner/review-library/test-quality-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/test-quality-review/`。

### REV-TR-02（test-quality-review, S90/S91 via Rule120）
- 级别：P0
- 状态：OPEN
- 证据锚：`test-quality-review/SKILL.md:101`；REV-COM-01。
- 取证命令：同 REV-COM-01。
- 原始结果：部署位断链。
- 根因：同 REV-COM-01。
- 风险：测试审查可能跳过“读实物/复跑关键判定”直接 APPROVED。
- 改法：同 REV-COM-01，入口补“无实跑证据不得APPROVED”。
- 复验命令：同 REV-COM-01。
- 回滚：同 REV-COM-01。

### REV-TR-03（test-quality-review, S89）
- 级别：P1
- 状态：OPEN
- 证据锚：`test-quality-review/SKILL.md:39` “禁止静默跳过”；`:77` “禁止混入完成表述”；无三联表。
- 取证命令：`sed -n '35,45p;75,81p' skills/task-planner/review-library/test-quality-review/SKILL.md`
- 原始结果：有禁令但非 S89 三联。
- 根因：同 REV-COM-02。
- 风险：测试审查高危面：恒真断言放行、flaky 忽略、伪造测试输出、未跑套件即 APPROVED。
- 改法：同 REV-COM-02，补测试专属三联。
- 复验命令：`grep -n "为何错" skills/task-planner/review-library/test-quality-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/test-quality-review/SKILL.md`。

### REV-TR-04（test-quality-review, S82）
- 级别：P1
- 状态：OPEN
- 证据锚：`test-quality-review/SKILL.md:19-74`，[A]=10，部分判定无最低证据形态。
- 取证命令：`sed -n '19,74p' skills/task-planner/review-library/test-quality-review/SKILL.md`
- 原始结果：如“断言充分性判定/缺口必要性判定/命名达意判定/回归性质判定”缺统一 FAIL 处置与证据格式。
- 根因：S82 验证手段对判定类步骤不够机械。
- 风险：测试质量审查结论难复核。
- 改法：P1，为 [A] 项补“证据=命令/读文件+观察；FAIL=登记P1/P2+修法”。
- 复验命令：`rg -n "FAIL处置|证据最小形态" skills/task-planner/review-library/test-quality-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/test-quality-review/SKILL.md`。

### REV-TR-05（test-quality-review, S86）
- 级别：P1
- 状态：OPEN
- 证据锚：`test-quality-review/SKILL.md:82-91`。
- 取证命令：`grep -n "报告模板" skills/task-planner/review-library/test-quality-review/SKILL.md`
- 原始结果：无命中。
- 根因/风险/改法：同 REV-COM-03，模板应含“执行命令+关键输出+失败归因”。
- 复验命令：`grep -n "报告模板" skills/task-planner/review-library/test-quality-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/test-quality-review/SKILL.md`。

### REV-TR-06（test-quality-review, S91）
- 级别：P1
- 状态：OPEN
- 证据锚：`test-quality-review/SKILL.md:82-91`。
- 取证命令：`sed -n '82,101p' skills/task-planner/review-library/test-quality-review/SKILL.md`
- 原始结果：有二值结论与P0定义，但无“未实跑测试/无输出证据不得APPROVED”显式门控。
- 根因：外置 Rule120 断链；入口摘要不足。
- 改法：P1，补 Q1 门控摘要。
- 复验命令：`grep -n "不得 APPROVED" skills/task-planner/review-library/test-quality-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/test-quality-review/SKILL.md`。

### REV-CQ-01（code-quality-review, S90/S91 via Rule120）
- 级别：P0
- 状态：OPEN
- 证据锚：`code-quality-review/SKILL.md:90`；REV-COM-01。
- 取证命令：同 REV-COM-01。
- 原始结果：部署位断链。
- 根因：同 REV-COM-01。
- 风险：代码审查可能在缺 Rule120 门控下给出 APPROVED。
- 改法：同 REV-COM-01。
- 复验命令：同 REV-COM-01。
- 回滚：同 REV-COM-01。

### REV-CQ-02（code-quality-review, S89）
- 级别：P1
- 状态：OPEN
- 证据锚：`code-quality-review/SKILL.md:66,74-76`；`triad_table=False`。
- 取证命令：`sed -n '64,78p' skills/task-planner/review-library/code-quality-review/SKILL.md`
- 原始结果：有“禁止混入完成表述/无证据不受理”禁令，无三联。
- 根因：同 REV-COM-02。
- 风险：代码审查高危面（无证据通过、放行P0、伪造file:line、未跑测试即通过）缺替代路径。
- 改法：同 REV-COM-02，补代码审查专属禁令。
- 复验命令：`grep -n "为何错" skills/task-planner/review-library/code-quality-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/code-quality-review/SKILL.md`。

### REV-CQ-03（code-quality-review, S82/S91）
- 级别：P1
- 状态：OPEN
- 证据锚：`code-quality-review/SKILL.md:19-63` [A]=7；`:72-78` 输出合约无门控失败处置摘要。
- 取证命令：`sed -n '19,78p' skills/task-planner/review-library/code-quality-review/SKILL.md`
- 原始结果：[A] 判定项缺统一证据最小形态/FAIL处置；Rule120外置断链。
- 根因：S82/S91入口摘要不足。
- 风险：判定不一致、无证据通过。
- 改法：P1，给 [A] 项加证据/FAIL处置；在 Rule120 块加“未验证不得APPROVED”。
- 复验命令：`rg -n "FAIL处置|不得 APPROVED" skills/task-planner/review-library/code-quality-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/code-quality-review/SKILL.md`。

### REV-CQ-04（code-quality-review, S86）
- 级别：P2
- 状态：OPEN
- 证据锚：`code-quality-review/SKILL.md:72-77`。
- 取证命令：`grep -n "报告模板" skills/task-planner/review-library/code-quality-review/SKILL.md`
- 原始结果：无模板。
- 根因/风险/改法：同 REV-COM-03。
- 复验命令/回滚：同 REV-COM-03。

### REV-CT-01（content-quality-review, S90/S91）
- 级别：P0
- 状态：OPEN
- 证据锚：`content-quality-review/SKILL.md:99`；REV-COM-01。
- 取证命令：同 REV-COM-01。原始结果：部署位断链。根因：同 REV-COM-01。风险：内容审查无证据通过。改法：同 REV-COM-01。复验/回滚：同 REV-COM-01。

### REV-CT-02（content-quality-review, S89）
- 级别：P1
- 状态：OPEN
- 证据锚：`content-quality-review/SKILL.md:34,76,84`。
- 取证命令：`sed -n '31,40p;74,86p' skills/task-planner/review-library/content-quality-review/SKILL.md`
- 原始结果：有“事实错误属P0/禁止混入完成表述/无证据不受理”，无三联。
- 根因：同 REV-COM-02。
- 风险：高危面：未核事实即APPROVED、放行抄袭/P0、伪造引用证据。
- 改法：同 REV-COM-02，补内容专属三联。
- 复验命令：`grep -n "为何错" skills/task-planner/review-library/content-quality-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/content-quality-review/SKILL.md`。

### REV-CT-03（content-quality-review, S82/S91）
- 级别：P1
- 状态：OPEN
- 证据锚：`content-quality-review/SKILL.md:21-29,31-73,82-86`。
- 取证命令：`sed -n '21,86p' skills/task-planner/review-library/content-quality-review/SKILL.md`
- 原始结果：有机械SOP但 [A] 判定项缺统一FAIL处置；Rule120断链。
- 根因：S82/S91 摘要不足。
- 风险：主观判定不可复核。
- 改法：P1，A项补证据最小形态；Rule120块补不得APPROVED门控。
- 复验命令：`rg -n "FAIL处置|不得 APPROVED" skills/task-planner/review-library/content-quality-review/SKILL.md`
- 回滚：`git restore -- skills/task-planner/review-library/content-quality-review/SKILL.md`。

### REV-CT-04（content-quality-review, S86）
- 级别：P2
- 状态：OPEN
- 证据锚：`content-quality-review/SKILL.md:82-86`。取证：`grep -n "报告模板" ...` 原始：无。改法：同 REV-COM-03。复验/回滚：同 REV-COM-03。

### REV-DQ-01（data-quality-review, S90/S91）
- 级别：P0；状态：OPEN；证据锚：`data-quality-review/SKILL.md:81`；取证/原始/根因/风险/改法/复验/回滚同 REV-COM-01。

### REV-DQ-02（data-quality-review, S89）
- 级别：P1；状态：OPEN；证据锚：`data-quality-review/SKILL.md:58,64-66`；取证 `sed -n '56,68p' ...`；原始：禁令散落无三联；根因同REV-COM-02；风险：数据审查高危面（未核实即通过、放行PII/P0、伪造抽样证据）；改法同REV-COM-02；复验 `grep -n "为何错" ...`；回滚 `git restore -- skills/task-planner/review-library/data-quality-review/SKILL.md`。

### REV-DQ-03（data-quality-review, S82/S91）
- 级别：P1；状态：OPEN；证据锚：`data-quality-review/SKILL.md:22-55,64-68`；取证 `sed -n '22,68p' ...`；原始：[A]=5判定项缺FAIL处置；Rule120断链；改法：A项补证据/FAIL，Rule120加门控；复验 `rg -n "FAIL处置|不得 APPROVED" ...`；回滚同上。

### REV-DQ-04（data-quality-review, S86）
- 级别：P2；状态：OPEN；证据锚：`data-quality-review/SKILL.md:64-68`；取证 `grep -n "报告模板" ...`；原始无；改法同REV-COM-03；复验/回滚同上。

### REV-DOC-01（documentation-review, S90/S91）
- 级别：P0；状态：OPEN；证据锚：`documentation-review/SKILL.md:76`；同 REV-COM-01。

### REV-DOC-02（documentation-review, S89）
- 级别：P1；状态：OPEN；证据锚：`documentation-review/SKILL.md:53,59-61`；取证 `sed -n '51,63p' ...`；原始：无三联；风险：未实测命令即通过、放行失效链接/P0、伪造复现证据；改法同REV-COM-02；复验/回滚同标准。

### REV-DOC-03（documentation-review, S82/S91）
- 级别：P1；状态：OPEN；证据锚：`documentation-review/SKILL.md:22-50,59-63`；取证 `sed -n '22,63p' ...`；原始：[A]=4 缺FAIL处置；改法：补证据最小形态+门控；复验 `rg -n "FAIL处置|不得 APPROVED" ...`。

### REV-DOC-04（documentation-review, S86）
- 级别：P2；状态：OPEN；证据锚：`documentation-review/SKILL.md:59-63`；无报告模板；同REV-COM-03。

### REV-GR-01（general-review, S90/S91）
- 级别：P0；状态：OPEN；证据锚：`general-review/SKILL.md:93`；同 REV-COM-01。

### REV-GR-02（general-review, S89）
- 级别：P1；状态：OPEN；证据锚：`general-review/SKILL.md:69,75-79`；取证 `sed -n '67,80p' ...`；无三联；风险：通用兜底审查最易无证据APPROVED；改法同REV-COM-02。

### REV-GR-03（general-review, S82/S91）
- 级别：P1；状态：OPEN；证据锚：`general-review/SKILL.md:20-67,75-80`；[A]=8 缺统一FAIL处置；Rule120断链；改法：补证据/FAIL+门控。

### REV-GR-04（general-review, S86）
- 级别：P2；状态：OPEN；证据锚：`general-review/SKILL.md:75-80`；无模板；同REV-COM-03。

### REV-RR-01（release-review, S90/S91）
- 级别：P0；状态：OPEN；证据锚：`release-review/SKILL.md:84`；同 REV-COM-01。

### REV-RR-02（release-review, S89）
- 级别：P1；状态：OPEN；证据锚：`release-review/SKILL.md:59,64-69`；取证 `sed -n '57,71p' ...`；无三联；风险：放行无回滚预案/P0、伪造演练证据、未验证备份即APPROVED；改法同REV-COM-02 加发布专属禁令。

### REV-RR-03（release-review, S82/S91）
- 级别：P1；状态：OPEN；证据锚：`release-review/SKILL.md:21-56,64-71`；[A]=6；缺FAIL处置；改法：A项补证据最小形态，门控明确“回滚预案缺失=P0不得APPROVED”。

### REV-RR-04（release-review, S86）
- 级别：P2；状态：OPEN；证据锚：`release-review/SKILL.md:64-71`；无模板；同REV-COM-03。

### REV-SR-01（security-review, S90/S91）
- 级别：P0；状态：OPEN；证据锚：`security-review/SKILL.md:88`；同 REV-COM-01。

### REV-SR-02（security-review, S89）
- 级别：P1；状态：OPEN；证据锚：`security-review/SKILL.md:22,26,40,64-75`；取证 `sed -n '20,45p;64,75p' ...`；原始：有P0判定但无三联；风险：放行注入/密钥泄漏、伪造扫描证据、未验证即APPROVED（安全域后果最高）；改法同REV-COM-02 加安全专属禁令。

### REV-SR-03（security-review, S82/S91）
- 级别：P1；状态：OPEN；证据锚：`security-review/SKILL.md:21-62,70-75`；[A]=7；缺统一FAIL处置；改法：补证据/FAIL+门控。

### REV-SR-04（security-review, S86）
- 级别：P2；状态：OPEN；证据锚：`security-review/SKILL.md:70-75`；无模板；同REV-COM-03。

### REV-UR-01（ui-quality-review, S90/S91）
- 级别：P0；状态：OPEN；证据锚：`ui-quality-review/SKILL.md:106`；同 REV-COM-01。

### REV-UR-02（ui-quality-review, S89）
- 级别：P1；状态：OPEN；证据锚：`ui-quality-review/SKILL.md:81-82,87-93`；取证 `sed -n '79,93p' ...`；无三联；风险：未实测即APPROVED、放行P0可用性缺陷、伪造截图证据；改法同REV-COM-02 加UI专属禁令。

### REV-UR-03（ui-quality-review, S82/S91）
- 级别：P1；状态：OPEN；证据锚：`ui-quality-review/SKILL.md:31-79,87-93`；[A]=9；主观目视项缺证据最小形态；改法：补截图/录屏/观察记录+FAIL处置。

### REV-UR-04（ui-quality-review, S86）
- 级别：P2；状态：OPEN；证据锚：`ui-quality-review/SKILL.md:87-93`；无模板；同REV-COM-03，模板含断点/截图/浏览器日志。

## 4. S82/S86/S88/S91 抽样结论

- **S87**：3/11 超限（alignment 14302、image 10580、test-quality 10460）。其余 8/11 未超限但全部缺 S87 wiring（P2）。
- **S90**：11/11 无 `references/`，入口 Rule120 指针为跨技能共享 SOP；字面路径在部署位 11/11 断链（P0）。
- **S89**：11/11 无“禁止项/为何错/正确替代”三联表；均有散落禁令，需结构化升级（P1）。
- **S91**：11/11 有二值结论与 P0-P2 级别，但提交边界质检门依赖断链 Rule120，入口缺“未验证不得 APPROVED”三要素摘要（P1）。
- **S82**：11/11 有 [M]/[A] 标记与部分命令，但 [A] 判定项普遍缺统一证据最小形态/FAIL处置（P1）。
- **S86**：11/11 无可复制审查报告模板骨架（P1/P2，按影响计为P1共性）。
- **S88**：11/11 有尾注追踪；alignment-review 另有 N1 日期候选（P1）；其余 10 个未见 N1-N6 机械候选。**未验证**：未对全部尾注做 git blame 历史必要性审计（只读范围内未扩展）。

## 5. 总结

- Rule120 指针可达性：**断链（部署位 11/11）**，证据见 §1。
- 最大阻断：S87 超限 3 个 + Rule120 部署断链 11 个。
- 建议修复顺序：先 REV-COM-01（Rule120可达）→ REV-COM-02（S89三联）→ REV-AR/IR/TR S87瘦身 → REV-COM-03 模板 → S82 A项证据化 → S87 wiring 收尾。
