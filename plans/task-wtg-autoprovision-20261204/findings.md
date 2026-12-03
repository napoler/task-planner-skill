<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->
# Findings: task-wtg-autoprovision-20261204

- task_id: `task-wtg-autoprovision-20261204`
- 时间: created_at=2026-12-03T20:40:09Z / updated_at=2026-12-03T21:01:31Z

## Requirements
- 「核心错误是 没有主动推进 遇到没有使用工作树 直接粗暴拦截 而不是主动补全 工作树」→ 门响应改为主动补全：REQUIRED 时自动建树并引导切树继续
- 「如果说 脚本执行复杂 直接搞一个 提示词要求使用工作树」→ 建树失败/非 git 目标降级提示词型（解析好真实路径的完整命令）
- 「判定不动，只改响应」（用户裁决 2026-12-04）：判定分类器 check-worktree-required.sh 零改动，不加 trivial 豁免——sess_c451b1bb 防绕过契约保留
- 「自动补全型」（用户裁决 2026-12-04 AskUserQuestion）：门形态=REQUIRED→主动 git worktree add+引导切树继续；建树失败降级提示词型

## Findings
| id | text | source | tags |
|---|---|---|---|
| F-ROOTCACHE | PROJECT_ROOT 上溯解析遇 ~/plans 即 ROOT=$HOME，此时 $HOME/.cache｜tmp｜output 命中判定器 LEDGER 豁免直放——回放/夹具选址须避开；既有语义非本任务缺陷，门行为正确 | bash -x 门追踪 2026-12-04（VC-3 回放空输出判例） |  |

## 📚 必要知识储备对齐记录（Knowledge Base Alignment）
| 知识源 | 定位(路径/URL) | 是否已消费 | 结论落点(本文件段落) |
|---|---|---|---|
| （本任务暂无知识对齐记录） |  |  |  |

## Research Findings
- 现门=check-worktree-gate.sh（PreToolUse，zcode-pretooluse.sh:162-177 接线），命中 REQUIRED 一律 exit 2+手工模板文案，零主动建树逻辑 — /home/terry/.zcode/worktrees/b98a/task-planner-skill/skills/task-planner/scripts/check-worktree-gate.sh:321-337（2026-12-04 Read 实证）
- 分类器路径分类优先（PROTECTED/IMPL/UNKNOWN→REQUIRED 无条件；LEDGER/DOC≤2行非交付→EXEMPT），2026-12-01 判定重构防 sess_c451b1bb shell 绕过 — /home/terry/.zcode/worktrees/b98a/task-planner-skill/skills/task-planner/scripts/check-worktree-required.sh:110-153（2026-12-04 Read 实证）
- ledger-worktree.jsonl 事件类型无枚举消费方，auto_provisioned/provision_failed 新事件纯增量零冲突 — /home/terry/.zcode/worktrees/b98a/task-planner-skill/skills/task-planner/scripts/check-complete.sh（2026-12-04 grep 实证：无 worktree/ledger 事件枚举）
- PROJECT_ROOT 上溯解析遇 ~/plans 即 ROOT=$HOME，此时 $HOME/.cache|tmp|output 命中判定器 LEDGER 豁免直放——回放/夹具选址须避开；既有语义非本任务缺陷，门行为正确 — bash -x 门追踪 2026-12-04（VC-3 回放空输出判例）

## Technical Decisions
| Decision | Rationale |
|---|---|
| 门形态=自动补全型（REQUIRED→主动 git worktree add+引导切树；失败降级提示词型） | 用户 2026-12-04 AskUserQuestion 裁决（自动补全型，推荐项采纳） |
| 判定分类器 check-worktree-required.sh 零改动，不加 trivial 豁免 | 2026-12-01 刚加固的 sess_c451b1bb 防绕过契约；用户裁决「判定不动，只改响应」 |

## Issues Encountered
| Issue | Resolution |
|---|---|
| （本任务暂无问题记录） |  |

## Resources
- /home/terry/.zcode/worktrees/b98a/task-planner-skill/skills/task-planner/scripts/check-worktree-gate.sh:321
- /home/terry/.zcode/worktrees/b98a/task-planner-skill/skills/task-planner/references/worktree-isolation.md:60

## Visual/Browser Findings
- （本任务暂无多模态发现——未产生截图/PDF/网页证据）

---
## 本任务 tag 倒排引用
- （本任务暂无tag 引用）
