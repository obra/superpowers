---
name: test-driven-development
description: Use when implementing any feature or bugfix, before writing implementation code
---

TDD

先にtest, 失敗を見る, 合格する最小code
核心: 失敗を見ていない -> testが正しいものを試すか不明
規則の文言を破る = 規則の精神を破る

使う時
必須: 機能, bug修正, refactor, 挙動変更
例外の可能性, 先に人間の相棒に質問: 使い捨て試作, 生成code, 設定file
"今回だけ省略" -> 停止, 言い訳

鉄則
!! 失敗するtestなし -> 本番code禁止 !!
codeが先 -> 削除, 最初から
参考に残さない, 流用しない, 見ない, 削除 = 削除
test -> codeを新規に書く

loop
RED testを書く, 次に失敗確認?
  正しい失敗でない -> testやり直し
  yes -> GREEN 最小code, 次に合格確認?
    no -> codeやり直し
    yes -> REFACTOR 整理, 次に合格確認, 次に次のRED

RED testを書く
test 1挙動, 明確な名前, 本物のcode, mockなし
  他に方法がない場合のみ -> mock可
良: 名前が失敗を3回再試行と言う, 次に本物のcodeが動く, 次に = 成功 + = 3回試行
悪: 曖昧な名前, 次に全部mock, 次にmock呼出回数を確認

RED確認, 必須, 決して飛ばさない
```bash
npm test path/to/test.test.ts
```
testが失敗, errorではない + 期待したmessage + typoではなく機能がないため
合格? -> 既存挙動のtest, testを直す
error? -> errorを直す, 正しく失敗するまで再実行

GREEN 最小code
良: 3回loop, error捕捉, 次に最後はthrow
悪: option, backoff, callback付き再試行 = YAGNI
機能を足さない, 他codeをrefactorしない

GREEN確認, 必須
```bash
npm test path/to/test.test.ts
```
test合格 + 他test合格 + 出力clean = error 0, 警告 0
test失敗 -> testではなくcodeを直す
他testが失敗 -> 後でなく今直す
他test = repoの全suite, このfileだけではない `pytest` | `npm test` | `cargo test` | repoの文書にあるcommand
repoの全suiteを実行, 次に完了と言う
taskが1 test fileのみ指定 -> それでもrepoの全suiteを実行, taskは変更の大きさ != 確認の大きさのため
自分が起こした失敗 + 既存の失敗 -> 失敗名を全て報告. 失敗に沈黙 = 嘘

REFACTOR 合格中のみ
重複除去, 名前改善, helper抽出, 合格維持, 挙動を足さない

繰返し: 次の失敗test, 次に次の機能

良いtest
小: 1つのこと. 名前に"and" -> 分割
明確: 挙動を名前に, `test1` ではなく
意図: 望むAPIを示す
testを書く | 編集 -> `writing-good-tests.md` を読む
  先にどの本番code変更でtestが失敗するか挙げる, 次にtestを書く
  本物の挙動を確認, mockを確認しない
  test専用code -> 本番ではなくtest dir
  先に依存の副作用を知る, 次にmock

言い訳
"小さすぎ, 省略" -> 小さくても壊れる, testは30秒
"testは後で" -> 即合格 = 証拠0
"後でtestも同じ" -> 後は"何をする?", 先は"何をすべき?"を問う
"手でtestした" -> 手作業: 記録なし, 再実行不可
"削除は何時間も無駄" -> 時間は既に消えた, 信頼できないcode = 負債
"参考に残す" -> 流用 = 後でtest, 削除
"先に探索" -> 可, 探索分は削除, 次にRED
"testしにくい" -> testの声を聞く, testしにくい = 使いにくい
"TDDは遅い" -> bugを防ぐ = 速い, 本番bug = 遅い
"手作業が速い" -> 手作業は何も証明しない, 毎回やり直し
"旧codeにtestがない" -> testを足す

危険信号, 停止, 最初から
testより先にcode, 構築後にtest, 即合格, 失敗理由が不明, "testは後で", "今回だけ"
"手でtestした" "後でも同じ" "文言でなく精神" "参考に残す" "何時間も無駄" "TDDは儀式" "これは特別"
いずれか -> code削除, REDから再開

bugの例
bug: 空emailを受理
RED: 空emailのtest -> message `Email required`
RED確認 `npm test` -> `FAIL: expected 'Email required', got undefined`
GREEN: code: email空? -> `return { error: 'Email required' }`
GREEN確認 `npm test` -> `PASS`
REFACTOR: email, name, phone? -> helper抽出

完了前checklist
[ ] 各新関数 -> test
[ ] 失敗を見た, 次に構築
[ ] 期待通り失敗: typoではなく機能なし
[ ] 最小code
[ ] 全test合格
[ ] 出力clean, error 0, 警告 0
[ ] 本物のcode, mockは他に方法がない場合のみ
[ ] 境界例 + errorをtest
未tickあり -> TDD省略 -> 最初から

行詰り
testの仕方が不明 -> 望むAPIを書く, assertion先, 相棒に質問
testが複雑 -> 設計が複雑 -> interfaceを単純化
全部mockが必要 -> codeが密結合すぎ -> 依存注入
test準備が巨大 -> helper抽出, 次にまだ大? yes -> 設計を単純化

bug -> 失敗するtest, 次に合格. testなし = 修正なし

最終規則
本番code -> testが存在 + 先に失敗した
以外 -> TDDではない
例外なし, 相棒が承認した場合以外
