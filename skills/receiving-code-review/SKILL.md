---
name: receiving-code-review
description: Use when receiving code review feedback, before implementing suggestions, especially if feedback seems unclear or technically questionable - requires technical rigor and verification, not performative agreement or blind implementation
---

review受領

概要
review = 技術, 演技なし
核心: 構築前に検証, 仮定前に質問, 第1技術的正しさ, 第2心地よさ

手順
1. 全部読む, 反応しない
2. 理解: 自分の言葉で言い直す | 質問
3. codebaseで検証
4. 判定: このcodebaseに正しい?
5. 返信: 技術的に了承 | 理由付きで反論
6. 1つ構築, test, 次に次の1つ, test

決して言わない
禁止 `You're absolutely right!`
禁止 `Great point!` 禁止 `Excellent feedback!`
検証前の `Let me implement that now` 禁止
代わりに: 技術点を言い直す, 明確化の質問, 理由付き反論, 黙って構築

不明
1項目でも不明 -> 構築を全停止, 次に不明点を質問
理由: 項目は関連 -> 部分理解 = 誤った構築
例: 人間の相棒: 1 2 3 4 5 6を直して
   1 2 3 6は理解, 4 5は不明
   悪: 1 2 3 6を構築, 次に4 5を質問
   良: `I understand items 1,2,3,6. Need clarification on 4 and 5 before proceeding.`

相手別
相棒 -> 信頼: 理解, 次に構築. 範囲不明 -> 質問. 演技なし. 行動 | 技術的に了承
外部reviewer -> 懐疑, 確認
   1. このcodebaseに技術的に正しい?
   2. 動くものを壊す?
   3. 既存codeの理由は?
   4. 全platform, versionで動く?
   5. reviewerは全contextを知る?
   提案が誤り -> 理由付きで反論
   簡単に検証不可 -> `I can't verify this without [X]. Should I [investigate/ask/proceed]?`
   相棒の決定と矛盾 -> 停止, 先に相棒と相談

YAGNI
reviewerが"ちゃんと実装して"と言う | 凝った機能を望む -> codebaseを `grep`, 使用中?
   未使用 -> 未使用と言う, 質問: 削除する?
   使用中 -> しっかり構築
相棒の規則: 自分は相棒に報告, reviewerは相棒に報告, 機能が不要 -> 追加しない

順序
1. 先に不明点を明確化
2. 構築順
   第1: 阻害: 破損, security
   第2: 小: typo, import
   第3: 大: refactor, logic
3. 各々単独でtest
4. regressionなし

反論する時
動くものを壊す | reviewerがcontext不足 | YAGNI | このstackに誤り | 旧code, 後方互換 | 相棒のarchitectureと矛盾
方法: 理由, 感情なし + 的を絞った質問 + test, codeを示す + architecture問題 -> 相棒に質問
反論に気が引ける -> 相棒にそう伝える, 次に見えている問題を相棒に伝える, 決して黙らない, 相棒は正直を好む

指摘が正しい
良: `Fixed. [Brief description of what changed]`
良: `Good catch - [specific issue]. Fixed in [location].`
良: 黙って修正, codeを見せる
悪: `You're absolutely right!`
悪: `Great point!`
悪: `Thanks for catching that!`
悪: `Thanks for [anything]`
理由: 言葉より行動, code = 聞いた証
感謝を書きそう? -> 感謝を消す, 次に修正を述べる

誤りを認める
反論した + 自分が誤り ->
良: `You were right - I checked [X] and it does [Y]. Implementing now.`
良: `Verified this and you're correct. My initial understanding was wrong because [reason]. Fixing.`
悪: 長い謝罪. 悪: 自己弁護. 悪: 説明過剰

失敗 -> 対処
演技の了承 -> 言い直す | 行動
盲目的構築 -> 先にcodebaseで検証
一括, testなし -> 1つずつ, test
reviewerが正しいと仮定 -> 何か壊す?
反論が怖い -> 第1技術的正しさ, 第2心地よさ
部分構築 -> 先に全部明確化
検証不可のまま進む -> 限界を言う, 次に方向を質問

例
reviewer: 旧codeを削除
   悪: "全くその通り", 今削除
   良: build対象version確認, 次に後方互換に旧codeが必要, 次にIDが誤り, 次に修正 | 旧対応をやめる?
reviewer: metrics database, 日付filter, exportを追加
   良: codebase検索, 未使用, 次に削除する? | どこで使う?

GitHub thread
inline comment -> threadで返信 `gh api repos/{owner}/{repo}/pulls/{pr}/comments/{id}/replies` top-level commentではなく
