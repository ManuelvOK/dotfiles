---
name: workflow-review
description: Retrospective on how the user and Claude work, with proposals. For
  /workflow-review, a review request, or a firing review timer.
license: CC0-1.0
---

# Workflow review

Arguments: $ARGUMENTS
- `<interval> [:MM]` (`1h`, `30m :15`): review every interval, aligned to minute
  MM if given. Replaces a running chain.
- `now` or empty: one review now. `stop`: stop the timer task.

## Timer

A background shell command, not a scheduler (schedulers fire late). Without
`:MM`, just sleep the interval. With it, `offset` = MM * 60:

```sh
interval=3600; offset=0
now=$(( 10#$(date +%H)*3600 + 10#$(date +%M)*60 + 10#$(date +%S) ))
wait=$(( (offset - now) % interval )); [ "$wait" -le 0 ] && wait=$((wait + interval))
sleep "$wait"; echo "WORKFLOW REVIEW DUE $(date +%H:%M), args: 1h :00"
```

When it fires: start the next timer first, then review. Timers end with the
session.

## Review

Since the last review: 1. went well, 2. didn't go well, 3. noticed (only if
real, else leave it out). Each point: what happened in this session and a
concrete proposal. Keep it short. Then answer extra review questions from the
user's instructions, if any. Change nothing until the user agrees. Save adopted
rules where the user keeps lasting instructions.
