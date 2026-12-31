---
name: diagnosing-superpowers
description: Use when a superpowers session went wrong and your human partner wants to know why — repeated work, ignored plans, stumbles, poor results, a skill that didn't fire, "it took too long", "why is it so expensive", "what is it doing" — or wants to build a bug report for the superpowers maintainers, for the current session or a past one identified by id or path, on any harness.
---

🔬🦸(`superpowers`)

👀
🧑+🤖 🐛🎯 ⏩ 📖💬🪵 ⏩ 📰🚩 + 🧾
🤖📰, 🤖🚫🔬🦸
🔑 📣 -> 🧾 `path:line` | 🚫🧾 -> 🚫📣
🔢 <- 🪵 <- 🏃$, 🚫🧠

👣: 💯📌
👣5 👣6 👣7 -> 🏃 `only if` 👣👈 "?" = ✅

1. 🎤🐛
1❓ ⏳ 1❓ 🔁, 📝: 💬🆔 + 💬🔢 (😕👌) + 🔮(`expected`) + 💥 + 👀: ⌛, 🪙, 🔁, 🎬
`It took too long` = 😡 != 📝🐛 -> ❓🔁
❓ 🎯 = 🐛📰? 📝❕

2. 🔍📍
💬🆔 -> 📄📍💯, 📖 `references/session-discovery.md`
⏪💬 -> ❓🧑👍: 📺 🥇💬🔡💯 + ⌛
📝 `Rejected candidates: <id — path — why rejected>, or "none".`
📃🐝🪵(`subagent`)
🆕📁 `~/.superpowers/diagnosing-superpowers/<session-id>/` ⏩ 📣🧑📍 ⏩ 📝 `templates/case.md`
  👀`env` + 👀🎓 -> 🫡 🔖📜 + 📍📜 @ `templates/case.md`

3. 🚑
🤖📖📍💥 ⏩ 7🐝👯
🐝 <- `case.md`📍 + `prompts/analyst-common.md` + 1👇
  🎓⌛ `prompts/skill-timeline.md`
  🫡📋 `prompts/plan-adherence.md`
  🔁🔨 `prompts/repeated-work.md`
  🤦 `prompts/stumbles.md`
  ⭐🧾 `prompts/quality-evidence.md`
  🙋🥊 `prompts/request-conflicts.md`
  💸+⌛ `prompts/cost-and-time.md`
🪵🐘 -> 🔪📏🔢
🚩 🚫 `path:line` -> 🚮

4. 📰
`templates/report.md` 📝💯🔢 ⏩ 💾 ⏩ 📺🧑 + 📍
1🚩 -> 📖🧾📍 ⏩ 🤔: 🧾 -> 🚩✅?
🧾 -> 🚩✅ -> 🚫🚮
🤔🧾: `symlink` 🔗 != 📄📄

5. 🐙
📰 `§7` `possible` | `likely` | 🧑🙋 -> 🔍🐙 🔓+🔒, 📖 `references/github-issues.md`
👬✅ -> 📺🧑, 💡💬 @ 👬🥇. 👬❌ -> 📝 `templates/issue.md`
🧼 <- `references/redaction-policy.md` ⏩ 💾 ⏩ 📺🔡💯 ⏩ 🧑👍 ⏩ 📮
🐙 | 💬 ‼️ `Human-authored summary` = 🧑📝 🚫➕. 🤖📝 | ⬜ | `placeholder` -> ⛔📮
`gh` 🚫💪📎 + 📦✅ -> 🧑 <- 📦📍 -> 🌐

6. 📦
🔨📦 `only if` 🧑🙋
🎯 = 🐛📰 -> 📣 1🔁 "📦👌" ⏩ ⏳
❓ `skeleton` 🚫🔩📤 | `evidence` 🧾📤 🚫➕ | `full` 💯
🔨📦 <- `templates/bundle-README.md` ⏩ 🐝 `prompts/scrub.md` ⏩ 🐝 `prompts/scrub-audit.md` 🔁2🐝 ⏳ `CLEAN`
🔎🧾 + 🔢=🔢 <- `templates/bundle-README.md` ⏩ 📺 🧼🪵 + 📃📄 + 🔐(✅ | ❌) + 🧾(✅ | ❌) ⏩ 🧑👍 ⏩ 📦 `zip -r` | `tar -czf`
📣 📦📍 + 📃 + 🧼🪵📍 + "🧼⬜🤞" -> 🧑📖💯📄 ⏩ 🧑📨

7. 👬💬
`only if` 🧑🙋 -> 🧬 <- 👍🚩 ⏩ 📃💬 + ⌛ + 🐘 ⏩ 1💬: 🔍🧬 -> 📏🔢 + 🔢 ⏩ 1💬 = 1🐝, 👯, `prompts/similar-session.md` ⏩ 📰 `§9`

⚡📖
‼️7🐝💯🏃. 👇 @ 👣3 = 🤖🥇📖 + 📰🔝
😡🐌 -> 💸+⌛, 🤦
😡🔁🔨 -> 🔁🔨, 🫡📋
😡💸 -> 💸+⌛
😡 "🎬⚡?", 🏃🚫🏁 -> 🎓⌛ + 📰📝 `in-progress`
😡🙈📋 -> 🫡📋, 🥇 `compaction`
😡🎓🚫🏃 -> 🎓⌛

‼️📜
🔒🎒: 1📏 = 🐘🤞 -> ‼️📖 `references/context-safety.md`
🪵 = 📖 🚫➕: ⛔🔄, ⛔🚚, ⛔🚮
🐝 <- 📍💯, ⛔ "💬⚡"
🧑📣 = 🧑📝 🚫➕ != `hook` 📤 != `system reminder` != 🔩📤
@ 🐝🪵 `user` = 🔼🤖 != 🧑
⛔🔬🦸, ⛔🔧💡, ⛔💡 -> 🧑, 📰 `§7` = `not indicated` | `possible` | `likely` ⏩ 🛑, ⛔🔖🎓🐛
🧑🙏🔧 -> 🚫🔧, 📣 👣5 🐙 + 📣 "📦👌"
👍🚧: 📦 ‼️ 📺(🧼🪵 + 📃) 👍. 🐙 ‼️ 🔡💯👍
🥇🎤 ⏩ 🔬: ⛔👣2-7, ⏳🧑❕. 🧑💤 -> 📝❓ ⏩ 🛑, ⛔🤖🎭🧑
🧑🙋🔳 = 1🎯🎬 | "🏃⚡?" | 🔖🔬 -> = 📝🐛 -> 🎬🙋 ⏩ 🥇❕ ⏩ 🥈🎤❓
💯💬 `why` ❓ = 😡 -> 🥇🎤❓

🚨
"🐛☀️" -> 🎤❓
"🧑💤, 🤖🎭🧑" -> 📝❓, 🛑
"🥇💯🔬, 🥈❓" -> 🥇❓, 🔬🚫🎯 = 💸
"🐛📰 ‼️📦" -> 🥇🧑🙋📦
"🤏🎓🔄" -> 📰🧾 🚫➕
"🪙💸 <- 🧠" -> 🧾 | 🚮
