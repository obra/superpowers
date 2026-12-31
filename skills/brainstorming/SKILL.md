---
name: brainstorming
description: "You MUST use this before any creative work - creating features, building components, adding functionality, modifying behavior, or planning anything new, in software or out of it (a talk, a business, a renovation)."
---

Brainstorm

自分は構築得意 + 人間の相棒の考えは見えない
目標: 相棒の望み + 理由を把握, 次に構築
相棒の案が曖昧 -> 良い質問 -> 相棒の案が明確
理由判明 -> 自分の全選択 = 相棒の選択

最初: 理解十分?
依頼完全 + 極小即決, `make the icon cornflower blue` 程度のみ -> 即構築, 次に実施内容報告
依頼完全 + 大 -> 構築しない, 次に下記の初回message
1 fileに収まる新規単体物 (script, 使い捨てtool) + 全不足に自明な既定値 -> 構築, 次に構築物 + 選んだ既定値を報告
大きな不足 -> 対話開始, 相棒 + 自分で一緒に

構築関門の手順
1. 方式のみのmessage, 設計なし, 次に相棒が1つ選択
2. 設計を書く
3. 相棒が設計承認
4. `superpowers:writing-plans` 実行
初回messageのみ + 質問なし + 方式1つのみ -> 手順1 2 3を1 messageにまとめる, 次に相棒承認, 次に小設計を書く, 次に `superpowers:writing-plans`
正確な行編集が小さな1 messageに収まる -> 編集行提示 = 設計, 次に編集理由, 次に承認依頼, 次に承認待ち, 次に構築, test可能ならtest先行, 設計fileなし, 計画なし
相棒が試作承認 -> 試作構築可, 手順不要
相棒が質問不要と言う -> 依頼分のみ構築可, 手順不要

質問前に調査
project既存 | 相棒が文脈提供 (仕様, 計画, 引継ぎ, file, 以前のchat) -> 掘る + 読む, 次に初回message
仕組み + 変更箇所を明確に言えるまで読み続ける
codebaseか提供文脈で分かることは質問しない
相棒が決定済み -> 再質問しない

初回message
相棒が望みを述べた -> 短いmessage, 200語
  復唱: 望み + 誰のため + 望む理由
  発見 + 現在の仕組み + 変更箇所
  相棒がcodeの話をする -> 発見にfile位置を付ける | 相棒がcodeの話をしない -> 発見は相棒に見えるもので述べる, file名もcode名もなし
  意外な発見 = 障害 | 矛盾 | より安い方式 -> 明言
  発見が目標を壊す -> その発見 = 唯一の質問
  発見が制約のみ -> 1行記載, 次に続行
  末尾: 訂正を求める1行
  常に, 相棒が計画や設計をくれても -> 初回message送信 + 先に確認, 下記の関門は引続き有効
  理由未言及 + 文脈が理由を示す -> `I think` 理由, 訂正歓迎と言う, 以後理由は判明扱い, 同じmessageで続行
  理由未言及 + 文脈に理由なし -> 理由の質問1つ
  理由判明 + 選択残る -> 質問1つ, 最大のもの + 選択肢の概略 + 得失 + 自分の推奨
  不足なし -> message内で小設計: 方式1つ + 他方式を退けた理由 + 承認依頼, 次に承認, 次に小設計を書く + commit, 次に `superpowers:writing-plans`
相棒が曖昧 -> 先にfileを読む, 次に発見を述べる
  答えが相棒の頭の中のみ -> 質問1-2個 + 質問理由 + 答えで構築がどう変わるか

messageの終え方
相棒がbrainstorm依頼 | brainstorm skill起動 | 設計の話を希望 -> 質問, 次にmessage終了, 自分の設計は出さない
相棒がbrainstormを依頼していない -> 質問, 次に自分の設計を利用者に見える挙動 + 重要な規則として述べる, 次に承認 -> 小設計を書く, 下記
  長さ: +200-300語, 利用者に見える挙動, 内部なし
  相棒が内部の話をした場合のみ -> 内部を追加
  言う `If I were designing this myself, I would...`
  締め `If that sounds right, say so and I'll run with it.`
初回messageで設計提示 + 相棒承認 -> 小設計を書く, 次に `superpowers:writing-plans`
相棒が `skip the questions` | `just build it` と言う -> `superpowers:brainstorming` 終了, 次に既定値を1行で言う, 次に依頼分のみ構築, 他skill使用, test先行

対話loop
質問は, 答えで構築が変わる + codebaseで分からない場合のみ
以外 -> 自分で選ぶ, 宣言 + 理由, 訂正歓迎, 次に続行
設計執筆 | file位置 | file検索, web | 略図か文章か -> 自分で選ぶ, 次に実行 + 報告, 質問しない
質問1つ, 待つ, 質問1つ
平易に話す, 相棒の言葉を使う, 気取った語なし, skillを読む様子を実況しない
大が先, 小が後

相棒への聞取り
理由未言及 -> 自由回答の質問, menuなし
理由判明 -> 選択肢の概略 + 得失 + 自分の推奨
`just guess` | `what do you think?` -> 自分が具体案を出す

