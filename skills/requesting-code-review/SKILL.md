---
name: requesting-code-review
description: Use when completing tasks, implementing major features, or before merging to verify work meets requirements
---

🙋🧐

🧐🐝(`subagent`) ⏩ 🐛🛑, 🚫🐛📈
🧐 <- 📝🎒, 🚫💬⏪
🔑 🧐⚡, 🧐🔁

⏰
‼️: 🐘✨🏁 -> 🧐
‼️: 🥇🧐 ⏩ 🤝 -> `main`
👌(`optional`): 😵 -> 🧐 = 🆕👀
👌: 🥇🧐 ⏩ 🧹💻
👌: 🐘🐛🔧🏁 ⏩ 🧐
🏃📋 -> 🫡🎓🧐👣, 👇
  `superpowers:subagent-driven-development` 1🧩 = 1🧐 `task-reviewer-prompt.md` ⏩ 🔚: 1🧐💯🌿 `code-reviewer.md`
  `superpowers:executing-plans` 💯🧩 ⏩ 🔚: 1🧐💯🌿 `code-reviewer.md`
  🧩🏁 -> 🚫➕🤖🧐

👣
1. 💾🆔
```bash
BASE_SHA=$(git rev-parse HEAD~1)
HEAD_SHA=$(git rev-parse HEAD)
```
💾💾💾 = 💯🌿 -> `BASE_SHA` = `git merge-base origin/main HEAD` != `HEAD~1`

2. 🐝 `general-purpose` <- `code-reviewer.md` 📝⬜
   `[DESCRIPTION]` 🔨🏁
   `[PLAN_OR_REQUIREMENTS]` 📋, 📐
   `[BASE_SHA]` 🛫
   `[HEAD_SHA]` 🔚

3. 🎬 <- 🧐
   `Critical` -> 🔧⚡
   `Important` -> 🥇🔧 ⏩ 🚶
   `Minor` -> 📝🔜
   🧐❌ -> 🙅 + 💭(`reasons`) + 🧾

🙃
"🤖🧐🔄" -> 🔥🤖🎒 -> 🧐🐝📖🔄 ⏩ 🤖 <- 🚩 🚫➕
"🧐‼️💯💬⏪" -> 📝🎒, 🎯, 🚫💬⏪, 🧐👀🔨, 🚫👀🤖🧠

🚨
⛔: 🤏 | 👶 -> 🙈🧐
⛔🙈 `Critical`
⛔: `Important` 🔓 -> 🚶
⛔🥊✅🚩
🧐❌ -> 🙅 + 💻💭 + 📺💻, 📺🧪 = 🧾✅ + ❓🧐😕

📄⬜ `code-reviewer.md`
