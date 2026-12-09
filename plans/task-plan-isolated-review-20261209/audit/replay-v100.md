审查对象：`/mnt/data/dev/task-planner-skill/plans/archive/task-v100-review-library/task_plan.md` 第 20–26 行、第 166–180 行。

① 无用户原话可引；自称终态=line 24 Goal。10 个 SKILL.md、RL selftest、三处部署位的核对都能对应到终态、各有损失，尚可；但「review-library/ 子目录」（line 24）与「Rule 42.2 检测链三级扩为四级」（line 24）答不出去掉后非必要的损失，顶层 skill 本身就能被既有链路消费。
② 同类既有物是顶层 `skills/*-review/` 加 install.sh/verify.sh 单链路；本方案改为二级目录并配套专属 RL 自测（line 24、line 170「无需 ZCode 原生发现」），结果已证不可持续：该目录今日不存在，11 个 review skill 平铺（ls 实测）。替代形态=平铺 `skills/<name>/`，零新增层、零专属验证。
③ 更简方案：平铺 + 复用既有安装/验证链路、不改 Rule 42.2；line 177 仅以 silent 单方面定了位置，未把该方案列入比较即排除。自选项长期代价：42.2 派发链与技能发现形成两套口径，line 182 要求模板/摘要行另改。
④ 无原话可对照：多做=改共享派发链（line 179「纯增量插入④层」）、push GitHub（line 181 自引 09-30 持久指令但无原文）；手段当目标=以「各 40-70 行」（line 24）与目录归属作验收，而非「10 个场景可被命中」。
⑤ 最早失败信号=为非同构技能类开安装/身份分支；line 24 验证只有「全量 selftest 0 FAIL + 三部署位 IDENTICAL」，抓不到「两套口径/装不进既有链」，事实已应验（目录被回滚）。

[IMPORTANT] line 24 `skills/task-planner/review-library/` — 二级位置需专属链路且最终被消除，11 个 review skill 现平铺于 skills/ — 改为平铺 `skills/<name>/`，走既有 install/verify。
[IMPORTANT] line 24 「Rule 42.2 检测链由三级扩为四级」 — 用户未要求的派发层扩张，与既有技能发现形成两套口径 — 以既有 Skill 发现消费，不动 42.2。
[IMPORTANT] line 177 「silent: 兜底池位置=task-planner 内置 review-library/」 — 平铺方案未并列评估即定案 — 补记替代方案与否决理由。
[IMPORTANT] line 171 「代码/测试/安全/性能/内容…」 vs line 20/183「图片/撰写」 — 覆盖面口径自相矛盾，理由未随 B 类澄清更新 — 统一为图片/撰写口径。
[IMPORTANT] line 24 「全量 selftest 0 FAIL…三部署位 IDENTICAL」 — 验证只证明产物存在与部署，抓不到位置/口径失败 — 增「与既有 review skill 同位置同链路」断言。
[WARNING] line 177 「用户级写入需逐项授权且无分发机制」 — 与仓库既有部署链（install.sh 部署至 ~/.zcode/skills）不符，缺证据 — 补证或改写理由。
[NIT] line 24 「各 40-70 行」 — 行数作验收标准易致注水 — 改为场景命中/证据字段验收。

计数: 0 CRITICAL / 5 IMPORTANT / 1 WARNING / 1 NIT

结论: REJECTED