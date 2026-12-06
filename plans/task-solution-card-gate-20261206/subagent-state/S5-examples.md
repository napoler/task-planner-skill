# S5 Examples + Review (SOLUTION-CARD) checkpoint

status: done
owner: code-assistant (subagent)
worktree: /mnt/data/dev/task-planner-skill/tmp/worktrees/task-solution-card-gate-20261206
timestamp: 2026-12-06

## What was done
- Created 8 mini plan-dir fixtures under examples/solution-card/fixtures/ (each contains only findings.md):
  - positive/ (判例回放 c7: [correct:c7] + [solution-card:c7], 2 candidates / 2 layers / measured metrics / cross-layer verdict with uslog:#8)
  - no-card/ ([correct:c9] only, no solution-card)
  - single-candidate/ (1 candidate only)
  - same-layer/ (2 candidates both @产物/实现层)
  - bad-metric/ (candidate metric = 小, blacklist)
  - cross-missing-uslog/ (cross-layer verdict missing uslog:#N)
  - no-verdict/ (candidates present, missing verdict line)
  - zero-correction/ (no [correct:] events)
- Created examples/solution-card/review.md modeled after examples/json-template-upgrade/review.md:
  - Source declaration (Rule 132 = critical-rules-part05.md; card shape = design-solution-card.md §3/§4; gate = check-solution-card.sh; fixtures = this dir)
  - C1-C8 audit command table (# | 命令 | 预期 | 实测输出) with REAL outputs filled from actual runs
  - PASS criteria: C1 title present; C2/C8 rc=0; C3-C7 rc=1 with expected reasons
  - Post-change fixed流程 section (re-run C1-C8 + selftest-solution-card.sh after Rule 132/gate changes)

## Acceptance (self-check)
- a) 8 fixture dirs each containing findings.md: PASS (ls verified)
- b) review.md 实测输出列全部来自真实运行: PASS (C1-C8 executed in worktree, outputs pasted verbatim)
- c) grep -c '^| C' examples/solution-card/review.md = 8: PASS
- d) worktree git status --short shows this step's NEW files only under examples/solution-card/: PASS (?? examples/solution-card/). Note: other M/?? entries visible in worktree status are pre-existing in-worktree changes from prior steps (S2/S3/S4), NOT touched by this step.

## Evidence (C1-C8 real runs, cwd=worktree root)
- C1: `grep -nF '#### Rule 132' skills/task-planner/references/critical-rules-part05.md` -> `261:#### Rule 132 最小改动面方案优选门（方案对比卡，task-solution-card-gate-20261206）` rc=0
- C2: `bash skills/task-planner/scripts/check-solution-card.sh examples/solution-card/fixtures/positive` -> `[SOLUTION-CARD] OK id=c7 candidates=2 layers=产物/实现层,约束/真源层 cross_layer=1` / `RESULT PASS events=1 paired=1` rc=0
- C3: .../no-card -> `FAIL id=c9 reason=missing-solution-card` / `RESULT FAIL events=1 paired=0 fails=1` rc=1
- C4: .../single-candidate -> `FAIL id=c1 ... reasons=candidate-count=1(need>=2),layer-count=1(need>=2)` rc=1
- C5: .../same-layer -> `FAIL id=c2 ... reasons=layer-count=1(need>=2)` rc=1
- C6: .../bad-metric -> `FAIL id=c3 ... reasons=blacklist-metric:小` rc=1
- C7: .../cross-missing-uslog -> `FAIL id=c4 ... reasons=cross-layer-missing-uslog-anchor` rc=1
- C8: .../zero-correction -> `[SOLUTION-CARD] zero-correction PASS events=0 paired=0` rc=0

## Files (created by this step)
- examples/solution-card/fixtures/positive/findings.md
- examples/solution-card/fixtures/no-card/findings.md
- examples/solution-card/fixtures/single-candidate/findings.md
- examples/solution-card/fixtures/same-layer/findings.md
- examples/solution-card/fixtures/bad-metric/findings.md
- examples/solution-card/fixtures/cross-missing-uslog/findings.md
- examples/solution-card/fixtures/no-verdict/findings.md
- examples/solution-card/fixtures/zero-correction/findings.md
- examples/solution-card/review.md

## Blockers
none

## Confidence
HIGH (all 8 commands executed, outputs captured verbatim; fixture/gate behavior matches design-solution-card.md §4/§6)
