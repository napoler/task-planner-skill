## 交付前必要步骤（P0，Rule 120）
产出交付前按 5 步执行，细则见 `../task-planner/references/skill-step-baseline.md`：
1. [M] 读输入实物：Read 目标 MD 当前全文与 ops JSON，禁凭记忆/旧副本作业。
2. [M] 产出回读：Read 改后文件实物，逐条比对预期 edit 结果。
3. [M] 一致性/对齐核查：关联面四族（字面/引用/部署镜像/断言面）+多副本 diff 零差异。
4. [M] 验证实跑：`bash scripts/selftest-md-edit-ops.sh`，贴关键输出；失败即修禁 skip。
5. [M] 收口登记：证据行 + 遗留项 + 索引同步落盘，禁只执行不记录。
