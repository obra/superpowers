---
name: writing-skills
description: Use when creating new skills, editing existing skills, or verifying skills work before deployment
---

skill作成

概要
核心: skill作成 = 文書のRED GREEN REFACTOR
個人skill dir `~/.claude/skills/` <- `Claude Code` | `~/.agents/skills/` <- `Codex` `Copilot CLI` `Gemini CLI`
`../using-superpowers/references/gemini-tools.md` を読む <- `Gemini CLI`
subagentを圧力test, 次に失敗を見る, 次にskillを書く, 次に合格を見る, 次に抜け穴をREFACTOR
subagentの失敗を見ていない -> skillが正しいことを教えるか不明
先に `superpowers:test-driven-development` の理解必須
公式best practice `references/anthropic-best-practices.md`

skillとは?
skill = 参照, 技法, pattern, tool, 再利用可能
skill != 一度の出来事の話

TDD <-> skill
test <-> subagent圧力test
code <-> skill file
RED <-> skillなしでsubagentが規則を破る
GREEN <-> skillありでsubagentが規則に従う
REFACTOR <-> 抜け穴を塞ぐ, まだ従う
test先行 <-> 基準test先行
失敗を見る <-> 言い訳を逐語記録
最小code <-> その言い訳を狙うskill
合格を見る <-> 従うことを確認
loop <-> 新しい言い訳 -> 塞ぐ -> 確認

作る時
yes: 意外な知見 | 複数projectで再発 | 広い | 他者に役立つ
no: 一回限り | 他に良い文書あり | このrepoのみ -> repoのagent指示へ | 機械で確認可能 -> 自動化

種類
技法: 行う手順
pattern: 考え方
参照: 文書, API

dir
```
skills/
  skill-name/
    SKILL.md
    supporting-file.*
```
必須 `SKILL.md` 任意 `supporting-file.*`
平坦な名前, 検索可能
file分割 <- 重い文書, 100+行 | 再利用tool
inline維持 <- 核心の考え | code < 50行 | 残り

SKILL.mdを書く
`description` = `Use when...` 使う時のみ, 手順なし, 理由: subagentはdescriptionを読む -> skillを飛ばす
`name` 編集 | `description` 編集 | SKILL.mdが大, 分割 -> 先に `references/discovery.md` を読む
flowchart -> 先に `references/flowcharts.md` を読む

code例
優れた例1つ > 凡庸な例多数
test -> `TypeScript` | `JavaScript`, debug -> `Shell` | `Python`, data -> `Python`
良: 完全, 動く, commentが理由を言う, 実際の事例, 明確なpattern, 流用しやすい
悪: 5+言語. 悪: 穴埋めtemplate. 悪: 作為的な例

配置
SKILL.mdのみ <- 全部収まる, 小
SKILL.md + tool <- 再利用code
SKILL.md + references + tool <- 重い文書
tool実行 良: `bash scripts/tool.sh` 良: `node scripts/tool.js` 悪: `scripts/tool.sh` 理由 `Permission denied`

鉄則
!! 失敗するtestなし -> skill禁止 !!
新skill + skill編集
skillが先, testが後 -> 削除, 最初から
testなしの編集 -> 違反
例外なし: 小さな追加も, 新節も, 文書編集も不可, 参考に残さない, test中に流用しない, 削除 = 削除

skill種類別test
規則skill -> quiz? 圧力下で実行, 時間 + 埋没費用 + 疲労, 言い訳を塞ぐ -> 成功: 最大圧力下で従う
技法skill -> 適用できる? 変種? 不足? -> 成功: 新事例で動く
pattern skill -> 認識? 適用? 反例? -> 成功: 使う時 + 使わない時を知る
参照skill -> 見つける? 適用? 不足? -> 成功: 見つける + 正しく使う

言い訳
"skillは明確" -> 自分に明確 != subagentに明確, test
"ただの参照" -> 参照にも不足あり, 検索をtest
"testは大げさ" -> testなし = 壊れる, 15分が数時間に勝る
"問題が出る -> 次にtest" -> 先にtest
"testは退屈" -> 本番bugはもっと悪い
"自信がある" -> 自信 = 壊れる
"読んだ, 十分" -> 読む != 使う
"時間がない" -> 後でもっと時間がかかる
いずれか -> test, 次にdeploy, 例外なし

