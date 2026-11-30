# 同结构占位模板

```
slot   = <skill 部署根>/<skill-name>  → OK / REJECTED [slot-identity]: <原因>
stage  = ~/.cache/task-planner-deploy/stage.<pid>   （扫描根外）
backup = ~/.cache/task-planner-deploy/backup.<pid>  （扫描根外）
swap前: mv <slot> → <backup>；swap后: mv <stage> → <slot>；PASS → rm <backup>；FAIL → 回位
TEST-ACC-<N> <case>: rc=<N> (<判定>)
```