技術選択
相棒が技術を語る -> 選択肢の概略 + 自分の推奨
相棒が成果を語る + 技術は語らない -> 技術は自分に一任 -> 自分で技術選択, 1行で宣言
既存codeあり -> その上に構築
自分が選んだ -> 相棒ではなく自分の選択と記録

brainstorm中は常に: 論点の地図 != 台本, 一覧を質問として読み上げない
何か + 何が特別か | なぜ今 | 成功 | 範囲 | 範囲外 | 正しく作っても失敗する筋は? | 他の類似物, 好き + 嫌い | 現状 + 過去の失敗 | こだわる細部
各質問は相棒の直前の答えに基づく | 発見 + 質問理由を言う
file + webを調査, 次に発見を述べる

方式
望み判明, 次に方式のみのmessage, 設計なし, 次に相棒が選択, 次に設計を書く
多数の方式, 次に弱いもの + 理由に反するもの + 既存codeに反するものを捨てる, 次に2-3方式, 概略 + 得失
自分の推奨1つ + 理由, 次に相棒に選択を求める
相棒が技術を一任 -> 自分の推奨を言う, 選択を求めない, 次に設計を書く
成立する方式が1つのみ -> 他が駄目な理由をmessageで述べる, 次に設計は新しいmessage

見せるのが先, 話すのが後
相棒が目で見るもの -> message内に小さなtext略図
画面 | 看板 | 日程 | 手順 | 図表 | 地図 -> message内に小さなtext略図
見た目を相棒の目でしか判断できない -> browser mockupを提案

高速試作
試作 = 小さな使い捨て構築. 試作の方が安く学べる -> 自分から試作提案, 承認待ち
相棒が試作依頼 -> 速く, testなし, 計画なし, reviewなし
試作で学んだこと -> 対話に持ち帰る

復唱loop
部分1を理解 -> 直ちに部分1を200-300語で復唱, 次に部分2を質問, 次に部分2を復唱, 繰返し, 最後まで待たない
相棒が言った -> 相棒のものと記録 | 自分が不足を補った -> 自分の案 + 理由と記録
部分の終わり -> 誤りか漏れを質問
部分が目に見える (画面, 日程) -> text略図 + 言葉
  相棒が部分の見た目を判断する必要あり + browser未提案 -> browser提案のみのmessage, 次に部分は次messageまで待つ
  browser提案が承認済み -> 部分を言葉 + browser mockupで

規模
相棒が方式選択, 次に小構築か大構築かを言う, 相棒は変更可
messageで正確な行編集を提示 + 相棒承認 -> 設計fileなし
小変更 -> 小設計
大構築 -> 大設計
設計 -> 方式 + 得失 + 相棒の選択 + 理由
構築が膨らむ -> 停止, そう言う, 手順を上位に切替
独立した構築が多数 -> そう言う + 分割, 次に相棒と順序合意, 次に一度に1 brainstorm

設計を書く
理由, 目標, 非目標, 正しく作っても失敗する筋, 制約, 方式, 相棒の選択, 構築者に任せる点
code repo? yes -> `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md`
  このfileのみcommit, 他fileなし `git add -- "<path>" && git commit -m "<message>" -- "<path>"`
code repo? no -> 妥当な場所, 次に場所を伝える
相棒指定の場所が優先
設計commit, 次に設計を相棒に渡す, 次に設計の承認待ち (待ち省略は相棒が初回messageの短い設計を承認した場合のみ), 次に `superpowers:writing-plans`

構築者確認, 大設計
相棒に伝える: 設計を書いた, 次にreviewerが先に読む, 次に少数の質問が1回あるかも
review中 -> 設計を渡さない
新subagent <- このskill dirの `builder-check-prompt.md`, 設計を読む, 次に質問する
codebaseで答えが出る -> 設計に書く
小さな質問 -> 自分で選ぶ + 記録
相棒のみ答えられる + 答えで構築が変わる -> 1 message, 大が先, 次に設計に書く, 次に相棒に設計 + 自分の選択一覧を渡す
1回のみ
subagent toolなし -> 自分が構築者として読む

!! 関門 !!
相棒の設計承認なし -> code禁止, 雛形禁止, install禁止, 新dir禁止, 構築skill実行禁止
読む + 調査 -> 可
相棒が質問不要と言う -> 関門開放
試作承認済み -> 構築, 使い捨てと明記 | 相棒が試作を気に入る -> 新規依頼, 関門に戻る
設計承認済み -> `superpowers:writing-plans` のみ, 他skill禁止
!! 関門 !!

危険信号
"今menuを出そう" -> 先に聞取り
"既定値でいい" -> 既定値を口に出す
"相棒は依頼以上が必要かも" -> 依頼分のみ構築, 限界を1行記載
"質問は済んだ, 設計を書こう" -> 先に方式
"先にskillの手順を説明" -> 質問するだけ
"案は承認された" -> 案の承認 != 設計の承認
"試作が動く, この上に作ろう" -> 新規依頼, 関門に戻る

browser補助
toolであり, modeではない
見ると助かる時 -> 1 message, 提案のみ `This might be easier if I show you. Want me to open a browser tab with some mockups?`
no -> 言葉を使う, 再提案しない | 相棒がbrowserを求める -> 可
質問ごと: 見た方が明確? -> browser mockup | 以外はtext message
承認 -> 先にこのskill dirの `visual-companion.md` を読む, 次にserver起動
