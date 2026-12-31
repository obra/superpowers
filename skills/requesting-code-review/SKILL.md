---
name: requesting-code-review
description: Use when completing tasks, implementing major features, or before merging to verify work meets requirements
---

review依頼

reviewer subagent, 次にbugは広がる前に止まる
reviewer <- 作り込んだcontext, chat履歴ではない
核心: 早くreview, 頻繁にreview

使う時
必須: 大機能完了 -> review
必須: merge前にreview -> `main`
任意: 行詰り -> 新鮮な目でreview
任意: refactor前の基準review
任意: 複雑なbug修正, 次にreview
計画実行中 -> そのskillのreview手順に従う, 下記
  `superpowers:subagent-driven-development` 各taskを専用の `task-reviewer-prompt.md` でreview, 次に最後: branch全体review 1回 `code-reviewer.md`
  `superpowers:executing-plans` 全task, 次に最後: branch全体review 1回 `code-reviewer.md`
  task完了 -> 独自の追加reviewを足さない

手順
1. commit ID
```bash
BASE_SHA=$(git rev-parse HEAD~1)
HEAD_SHA=$(git rev-parse HEAD)
```
多数のcommit, branch全体 -> `BASE_SHA` = `git merge-base origin/main HEAD` `HEAD~1` ではなく

2. subagent `general-purpose` <- `code-reviewer.md` 空欄を埋める
   `[DESCRIPTION]` 構築物
   `[PLAN_OR_REQUIREMENTS]` 計画, 仕様
   `[BASE_SHA]` 開始
   `[HEAD_SHA]` 終了

3. reviewに対応
   `Critical` -> 今修正
   `Important` -> 先へ進む前に修正
   `Minor` -> 後のため記録
   reviewerが誤り -> 理由, 証拠付きで反論

言い訳
"diffは自分でreviewする" -> 自分のcontextを消費 -> reviewer subagentがdiffを読む, 次に指摘のみ -> 自分
"reviewerに全chat履歴が要る" -> 作り込んだcontext, 焦点を絞る, 履歴なし, reviewerは思考ではなく成果を見る

危険信号
禁止: 小さい | 単純 -> review省略
Criticalを決して無視しない
禁止: Important未解決 -> 先へ進む
正当な指摘と決して争わない
reviewerが誤り -> 技術的理由で反論 + 動作を証明するcode, testを示す + reviewerに明確化を求める

template `code-reviewer.md`
