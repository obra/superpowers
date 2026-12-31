---
name: verification-before-completion
description: Use when about to claim work is complete, fixed, or passing, before committing or creating PRs - requires running verification commands and confirming output before making any success claims; evidence before assertions always
---

完了前に検証

概要
核心: 主張より先に証拠, 常に
規則の文言を破る = 規則の精神を破る

鉄則
!! 新しい証拠なし -> "完了"の主張禁止 !!
このmessageでcommand未実行 -> "合格"の主張禁止
古いmessageで実行したcommand != 新しい証拠

関門
主張の前 | 満足表明の前 ->
1. 特定: 主張を証明するcommandは?
2. command全体を新たに実行
3. 出力全部 + `exit` code + 失敗数を読む
4. 判定: 出力が主張を証明?
   no -> 実際の状態 + 証拠を言う
   yes -> 主張 + 証拠
5. 主張
手順を飛ばす = 嘘

主張 <- 証拠, 不可 <- 弱いもの
test合格 <- 出力 失敗0, 不可 <- 古い実行, "はず"
lint clean <- 出力 error 0, 不可 <- 部分確認, 部分 -> 全体を推測
build OK <- `exit 0`, 不可 <- lint clean, logが良さそう
bug修正済み <- 元のbugのtestが合格, 不可 <- code変更済み, "はず"
regression test <- RED GREEN周期を見た, 不可 <- testが1回合格
subagent完了 <- diffを見た, 変更あり, 不可 <- subagentが成功と言う
仕様完了 <- 1行ずつtick, 不可 <- test合格

危険信号, 停止
`should` `probably` `seems to`
確認前の満足 `Great!` `Perfect!` `Done!`
確認なしのcommit, push, PR
subagentの成功報告を信じる
部分確認
"今回だけ"
疲れた, 終わらせたい
確認なしに成功を主張する言葉全て

言い訳 -> 現実
"もう合格するはず" -> 確認実行
"自信がある" -> 自信 != 証拠
"今回だけ" -> 例外0, 規則は常に有効
"lint clean" -> lint != build
"subagentが成功と言う" -> 自分で確認
"疲れた" -> 疲れ != 免除
"部分で十分" -> 部分 = 無
"言い方が違うから規則は対象外" -> 文言より精神

型
test: 良: test実行, `34/34 pass` を見る, 主張 | 悪: `Should pass now` 悪: `Looks correct`
regression test: 良: 書く, 次に実行 合格, 次に修正を戻す, 次に実行 失敗必須, 次に修正を復元, 次に実行 合格 | 悪: "regression testを書いた"と主張
build: 良: build実行, `exit 0` を見る, 主張 | 悪: lint clean
仕様: 良: 計画を再読, 次にchecklist, 次に各々確認, 次に不足か完了を報告 | 悪: test合格, だから完了
subagent: 良: subagentが成功と言う, 次にdiffに変更ありを見る, 次に確認, 次に実際の状態を報告 | 悪: subagentを信じる

使う時: 必ず次の前に確認
成功の主張全て | 満足表明全て | 作業状態への肯定的な言葉全て
commit | PR作成 | task完了 | 次task | subagentへのtask委任
規則の対象 -> 正確な言葉 + 言い換え + 含意 + 完了の話全て + 合格の話全て
