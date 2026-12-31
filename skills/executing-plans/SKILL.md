---
name: executing-plans
description: Use when executing an implementation plan in the current session as the implementer yourself — your human partner chose inline execution, or no subagent tool is available
---

計画実行

自分が計画をtaskごとに構築, 実装者subagentなし, taskごとのreviewer subagentなし. 最後: 1 subagentがbranch全体をreview
理由: 1 context + 1 review = 安い
仕様 <- brief | 記憶 <- 台帳 | 関門 <- RED GREEN | 新鮮な目 <- 最終review
核心: 思考は計画が済ませた -> 全て従う + test RED次にGREEN + 台帳
`main` | `master` 上で決して構築しない -> 先に新branch
静かに: tool呼出の間は1行
進み続ける, 人間の相棒のために止まらない
裁定する, 止まらない, 待たない: 矛盾, 不明, 計画の誤り -> 自分が裁定. 第1仕様, 第2計画, 第3自分の判断
台帳 `Ruling: <what you decided> — <why> — <what it costs if wrong>`
停止は次の4つのみ -> 相棒に質問
  1. 破壊的 | 不可逆, いずれか
  2. security上慎重を要する行動全て
  3. worktreeから外部へ出る, 先に質問 = `git merge` | 共有branchへの `git push` | deploy, 公開
  4. 計画の破綻がひどく, どの道も推測

使う時
`superpowers:writing-plans` 完了 + 相棒がこれを選択
subagent toolなし, `../using-superpowers/references/` 参照 -> 下記の通り実行, subagentを偽装しない
yes: taskがほぼ独立. no: taskが密結合
相棒がinline選択 + 計画が完全に明記 -> 相棒に伝える: taskは中位modelで可, 最終reviewは最上位model
相棒がtaskごとのreviewを希望 | 計画が大きすぎcompaction -> `superpowers:subagent-driven-development` 推奨 | 長い計画でもここで動く, 台帳で復旧, 終盤taskは弱くなる

計画loop
worktree skill, 次に台帳, 次に計画 + 仕様を読む, 次に矛盾走査
task
  task開始 -> brief + commit ID, briefを読む
  手順RED GREEN, 確認実行, 出力を読む
  出力 = 期待?
    no, 計画の誤り -> 裁定 + 台帳, 繰返し
    no, codeの誤り -> debug, 繰返し
    yes, 手順完了 -> commit
  要件充足?
    no -> 手順に戻る
    yes -> testを実行し台帳へ, tick
残taskあり? yes -> 次task
残taskあり? no -> branch全体review
指摘ごとに裁定, 次にCritical | Important -> 修正wave 1回, RED次にGREEN, 全test合格 | Minor -> 台帳
clean -> この計画のdirのみ削除
`superpowers:finishing-a-development-branch`

先に準備
`superpowers:using-git-worktrees` -> 隔離workspace
`git branch --show-current` -> `main` | `master`? -> 編集前に `git switch -c <plan-file-basename>`, 止まらない
"計画を実行して" != mainの使用承認
相棒が `main` での構築を明確に承認した場合のみ -> `main` にcommit可
最終message -> branch名を挙げる
compaction -> 記憶消失 -> 台帳が優先, todoは二番
計画dir + 台帳は `superpowers:subagent-driven-development` と共有 -> 実行方式の切替可
計画dir <- `bash ../subagent-driven-development/scripts/sdd-workspace PLAN_FILE` 絶対pathで, 構築中のworktreeから実行
  -> `<repo-root>/.superpowers/sdd/<plan-basename>/` 他計画のdirは決して使わない
台帳 `<workspace>/progress.md` あり + この計画名 -> `Task <N>: complete` のtaskを飛ばす, 次にそれがない最初のtaskを実行
台帳が他計画名 -> 触らない, 新台帳
新台帳の1行目 `# SDD ledger — plan: <plan file path>`
compaction -> 古い記憶より台帳 + `git log`
`git clean -fdx` -> 計画dir消失 -> taskは `git log` から取得, 裁定喪失, minor喪失
計画を一度読む + `Global Constraints` 記録, 次に仕様を読む, 次にtaskごとにtodo
仕様なし -> 台帳に仕様なし + 裁定は暫定と記載
task 1前に `superpowers:test-driven-development` を読むこと必須
task間の `Interfaces` 確認 -> 台帳に各1行: 提供 vs 利用, 所見, 次に矛盾 -> 仕様で裁定
共有なし -> 台帳 `Pre-flight: no shared interfaces`

task loop
contextは埋まる: 大出力 -> 計画dirのfileへ, 次に末尾を読む | 計画全体ではなくbriefを読む

1. task開始
`bash scripts/task-start PLAN_FILE N` 絶対pathで, 構築中のworktreeから実行 -> brief + 開始commit `BASE`
briefは必ず読む, 記憶 != brief
todo `in_progress`
1 tool呼出 = commit + 台帳, 台帳だけの呼出は禁止

