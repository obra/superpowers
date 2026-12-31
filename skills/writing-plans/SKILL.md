---
name: writing-plans
description: Use when you have a spec or requirements for a multi-step task, before touching code
---

計画作成

概要
実装者は新任, codebase未見, 設計未見 -> file + 名前, interface + 正確な値 + testを書く
実装者はcodeが得意 -> 全codeは書かない
小task, DRY, YAGNI, TDD, 頻繁にcommit
開始時に宣言 `I'm using the writing-plans skill to create the implementation plan.`
既にworktree内 -> それは計画作成時ではなく計画実行時に `superpowers:using-git-worktrees` が作ったもの
保存先 `docs/superpowers/plans/YYYY-MM-DD-<feature-name>.md` | 人間の相棒指定の場所が優先

範囲?
仕様に独立部分あり -> 相棒に伝える, 分割提案? 部分 = 計画, 部分 = 計画, 黙って分割しない
各計画 = 動く, test可能

file構成
先にfile割当: 新規 | 編集 + 目的
file = 目的1つ, 明確な境界, 明確なinterface
大fileより小file
一緒に変わる -> 一緒に置く, 層ではなく目的で分割
既存code -> そのpatternに従う, 大fileを黙ってrefactorしない
編集するfileが巨大 -> 計画 + 分割可

taskの大きさ
task = 小 + 固有のtest周期 + review関門
準備, 設定, 雛形, 文書 -> 必要とするtaskに含める
分割 <- reviewerが一方のtaskを却下し他方を合格にしうる箇所のみ
task終了 -> test可能な成果物

手順の大きさ: 1行動 + 確認
失敗するtestを書く, 次に実行, 失敗, 次に最小code, 次に実行, 合格, 次にcommit

計画header 必須, 逐語
```markdown
# [Feature Name] Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** [One sentence describing what this builds]

**Architecture:** [2-3 sentences about approach]

**Tech Stack:** [Key technologies/libraries]

**Spec:** [path to the spec/design doc this plan implements — the plan
argues from the spec, so the spec travels with it; executors read both]

## Global Constraints

[The spec's project-wide requirements — version floors, dependency limits,
naming and copy rules, platform requirements — one line each, with exact
values copied verbatim from the spec. Every task's requirements implicitly
include this section.]

## Review Focus

[The five input classes or failure modes the spec implies but no task's
tests exercise that are most likely to bite a person using this software
— one line each, naming the input or condition and the behavior a
reasonable person would expect, most likely first. The spec is a vision
document: it says what the software must do, not everything it will
meet, and its silence on an input is not permission for that input to
break the program. Write the list here, once, with the spec in front of
you. Then, for each line, add the test that pins it to the task that
owns the code, in that task's own step style.]

---
```

task template, 逐語
````markdown
### Task N: [Component Name]

**Files:**
- Create: `exact/path/to/file.py`
- Modify: `exact/path/to/existing.py`
- Test: `tests/exact/path/to/test.py`

**Interfaces:**
- Consumes: [what this task uses from earlier tasks — exact signatures]
- Produces: [what later tasks rely on — exact function names, parameter
  and return types. A task's implementer sees only their own task; this
  block is how they learn the names and types neighboring tasks use.]

- [ ] **Step 1: Write the failing test**

```python
def test_specific_behavior():
    result = function(input)
    assert result == expected
```

- [ ] **Step 2: Run test to verify it fails**

Run: `pytest tests/path/test.py::test_name -v`
Expected: FAIL with "function not defined"

- [ ] **Step 3: Implement `function(input: InputType) -> ResultType` in `exact/path/to/file.py`**

One line on the approach when the signature and the test leave a choice
(which library call, which data structure); a code block only for an
algorithm they do not determine.

- [ ] **Step 4: Run test to verify it passes**

Run: `pytest tests/path/test.py::test_name -v`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add tests/path/test.py src/path/file.py
git commit -m "add specific feature"
```
````

手順の内容
手順OK = 実装者にできる正しいことが1つのみ
完全に明確, 完全に長くではない
test手順: test名 + codeのassert + 正確な値
code手順: signature + file + 正確な値, 全codeなし
  signature, testで定まらないalgorithm | 仕様の逐語文のみ -> 全code
確認手順: command + 期待出力
他task参照: interfaceを示す, 写さない
計画 = 決定. 計画がcodeより長い -> 誤り
禁止 `TBD` 禁止 `handle edge cases` 禁止 `add appropriate validation` 禁止 `write tests for the above` 未定義の名前禁止

自己review: 自分のみ, subagentなし
1. 仕様網羅: 仕様の各行 -> task? 不足を列挙
2. 手順確認: 手順 -> 正しいことが1つのみ
   計画行 -> 決定0 = 穴 -> 修正
   全code <- signature, testで既に定まる = 書写し -> 削る
3. 名前 = 名前, signature = signature. task 3 -> task 7で違う -> bug
4. 狙いreview: 仕様が失敗しうる全ての筋 -> 各々どのtaskがtest?
   testなし -> 人を害する上位5つ -> `Review Focus` + test -> 担当task
   `Review Focus` 0行 = 見た, 0件 != 見ていない
5. 長さを量る: 計画が仕様の何倍も長い | code blockが計画の大半 -> code -> signature + test名 + `assert` 次に手順 -> まだ正しいことが1つのみ?
問題 -> 修正, 続行, 再reviewなし. taskのない仕様 -> task追加

引渡し
保存, 自己review, 次に相棒が読む計画のlink
相棒が実行方法を既に言った? 自分の推測 != 相棒の発言
yes -> 計画の承認待ち, 次に相棒が言った方法で構築
```
Plan complete and saved to `docs/superpowers/plans/<filename>.md`. Please review the plan. Does it capture what you want?
```
no -> 計画の承認 + 実行方法の選択待ち, 次に構築
```
Plan complete and saved to `docs/superpowers/plans/<filename>.md`. Please review the plan. Which execution approach would you prefer?

- **Subagent-driven** - A fresh subagent implements each task and a fresh reviewer checks it before the next one starts, then a whole-branch review at the end. Most thorough; costs a fresh context per task and per review.
- **Native** - I implement every task myself in this session, the way this harness runs work, then one fresh reviewer on the most capable model checks the whole branch. Cheapest and fastest; no independent review until the end. Runs well with a mid-tier session model, since the plan carries the design.

For this plan I recommend <one of the two>, because <one sentence from the plan: how much the tasks depend on each other's interfaces, how many there are, what a shipped mistake would cost>. Does the plan capture what you want, and which approach should we use?
```
相棒がsubagent選択 -> 必須 `superpowers:subagent-driven-development`
相棒がnative選択 -> 必須 `superpowers:executing-plans`
