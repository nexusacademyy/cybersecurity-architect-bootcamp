# review

The architecture review checklist - Kestrel Freight (fictional).

- `checklist.yaml` - items; each fires on the paths a design branch changes.
  `check` = a script that must pass. `ask` = a question a person answers.
- `sh review/review.sh --base main` - run it on a design branch.
- `review/records/<branch>.md` - the answers, one line per item: `RV02: ...`.
- `sh review/merge.sh BRANCH` - a design branch reaches main only through it.
- `sh review/review.sh carried` - open parameters, carried as review items.

A pipeline runs review.sh on every design pull request; merge.sh is the
same rule on this bench. Neither replaces the conversation - it makes sure
it happened and left a record.