形を失敗に合わせる
圧力下で規則を破る -> 良: 禁止 + 言い訳 + 危険信号, `references/bulletproofing.md` を読む | 悪: 柔らかい助言
出力の形が誤り -> 良: recipe, 部品を順番に | 悪: 禁止事項の一覧
出力に部品欠落 -> 良: REQUIRED欄付きtemplate | 悪: 文章での念押し
挙動が条件次第 -> 良: 観測可能な条件 -> 行動 | 悪: 常に + 例外
理由: 禁止事項 -> 交渉される | recipe -> 交渉の余地なし
曖昧な例外禁止. 例外 -> 観測可能な条件 -> 行動
制限 `This limit doesn't apply to code blocks` -> code blockが黙って害を受ける -> 制限がcode blockに決して触れないよう再構成

防弾化
基準test: 圧力下でsubagentが規則を破る -> 先に `references/bulletproofing.md` を読む: 抜け穴を塞ぐ, 精神 vs 文言, 言い訳, 危険信号一覧

skillのRED GREEN REFACTOR
RED subagent, 圧力, skillなし -> 記録 何を選んだ? 言い訳は逐語で? どの圧力?
GREEN それだけを狙う最小skillを書く, 次に同じscenario + skill -> 従う
REFACTOR 新しい言い訳 -> 塞ぐ, 防弾まで繰返す
挙動を形作るskill -> 先に文言をmicro-test | 純粋な参照skillのみ -> micro-test省略
  1. 第1 生API呼出, 第2 APIなし -> 単発subagent = 新context 1つ
     system prompt <- 実環境でのskill全文, 断片ではなく
     user message <- 誘惑するtask
  2. skillなし対照必須, 失敗なし -> 停止, 書かない
  3. 文言ごとに5+回実行, 1回は嘘をつく
  4. flag該当を全て手で読む, 自動集計は嘘をつくため <- templateの反響 + 引用された悪例
  5. ばらつき測定: 全て同じ = 良 | 散らばる -> 先に形を締める, 言葉を足す前に
micro-test != 圧力test
`references/testing-skills-with-subagents.md` を読む

anti-pattern
悪: 1 sessionの話, その事例にしか合わないため
悪: 多言語, 凡庸で保守困難なため
悪: flowchart内のcode, copyできないため
悪: label `step1` `step2`, 意味がないため

次のskill前に停止
skillを書いた -> 停止, checklist完了 + deploy必須
skillの一括作成禁止, 検証関門前の次skill禁止, testを飛ばさない
testなしskill = testなしcode

checklist, 必須, 各[ ] = todo
RED
[ ] 圧力scenario | 規則skill -> 各scenarioに3+圧力を混ぜる: 時間, 埋没費用, 疲労
[ ] skillなしで実行, 全て逐語記録
[ ] 言い訳のpatternを見つける
GREEN
[ ] `name` 小文字, 数字, hyphen可. 大文字禁止, 先頭hyphen禁止, 末尾hyphen禁止, 連続hyphen禁止, = dir名, <= 64
[ ] `name` 必須 + `description` 必須, `https://agentskills.io/specification` を読む
[ ] `description` <= 1024
[ ] `Use when...` 具体的
[ ] 三人称で書く
[ ] 検索keyword
[ ] 概要に核心の考え
[ ] REDで見た失敗を直す
[ ] 形が失敗に合う
[ ] 挙動を形作るskill -> 文言をmicro-test, 対照, 5+回実行を手で読む | 純粋な参照skillのみ -> `N/A`
[ ] codeはinlineかlink
[ ] 優れた例1つ
[ ] skillありで実行, 従う
REFACTOR
[ ] 新しい言い訳を探す
[ ] 規則skill -> 言い訳への反論を追加
[ ] 言い訳表
[ ] 危険信号一覧
[ ] 防弾まで再test
品質
[ ] 小flowchart <- 判断が自明でない場合のみ
[ ] 早見
[ ] 失敗例一覧
[ ] 物語なし
[ ] 追加file <- tool | 重い文書のみ
deploy
[ ] commit, 次にforkあり? -> forkへpush
[ ] 広く役立つ? -> PR検討

skillの見つけ方
1. 問題, 次に 2. skillのdescription検索, 次に 3. skill発見, 次に 4. 概要が合う? 次に 5. 早見を読む, 次に 6. 例をload, 構築
keywordは早く + 頻繁に
