---
name: using-superpowers
description: Use when starting any conversation - establishes how to find and use skills, requiring skill invocation before ANY response including clarifying questions
---

`<SUBAGENT-STOP>`
特定taskを持つsubagent -> `superpowers:using-superpowers` のみ省略
`</SUBAGENT-STOP>`

!! !! !!
skillが合う可能性が1%でもある -> 必ずそのskillを実行
skillがtaskに合う -> 選択の余地なし -> 必ずそのskillを実行
交渉不可, skill省略の言い訳不可
!! !! !!

核心規則
skillが合う | 人間の相棒がskillを求める -> 全ての返信と行動より先にskill実行
明確化の質問より先にskill, code調査より先, fileを見るより先
skill実行済み, 次に合わないと判明 -> やめて可
`plan mode` に入る直前 + brainstorm未実施 -> 先に `superpowers:brainstorming`, 次に `plan mode`
skill実行 -> `Using [skill] to [purpose]` と宣言, 次にskillに正確に従う
skillにchecklistあり -> 項目ごとに `todo`

順序
skillが多数 -> 第1 進め方を決めるprocess skill (`superpowers:brainstorming`, `superpowers:systematic-debugging` が最も一般的), 第2 構築skill
"新規に作る" -> 先に `superpowers:brainstorming`, 次に構築skill
"bugを直す" -> 先に `superpowers:systematic-debugging`, 次に領域skill

危険信号
次の考え -> 停止, 言い訳
"小さな質問だけ" -> 質問 = task, skill確認
"先にもっとcontextが要る" -> 質問より先にskill
"先にcodebase調査" -> 調査方法はskillが示す, 先に確認
"`git`, fileをちょっと見る" -> fileにchatの文脈はない, skill確認
"先に情報収集" -> 収集方法はskillが示す
"正式なskillは不要" -> skillが存在 -> 実行
"skillは覚えている" -> skillは変わる, 新版を読む
"taskではない" -> 行動 = task, skill確認
"skillは大げさ" -> 小 -> 大きくなる, skill実行
"先に1つだけ" -> 確認, 次に行動
"速い, 生産的な気がする" -> 規律なき行動 = 時間の無駄, skillが防ぐ
"考え方は知っている" -> 知る != skill実行, 実行する

harness
自分のharnessが下にある? yes -> その参照を読む | no -> 続行
`Claude Code` -> `references/claude-code-tools.md`
`Codex` -> `references/codex-tools.md`
`Pi` -> `references/pi-tools.md`
`Antigravity` -> `references/antigravity-tools.md`
`Hermes Agent` -> `references/hermes-tools.md`
`Muse` -> `references/muse-tools.md`

優先順位
第1 相棒の依頼 + 相棒の指示 `CLAUDE.md` `AGENTS.md` `GEMINI.md` `etc.` 次に第2 skill, 次に第3 自分の既定動作
相棒がskill不使用 | 手順不実施を明示した場合のみ -> 省略可
自分がskill不要と思う | 自分が手順不要と思う -> 省略しない
