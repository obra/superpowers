---
name: dispatching-parallel-agents
description: Use when facing 2+ independent tasks that can be worked on without shared state or sequential dependencies
---

並列subagent

概要
task -> subagent, 隔離context <- 自分が作る正確なcontext
自分 -> subagent: 目標 + contextを書く, chat履歴は決して渡さない !!
subagentが作業 -> 自分のcontextは空いたまま
独立した失敗 -> 並列subagent, 1つずつ = 時間の無駄
核心: 1 subagent = 1問題領域

使う時?
失敗が複数?
  yes -> 独立?
    no, 関連 -> 1 subagentが全部調査
    yes -> 並列実行可能?
      yes -> 並列subagent
      no, 共有状態 -> subagentを1つずつ

yes: 3+ test fileが失敗, 根本原因が別
yes: 複数subsystemが故障, 独立
yes: 各領域が他を見ずに理解可能
yes: 共有状態なし
no: 関連する失敗, 1つ直すと他も直るかも. no: system全体の視点が必要. no: subagentが衝突

手順
1. 領域 <- 失敗を分類
2. subagentのtask: 範囲, 1 test file | 1 subsystemのみ + 目標 + 制約 `Don't change other code` + 出力
3. 1 message: 領域ごとに1 `general-purpose` subagent, 全て並列
   1 messageに1 subagent, 次に次のもの = 直列
4. 回収: 全報告を読む, 次に同一fileの二重編集, 競合を確認, 次に全test, 次に統合

良いsubagent prompt
範囲: 1領域
context: 必要なもの全部
出力: 何を返すか明記

例
subagent <- 失敗test 3つを修正, file path
  1. test名 + 期待 + 失敗内容
  2. test名 + 期待 + 失敗内容
  3. test名 + 期待 + 失敗内容
  おそらくtiming, 競合状態
  手順: testを読む, 次に根本原因を探す (timing? bug?), 次に修正
    恣意的なtimeout -> eventを待つ
    本物のbug -> bug修正
    codeの挙動を意図的に変更 -> testの期待値を修正
  timeoutを延ばさない, 本物のbugを探す
  返す: 根本原因 + 修正を報告

失敗例
悪: "全test直して" -> subagentが迷子 | 良: 範囲を1 fileの修正に
悪: contextなし -> subagentがどこ?と聞く | 良: error文 + test名
悪: 制約なし -> subagentが全部refactor | 良: 本番code禁止, testのみ
悪: 出力が曖昧 -> 何が変わった? | 良: 根本原因 + 変更を報告

使わない時
関連する失敗, 1つ直すと他も直るかも -> 先に一緒に調査
system全体の視点が必要
何が壊れたか不明 -> 先に調査, 並列subagentなし
subagentがfile共有 | subagentが資源共有 -> 衝突

実例
大refactor, 次に3 fileで6失敗
3失敗のfile: timing. 2失敗のfile: toolが実行されない. 1失敗のfile: 件数が0
判断: 領域は独立
subagent 1 -> timeoutをeventに置換
subagent 2 -> thread IDの位置を修正
subagent 3 -> tool完了を待つ
統合: 競合なし, 全test合格

事後検証
1. 報告を読む, 何が変わった?
2. 同一fileの二重編集, 競合?
3. 全test
4. 作業を抜取り確認, subagentは同じ失敗を繰返すため
