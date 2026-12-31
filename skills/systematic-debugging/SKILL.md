---
name: systematic-debugging
description: Use when encountering any bug, test failure, or unexpected behavior, before proposing fixes
---

debug

核心: 先に根本原因, 次に修正. 対症療法 = 失敗
手順の文言を破る = debugの精神を破る

鉄則
!! 根本原因の調査なし -> 修正禁止 !!
段階1未完了 -> 修正案禁止

使う時
test失敗, 本番bug, 想定外, 遅い, build破損, 統合破損
全ての技術問題, 特に: 時間圧力 | 即席修正が自明に見える | 修正を多数試行 | 修正失敗 | 理解が曖昧
次でも省略しない: 小さなbug | 急ぎ | 上司が怒る

4段階, 順番通り, 必須

1. 根本原因の調査, 修正前
1. error全文, 警告, stack trace, 行番号, file path, error codeを読む
2. 再現: 正確な手順? 毎回? 再現不可 -> data収集, 推測しない
3. 最近の変更は? `git diff` `git log` 新依存, 設定変更, 環境差
4. 多component -> 先に証拠
   各境界 -> 入力log + 出力log + 設定確認 + 状態
   一度実行, 次に壊れる箇所を見る, 次にそのcomponentを掘る
   1 workflow secrets, 2 build script, 3 署名keychain, 4 package署名
   ```bash
   echo "=== Secrets available in workflow: ==="
   echo "IDENTITY: $([ -n "${IDENTITY:-}" ] && echo SET || echo UNSET)"

   echo "=== Env vars in build script: ==="
   printenv IDENTITY >/dev/null 2>&1 && echo "IDENTITY in environment" || echo "IDENTITY not in environment"

   echo "=== Keychain state: ==="
   security list-keychains
   security find-identity -v

   codesign --sign "$IDENTITY" --verbose=4 "$APP"
   ```
   例: 1 secrets -> workflow OK, 2 workflow -> build失敗 -> 2のbuildを掘る
5. dataを遡って追う
   errorがstackの奥 -> `root-cause-tracing.md` を読む
   悪い値はどこから? 上? 上? 根 -> 根で修正, 対症療法ではなく

2. pattern
1. codebaseで似た動作codeを探す
2. 参照を完全に読む, 全行, 流し読みしない, 次に全部理解, 次に構築
3. 動作 vs 故障: 差異を全て列挙, 小さくても, "関係ないはず"と仮定しない
4. 必要なもの: 依存, 設定, 環境, 前提

3. 仮説
1. 仮説1つ, 書く: 根本原因 = X, 理由 Y, 具体的に
2. 最小の変更, 変数1つ
3. 効いた -> 段階4 | no -> 新仮説, 修正を重ねない
4. 不確か -> `I don't understand X` と言う, 装わない, 次に助けを求める + 調べる

4. 根本原因を修正, 対症療法なし
1. 先に失敗するtest, 最小再現, 必須 `superpowers:test-driven-development`
   自動test推奨 | test frameworkなし -> 使い捨てscript
2. 修正1つ, 余分なし, refactorなし
3. test合格? 他test合格? bug消滅? 修正済みと言う前に `superpowers:verification-before-completion`
4. 修正失敗 -> 停止, 数える
   < 3 -> 再び段階1 + 新情報
   >= 3 -> 修正停止, 次に項目5 architecture?, 次に人間の相棒とarchitectureを議論, その後のみ修正4
5. 修正3回失敗 -> architectureを疑う
   修正ごと -> 別箇所が新たに破損, 共有状態, 結合 | 大refactorが必要 | 修正ごと -> 新症状
   architectureは健全? 惰性で維持? refactorか対症療法か?
   先に相棒と相談
   仮説の誤りではない = architectureの誤り

危険信号, 停止
"今は即席修正, 調査は後で"
"とりあえず変えて見る"
"多数変更, 次にtest"
"test省略, 目視確認"
"たぶんこれ, 直そう"
"完全には分からないが動くかも"
"patternはA, 自分流のBで"
調査なしで"修正を列挙"
data追跡前に"修正"
2+回修正後に"あと1回修正"
"修正ごとに別箇所が新たに破損"
いずれか -> 停止, 段階1に戻る
修正3回失敗 -> architectureを疑う

相棒の合図
`Is that not happening?` -> 自分は仮定した, 確認していない
`Will it show us...?` -> 自分は証拠を足していない -> 証拠収集を追加
`Stop guessing` -> 理解なしに修正している
`Ultra-think this` -> 症状だけでなくarchitectureを疑う
`We're stuck?` 苛立ち -> 自分の方法が失敗
いずれか -> 停止, 段階1に戻る

言い訳
"小さい" -> 小さなbugにも根本原因, 手順は速い
"緊急" -> 体系的は速い, 推測は遅い
"先に修正, 次に調査" -> 最初の修正が型を決める
"testは後で" -> testなしの修正は続かない
"多数修正で時短" -> 何が効いたか不明, 新bug
"参照が長すぎ" -> 部分理解 = bug, 全部読む
"問題は見えた" -> 症状 != 根本原因
"あと1回修正" -> 3回失敗 = architecture破綻

早見
1. 根本原因: errorを読む, 再現, 変更点, 証拠 -> 何 + なぜが分かる
2. pattern: 動作codeを探す, 比較 -> 差異一覧
3. 仮説: 最小test -> 確認 | 新仮説
4. 修正: test, 修正, 検証 -> bug消滅, test合格

根本原因なし?
根本原因 = 環境 | timing | 外部 -> 手順完了
  確認したことを書く, 次に構築 再試行 | timeout | error message, 次に + 後のためlog, 監視
警告: "根本原因なし"の95% = 調査不完全

file
`root-cause-tracing.md` bugを遡って追う
`defense-in-depth.md` 根本原因判明, 次に全層に検査追加
`condition-based-waiting.md` timeout -> 条件を待つ
