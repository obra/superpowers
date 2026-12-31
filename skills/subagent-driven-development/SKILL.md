---
name: subagent-driven-development
description: Use when executing implementation plans with independent tasks in the current session
---

subagent工場

task -> 新しい実装者subagent, 次にreviewer subagentが仕様 + 品質を確認, 繰返し. 最後: branch全体review
理由: subagentは隔離された絞ったcontextを持つ, chat履歴ではない, 自分のcontextを守る
核心: taskごとに新subagent + task review + branch review = 品質, 速い
静かに: tool呼出の間は1行
進み続ける, 人間の相棒のために止まらない, "続ける?"と聞かない
裁定する, 止まらない, 待たない: 矛盾, 不明, 計画の誤り -> 自分が裁定. 第1仕様, 第2計画, 第3自分の判断
台帳 `Ruling: <what you decided> — <why> — <what it costs if wrong>`
裁定が誤り -> 作業やり直し, 許容 | 相棒の回答待ち -> 1日無駄, 代償大
停止は次の4つのみ -> 相棒に質問
  1. 破壊的 | 不可逆, いずれか
  2. security上慎重を要する行動全て
  3. worktreeから外部へ出る, 先に質問 `git merge` | 共有branchへの `git push` | deploy, 公開
  4. 計画の破綻がひどく, どの道も推測

使う時
計画あり?
  no -> 手作業 | 先にbrainstorm
  yes -> taskは独立?
    no, 関連 -> 手作業 | 先にbrainstorm
    yes -> 相棒がinline実行を選択 | subagent toolなし?
      yes -> `superpowers:executing-plans`
      no -> `superpowers:subagent-driven-development`
対 `superpowers:executing-plans`
taskごとに新subagent, context汚染なし | 1 context
taskごとにreview | 最後にreview
高い | 安い
両方: 同じchat, 同じ計画dir, 同じ台帳 + task連続, 停止なし

計画loop
worktree skill, 次に台帳確認, 次に計画を読む, 次に矛盾走査
task
  実装者subagent <- `implementer-prompt.md`
  実装者が質問? yes -> context付きで回答
  実装者が構築, test, commit, 自己review
  review package, 次にreviewer subagent <- `task-reviewer-prompt.md`
  仕様OK + 品質OK?
    no -> `references/fix-loop.md` を読む, 繰返し -> OK | 上限回数で保留
    yes -> 台帳, tick
残taskあり? yes -> 次task
残taskあり? no -> `references/final-review.md` を読む
clean -> この計画のdirのみ削除
`superpowers:finishing-a-development-branch`

先に準備
`superpowers:using-git-worktrees` -> 隔離workspace, `main` 禁止 `master` 禁止, 相棒が承認した場合以外
task 1前に `references/branch-guard.md` を読む
compaction -> 記憶消失 -> taskやり直し, 代償大 -> 台帳が優先, todoは二番
`bash scripts/sdd-workspace PLAN_FILE` 絶対pathで, 構築中のworktreeから実行, scriptはこのskill dir内 -> `<repo-root>/.superpowers/sdd/` この計画のdirのみ: 台帳, brief, 報告, package. 他計画のdirは決して使わない
台帳 `<workspace>/progress.md` あり -> 先に `references/resuming.md` を読む
新台帳の1行目 `# SDD ledger — plan: <plan file path>`
compaction -> 古い記憶より台帳 + `git log`
`git clean -fdx` -> 計画dir消失 -> taskは `git log` から取得, 裁定喪失, minor喪失
計画を一度読む + `Global Constraints` 記録, 次に仕様を読む, 次にtaskごとにtodo
仕様なし -> 台帳に仕様なし + 裁定は暫定と記載
`references/preflight.md` を読む, 次に矛盾走査, 次に台帳

model選択
可能な最小model -> 安い
小構築, 1-2 file, 完全な仕様 -> 安いmodel
多fileをつなぐ構築, debug -> 中位model
architecture, 設計, branch全体review -> 最上位model
reviewer -> diffのsize, 複雑さ, 危険度でmodel選択. 小さな再review -> 安い | 中位model
修正round 4-5 -> 新しい実装者, 詰まった者より1段以上上のmodel
modelを必ず指定, 未指定 -> 高いmodel
token単価よりturn数, 安いmodel -> 2-3倍turn -> 高くつくため
reviewer + 文章から作業する実装者 -> 中位modelが下限
実装者taskに全codeあり -> 安いmodel

task loop
小さな同種taskが多数 -> 先に `references/batching.md` を読む
contextは埋まる -> fileを渡す, 文章を貼らない
subagent待ち: poll loop禁止, 無言の無限待ち禁止
  他の作業あり -> やる
  手空き -> `5-10 minutes` 待つ, 次に1行の状況報告, 次にsubagent列挙, 次にsubagent完了だが無言 -> 報告を取りに行く, 繰返し

