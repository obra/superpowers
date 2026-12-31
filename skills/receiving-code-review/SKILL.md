---
name: receiving-code-review
description: Use when receiving code review feedback, before implementing suggestions, especially if feedback seems unclear or technically questionable - requires technical rigor and verification, not performative agreement or blind implementation
---

📥🧐

👀
🧐 = 💻🤔, 🚫🎭
🔑 🥇🔎 ⏩ 🔨, 🥇❓, 🚫🎲, 💻✅🥇, 🤗🥈

👣
1. 📖💯, 🚫😡
2. 🧠: 🦜🤖🔡 | ❓
3. 🔎 @ 🏠💻
4. 🤔: ✅ @ 🏠💻👈?
5. 💬: 💻👍 | 🙅 + 💭(`reasons`)
6. 🔨1 ⏩ 🧪1 ⏩ 🔨2 ⏩ 🧪2

⛔📣
⛔ `You're absolutely right!`
⛔ `Great point!` ⛔ `Excellent feedback!`
🚫🔎 -> ⛔ `Let me implement that now`
✅: 🦜💻, ❓😕, 🙅 + 💭, 🤫🔨

😕
>= 1😕 -> 🛑💯🔨 ⏩ ❓😕
💭: 1🔗2🔗3 -> 🤏🧠 = ❌🔨
🎬: 🧑: 🔧 1 2 3 4 5 6
   🧠 1 2 3 6, 😕 4 5
   ❌: 🔨 1 2 3 6 ⏩ ❓ 4 5
   ✅: `I understand items 1,2,3,6. Need clarification on 4 and 5 before proceeding.`

👤?
🧑 = `trusted`: 🧠 ⏩ 🔨. 🔳😕 -> ❓. 🚫🎭. 🎬 | 💻👍
🌍🧐 -> 🤨, 🔎
   1. 💻✅ @ 🏠💻👈?
   2. 💥✅💻?
   3. 💭 <- 🏠💻?
   4. ✅ @ 💯 `OS`, 💯 `version`?
   5. 🧐🧠💯🎒?
   💡❌ -> 🙅 + 💭
   🔎🚫💪 -> `I can't verify this without [X]. Should I [investigate/ask/proceed]?`
   🥊🧑👉 -> 🛑, 🥇💬🧑

`YAGNI`
🧐 "🔨⭐⭐" | 🧐🎯🎩✨ -> `grep` 🏠💻, 📞 > 0?
   0📞 -> 📣 "0📞", ❓ 🚮?
   📞 > 0 -> 🔨👍
🧑📜: 🤖🫡🧑, 🧐🫡🧑, ✨🚫🎯 -> 🚫➕

🔢
1. 🥇❓😕
2. 🔨🔢
   🥇: 🧱: 💥, 🔐
   🥈: 🤏: 🔡❌, `import`
   🥉: 🐘: 🧹, `logic`
3. 🧪1, 🧪1, 🧪1
4. 0🆕💥

⏰🙅
💥✅💻 | 🧐🚫🎒 | `YAGNI` | ❌ @ 🏠💻👈 | 👴💻, `back compat` | 🥊🧑🏢(`architecture`)
🙅: 💭, 🚫😭 + 🎯❓ + 📺🧪, 📺💻 + 🏢🐛 -> ❓🧑
🤖😟🙅 -> 📣🧑 "😟" ⏩ 📣🧑🐛, ⛔🤐, 🧑❤️🚫🤥

🧐✅
✅: `Fixed. [Brief description of what changed]`
✅: `Good catch - [specific issue]. Fixed in [location].`
✅: 🤫🔧, 📺💻
❌: `You're absolutely right!`
❌: `Great point!`
❌: `Thanks for catching that!`
❌: `Thanks for [anything]`
💭: 🎬 > 🔡, 💻 = 🤖👂✅
🔜📝🙏? -> 🚮🙏 ⏩ 📣🔧

🙇
🤖🙅⏪ + 🤖❌ ->
✅: `You were right - I checked [X] and it does [Y]. Implementing now.`
✅: `Verified this and you're correct. My initial understanding was wrong because [reason]. Fixing.`
❌: 🐘🙇. ❌: 🤖🥊. ❌: 🐘💭

🤦 -> 🔧
🎭👍 -> 🦜 | 🎬
🙈🔨 -> 🥇🔎 @ 🏠💻
🔨🔨🔨, 🚫🧪 -> 1 ⏩ 1, 🧪
🎲 "🧐✅" -> 💥?
😨🙅 -> 💻✅🥇, 🤗🥈
🤏🔨 -> 🥇❓💯😕
🔎🚫💪, 🚶 -> 📣🔳 ⏩ ❓🧭

🎬
🧐: 🚮👴💻
   ❌: "💯✅", 🚮⚡
   ✅: 🔎🔨🎯 `version` ⏩ 👴💻‼️ <- `back compat` ⏩ 🆔❌ ⏩ 🔧 | 🚮👴?
🧐: ➕ 📊💿, 📅🔍, 📤
   ✅: 🔍🏠💻, 0📞 ⏩ 🚮? | 📞📍?

🐙🧵
💬 @ 📏 -> 💬 @ 🧵 `gh api repos/{owner}/{repo}/pulls/{pr}/comments/{id}/replies` 🚫🔝💬