2. 手順
RED次にGREEN, 順序に従う
先にtestを書く, 先にtestを実行, 失敗を見る
初回test実行が合格 + code未記述 -> testが怪しい, 所見を記録
command実行, 次に出力を読む, 次に `Expected:` と比較
  yes -> 次の手順
  no, codeの誤り -> `superpowers:systematic-debugging` 根本原因を修正, 対症療法なし
  no, 計画の誤り -> 仕様に基づく最小の裁定 -> 台帳 `Task <N>: Ruling: <finding> — <what you decided and why>` -> 続行
  後続taskが同じinterfaceを使う -> 台帳の `Ruling:` を読む
計画通りcommit, 開始点は `HEAD~1` ではなく `BASE`

3. 要件確認
briefで名指しのtest: 存在, 実行済み, 出力を読んだ
最後のtest実行が合格, 台帳 <- command, exit code, 最終行, log file
`Expected:` を実際の出力と比較
構築物 != brief, どこでも -> 差異ごとに台帳 `Ruling:` 1つ
必須 `superpowers:verification-before-completion`
不足あり -> 未完了

4. task完了
`bash scripts/task-done PLAN_FILE N BASE -- <test command>` 絶対pathで, 構築中のworktreeから実行. `<test command>` = briefのtask test全部
合格 -> scriptが台帳に書く
```
Task <N>: complete (commits <base7>..<head7>, tests: <command> → exit 0 — <last line> (log: task-<N>-tests.log))
```
失敗 -> 台帳行なし
台帳行あり -> tick, 次に次task

最終review
全task完了, 次に計画の結びの節 = `task-brief` が最終taskの後に出す見出し以降全て, どのbriefにもない
  読む, 次に確認実行, 次に `Expected:` と比較, 次に失敗 -> 修正, 次にpackage
  計画作者のメモ, 自己review, 引継ぎ != 手順
branch開始点 例 `git merge-base main HEAD`
package `bash ../subagent-driven-development/scripts/review-package PLAN_FILE MERGE_BASE HEAD` 絶対pathで, 構築中のworktreeから実行 -> file
subagent toolあり -> `superpowers:requesting-code-review` reviewer subagent, 最上位modelを明示指定, `../requesting-code-review/code-reviewer.md` <- package + 計画 + 仕様 + `Review Focus` あれば逐語 + 台帳 `Ruling:`
reviewを決して飛ばさない, 自分でreviewer役を決して演じない
subagent toolなし -> 自分が `../requesting-code-review/code-reviewer.md` + packageを読む, 次に台帳 `Final review: self-review (no subagent tool)` 次に最終messageで自己reviewのみ, より弱いと言う
reviewerの重大度 = 助言 -> 仕様の沈黙ではなく人への害で自分が再評価
reviewer `Declined to judge` -> 裁定, 行ごとに台帳 `Final: Ruling: <behavior the reviewer set aside> — <what a reasonable person using this software gets, and why that stands or why it is now a finding> — <cost if wrong>`
`Critical` `Important` -> 自分が1 waveで修正, 修正subagentなし
`Minor` -> 台帳 `Final: minor (deferred): <one-liner>` + 最終message `Deferred minors` 修正なし, 裁定なし
修正waveは1回のみ: test RED, 次にGREEN, 次に全test合格, 次に台帳 `Final: fixed <finding> — <test name> RED→GREEN, suite <N>/<N>`
全testに失敗あり -> 修正wave未完了
再reviewなし
修正しない -> 台帳 `Final: Ruling: <finding> — <why the code stands> — <cost if wrong>` -> 相棒

仕上げ
第1. 台帳 `Ruling:` 全部, 順番通り + 誤りだった場合の代償 -> 最終message `Rulings I made`
   台帳 `minor (deferred)` 全部 -> 最終message `Deferred minors`
第2. clean + commit済み -> この計画のdirのみ削除, 他のdirは不可
第3. `superpowers:finishing-a-development-branch`

言い訳
"計画実行を指示された, だからmainで可" -> 先にbranch
"taskは覚えている" -> briefを読む
"codeは大丈夫, RED省略" -> 失敗を見る = 証拠
"testは最後だけ" -> 手順ごとにtest
"計画が誤り, 黙って直す" -> 裁定, 台帳, 宣言
"台帳は後で" -> compactionは待たない, taskごとに台帳
"止まる?" -> 4つの停止のみ
"自分でもう見た" -> 自分の見落としは見えない, reviewer subagent
"testはたぶん合格" -> 実行, 出力 = 証拠
"subagentは高い, 最後は省略" -> branch review 1回 = 最低関門, 必須, != 追加関門
"reviewerはMinorと言う" -> 人への害で評価
"自明な修正, test省略" -> 失敗するtest = 証拠
"minorも直そう" -> 台帳, 次に相棒が決める
