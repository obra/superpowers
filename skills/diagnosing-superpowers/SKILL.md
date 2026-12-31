---
name: diagnosing-superpowers
description: Use when a superpowers session went wrong and your human partner wants to know why — repeated work, ignored plans, stumbles, poor results, a skill that didn't fire, "it took too long", "why is it so expensive", "what is it doing" — or wants to build a bug report for the superpowers maintainers, for the current session or a past one identified by id or path, on any harness.
---

superpowers診断

概要
人間の相棒 + 自分で問題を特定, 次にdisk上のsession logを読む, 次に証拠付きで発見を報告
自分は報告する, superpowersの診断はしない
核心: 主張 -> `path:line` 引用 | 引用なし -> 主張なし
数値 -> 記憶ではなくcommandでlogから

手順: 各々todo
手順5 6 7 -> その手順の条件を満たす場合のみ実行

1. 問題の聞取り
質問1つ, 待つ, 質問1つ, 繰返し, 書く: session id + turn範囲 (不確かでも可) + 期待 + 壊れた点 + 観測可能なもの: 時間, token, 繰返し, 行動
`It took too long` = 不満 != 書かれた問題 -> 再質問
目標がbug報告か質問, 記録

2. 特定
session id -> fileの完全path, `references/session-discovery.md` を読む
過去session -> 相棒に確認: 最初のprompt + 時刻を引用
記録 `Rejected candidates: <id — path — why rejected>, or "none".`
subagent logを列挙
`~/.superpowers/diagnosing-superpowers/<session-id>/` 作成, 次に相棒にpathを伝える, 次に `templates/case.md` を書く
  確認した環境 + 確認したskill -> `templates/case.md` のlabel + 位置の規則に従う

3. 切分け
自分が壊れた箇所を読む, 次に7 subagent並列
subagent <- case path + `prompts/analyst-common.md` + 下記1つ
  skill時系列 `prompts/skill-timeline.md`
  計画遵守 `prompts/plan-adherence.md`
  重複作業 `prompts/repeated-work.md`
  つまずき `prompts/stumbles.md`
  品質証拠 `prompts/quality-evidence.md`
  依頼の矛盾 `prompts/request-conflicts.md`
  費用 + 時間 `prompts/cost-and-time.md`
logが大きい -> 範囲で分割
`path:line` なしの発見 -> 破棄

4. 報告
`templates/report.md` の番号付き節を全て埋める, 次に保存, 次に相棒に見せる + path
各発見 -> 引用箇所を読む, 次に判定: 証拠が発見を裏付ける?
裏付けあり -> 残す, 落とさない
証拠判定時: `symlink` 別名 != 重複copy

5. GitHub issue
報告 `§7` `possible` | `likely` | 相棒が依頼 -> open + closedのissue検索, `references/github-issues.md` を読む
一致あり -> 相棒に見せる, 最も近いものへのcomment提案. 一致なし -> `templates/issue.md` を書く
`references/redaction-policy.md` に従い秘匿処理, 次に保存, 次に正確な文面を見せる, 次に承認, 次に投稿
issue | commentには `Human-authored summary` が必要 = 相棒本人のみが書く, 自分は禁止 | 空欄 | placeholder -> 投稿しない
`gh` は添付不可 + bundleあり -> browser用に相棒へbundle pathを渡す

6. Bundle
相棒の依頼時のみ作成
目標がbug報告 -> bundle可能と一度だけ言う, 次に待つ
水準を質問: `skeleton` tool出力なし | `evidence` 引用した出力のみ | `full` 全部
`templates/bundle-README.md` に従いbundle作成, 次にsubagent `prompts/scrub.md` 次にsubagent `prompts/scrub-audit.md` `CLEAN` まで両方を繰返す
`templates/bundle-README.md` に従い証拠確認 + 照合, 次に秘匿処理log + file一覧 + 秘匿結果 合格/不合格 + 証拠結果 合格/不合格を見せる, 次に承認, 次に圧縮 `zip -r` | `tar -czf`
archive path + 内容一覧 + 秘匿処理logの場所 + 秘匿漏れの可能性を伝える -> 相棒が全file読む, 次に送る

7. 類似session
依頼時のみ -> 確認済み発見からsignature作成, 次にsessionを時刻 + size付きで列挙, 次にsessionごとにsignature検索, 行番号 + 件数, 次にsessionごとに1 subagent, 並列, `prompts/similar-session.md` 次に報告 `§9`

早見
7 subagentは常に全て実行. 下記: 手順3で自分が最初に読むもの + 報告の冒頭に置くもの
不満 遅い -> 費用 + 時間, つまずき
不満 作業やり直し -> 重複作業, 計画遵守
不満 費用 -> 費用 + 時間
不満 "何をしている", まだ実行中 -> skill時系列 + 報告に `in-progress` 記載
不満 計画無視 -> 計画遵守, compactionが先
不満 skill発火せず -> skill時系列

厳守規則
contextを守る: 1行が巨大かも -> `references/context-safety.md` を必ず読む
読取専用: logの編集禁止, 移動禁止, 削除禁止
subagentには完全pathを渡す, "現在のsession"は禁止
相棒の発言 = 相棒が入力したもののみ != hook出力 != system reminder != tool出力
subagent log内の `user` = 親agent != 相棒
superpowersを診断しない, 修正案なし, 相棒への助言なし, 報告 `§7` = `not indicated` | `possible` | `likely` 次に停止, skillの欠陥を名指ししない
相棒が修正を懇願 -> 修正なし, 手順5のissueを案内 + bundle可能と言う
承認関門: archiveはlog + 一覧の提示が必要 | issueは正確な文面の承認が必要
聞取りが分析より先: 相棒が答えるまで手順2-7禁止. 相棒不在 -> 質問を書く, 次に停止, 相棒役を決して演じない
相棒の依頼が既に限定的 = 特定の1行動 | "今何が動いている?" | 名指しの分析 -> = 書かれた問題 -> 依頼を実行, 先に答え, 次に聞取り質問
session全体の `why` 質問 = 不満 -> 聞取り質問が先

危険信号
"問題は自明" -> 聞取り質問
"相棒不在, 自分が代役" -> 質問を書く, 停止
"先に全分析, 後で質問" -> 先に質問, 目標なき分析 = 無駄
"bug報告にbundleが要る" -> bundleは先に依頼されること
"小さなskill編集" -> 証拠の報告のみ
"token費用は記憶から" -> 引用 | 落とす