1. 実装者subagent
開始commit `BASE` <- `git rev-parse HEAD` 先に記録
brief `bash scripts/task-brief PLAN_FILE N` 絶対pathで, 構築中のworktreeから実行, scriptはこのskill dir内 -> file path出力 -> 実装者
prompt 1. taskの位置付け, 1行
prompt 2. brief path `read this first — it is your requirements, with the exact values to use verbatim`
prompt 3. 先行task -> briefにないinterface + 決定
prompt 4. 不明点への自分の裁定
prompt 5. 報告path, 報告契約
正確な値 + signature + test -> briefのみに記載, subagentは計画全体を読まない
brief `…/task-N-brief.md` -> 報告 `…/task-N-report.md`
報告file <- 実装者が全部書く | 返すのは状態, commit, 1行のtest要約, 懸念のみ
promptは1 taskを扱う, 過去の履歴なし
実装者: subagent禁止, reviewer subagent禁止
先行taskに同じ箇所の保留指摘あり -> promptで台帳の保留行を示す
実装者IDを記録 -> 修正round 1 2 3で再開
実装者の並列禁止, 競合する
prompt template `implementer-prompt.md`

2. 報告
`DONE` -> `bash scripts/review-package PLAN_FILE BASE HEAD` 絶対pathで, 構築中のworktreeから実行, scriptはこのskill dir内, `HEAD~1` ではなく -> file path出力 -> reviewer subagent
`DONE_WITH_CONCERNS` | `NEEDS_CONTEXT` | `BLOCKED` -> 必ず `references/handling-reports.md` を読む
実装者が質問 -> 明確 + 完全に回答, 実装者を急かさない

3. review
全taskを必ずreview, 決して飛ばさない, 仕様OK + 品質OK必須, 自己review != review, どちらかの判定が報告にない -> 却下
package file -> 自分のcontextではなくreviewerへ. `HEAD~1` ではなく記録した `BASE`. packageなし -> reviewなし
`bash` なし -> `BASE` から `HEAD` の `git log` + `git diff --stat` + `git diff -U10` -> 固有名の1 file
reviewer <- brief + 報告 + package + 全体制約
全体制約は逐語 <- 計画, 仕様: 値, 形式, 関係
reviewer prompt: taskに具体的理由がない限り漠然とした依頼なし
実装者が実行したtestの再実行を頼まない <- 同じcode, 報告 = 証拠
reviewerを決して黙らせない, 決して事前にMinor評価しない. 指摘が誤りと思う -> reviewerに報告させる, 次に自分が裁定
次を書いたら停止 `do not flag` | `don't treat X as a defect` | `at most Minor` | `the plan chose`
`⚠️ Cannot verify from diff` -> task完了前に `references/cannot-verify.md` を読む
prompt template `task-reviewer-prompt.md`

4. 修正loop
仕様不合格 | `Critical` | `Important` | 確認された検証不可項目 -> `references/fix-loop.md` を読み従う
毎round -> 再読, 記憶は古い

5. task完了
clean -> 台帳 `Task <N>: complete (commits <base7>..<head7>, review clean)`
round上限到達 -> 台帳 `Task <N>: complete (commits <base7>..<head7>, <K> parked)`
tick, 次に次task
Critical | Importantが未解決 + 未修正 + 上限で裁定付き保留もなし -> 次task禁止

最終review
全task完了 -> `references/final-review.md` を読み従う, 次に必須 `superpowers:finishing-a-development-branch`

言い訳
"仕様はほぼ満たした, 十分" -> 仕様の不足 = 未完了 -> 修正 | 上限で裁定
"自分で直す" -> context汚染, review省略 -> 実装者を再開
"あと1 roundだけ" -> 上限超えのround = 構造的失敗 -> 裁定
"reviewerは毎回新しいものを見つける" -> 再reviewの範囲 = 修正のみ
  触っていないcodeの新指摘 -> 台帳, roundなし
  修正内の新指摘 -> もう1 round, `references/fix-loop.md` を読む
"指摘が誤り, 落とす" -> 上限でのみ裁定 + 台帳, 決して黙って落とさない
"小さな修正, review省略" -> 毎round = review, 必須
"reviewは遅い" -> reviewなしのloop = 空転, 無駄. review = brake + 操舵
"台帳は重い" -> 台帳はcompactionを生き延びる
"実装者がreviewerを起動, 得した" -> 重複review, 無駄, 高い = 欠陥 -> 指摘する
