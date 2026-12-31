---
name: systematic-debugging
description: Use when encountering any bug, test failure, or unexpected behavior, before proposing fixes
---

🔬🐛

🔑 🥇🌱(`root cause`) ⏩ 🔧. 🩹 = ❌
💥🔬 `letter` = 💥🔬 `spirit`

‼️📜
‼️ 🚫🔍🌱 -> ⛔🔧 ‼️
👣1🚫🏁 -> ⛔🔧💡

⏰
🧪❌, 🏭🐛, 😲, 🐌, 🔨💥, 🔗💥
💯💻🐛, 🔝⏰: ⌛🔥 | ⚡🔧☀️ | 🔧🔧🔧⏪ | 🔧❌ | 🧠😕
⛔🙈 `even if`: 🤏🐛 | 🏇 | 👔😡

4👣, 🔢, ‼️

1. 🔍🌱, 🥇🔍 ⏩ 🔧
1. 📖💯: 💥, ⚠️, 📚, 📏🔢, 📄📍, 💥🔢
2. 🔁🐛: 🔡💯👣? 💯🔁? 🚫💪🔁 -> 📥🧾, 🚫🎲
3. 🔄⏪? `git diff` `git log` 🆕 `deps`, 🔄 `config`, `env` != `env`
4. 🧱🧱🧱 -> 🥇🧾
   1🚪 -> 🪵📥 + 🪵📤 + 🔎 `config` + `state`
   🏃1🔁 ⏩ 👀📍💥 ⏩ 🔬🧱👈
   1 `workflow` 🔐, 2 🔨📜, 3 📝🔑, 4 📝📦
   ```bash
   echo "=== Secrets available in workflow: ==="
   echo "IDENTITY: $([ -n "${IDENTITY:-}" ] && echo SET || echo UNSET)"

   echo "=== Env vars in build script: ==="
   printenv IDENTITY >/dev/null 2>&1 && echo "IDENTITY in environment" || echo "IDENTITY not in environment"

   echo "=== Keychain state: ==="
   security list-keychains
   security find-identity -v

   codesign --sign "$IDENTITY" --verbose=4 "$APP"
   ```
   🎬: 1 🔐 -> `workflow` ✅, 2 `workflow` -> 🔨❌ -> 🔬 @ 2, 🔨
5. 🔙🔍📊
   💥 @ 📚👇 -> 📖 `root-cause-tracing.md`
   ❌📊 <- 📍? 👆? 👆? 🌱 -> 🔧 @ 🌱, 🚫🩹

2. 👬(`pattern`)
1. 🔍👬✅💻 @ 🏠
2. 📖📚💯, 💯📏, 🚫⚡👀 ⏩ 🧠💯 ⏩ 🔨
3. ✅🆚❌: 📃💯 !=, 🤏 !=, 🚫🎲 "🤏 = 👌"
4. 📥: `deps`, `config`, `env`, 🎲

3. 💡(`hypothesis`)
1. 1💡, 📝: 🌱 = `X` 💭(`because`) `Y`, 🎯
2. 🤏🔄, 1🔄 🚫➕
3. ✅ -> 👣4 | ❌ -> 🆕💡, 🚫🔧+🔧
4. 😕 -> 📣 `I don't understand X`, 🚫🎭 ⏩ 🆘 + 🔍

4. 🔧🌱, 🚫🩹
1. 🥇🧪❌, 🤏🔁🐛, ‼️ `superpowers:test-driven-development`
   ❤️ 🧪🔁🤖 | 🚫🧪🔩 -> 📜1🔁
2. 1🔧, 🚫➕, 🚫🧹
3. 🧪✅? 🧪🧪✅? 0🐛? 🥇 `superpowers:verification-before-completion` ⏩ 📣🔧🏁
4. 🔧❌ -> 🛑, 🔢🔧❌
   < 3 -> 🔙👣1 + 🆕🧾
   >= 3 -> 🛑🔧 ⏩ 5. 🏢? ⏩ 💬🧑🏢 ⏩ 🔧. 🚫💬🧑🏢 -> ⛔🔧
5. 3🔧❌ -> ❓🏢(`architecture`)
   1🔧 -> 🆕💥 @ 📍🚫👈, 👥 `state`, 🔗 | ‼️🐘🧹 | 1🔧 -> 🆕🤒
   🏢👍? 🏢 <- 💤? 🧹🆚🩹?
   🥇💬🧑
   != 💡❌, = 🏢❌

🚨, 🛑
"⚡🔧, 🔬🔜"
"🔄 ⏩ 👀"
"🔄🔄🔄 ⏩ 🧪"
"🙈🧪, 👀✋"
"🤞👈, 🔧"
"🤏🧠, 🤞✅"
"👬 = `A`, 🤖 = `B`"
"📃🔧" + 🚫🔬
"🔧" + 🚫🔍📊
"➕1🔧" + 🔧⏪ >= 2
"1🔧 -> 🆕💥 @ 📍🚫👈"
👆 >= 1 -> 🛑, 🔙👣1
3🔧❌ -> ❓🏢

🧑🚦
`Is that not happening?` -> 🤖🎲, 🤖🚫🔎
`Will it show us...?` -> 🤖🚫🧾 -> ➕🧾
`Stop guessing` -> 🤖🔧🚫🧠
`Ultra-think this` -> ❓🏢, 🤒 + 🏢
`We're stuck?` 😤 -> 🤖💡❌
👆 >= 1 -> 🛑, 🔙👣1

🙃
"🤏" -> 🤏🐛 <- 🌱, 👣 = ⚡
"🆘" -> 👣 = ⚡, 🎲 = 🐌
"🥇🔧, 🥈🔬" -> 🥇🔧 -> 🔁🔁👬
"🧪🔜" -> 🔧🚫🧪 -> 💥🔜
"🔧🔧🔧 = ⚡" -> ✅ <- 🔧?, 🆕🐛
"📚🐘" -> 🤏🧠 = 🐛, 📖💯
"🤖👀🐛" -> 🤒 != 🌱
"➕1🔧" -> 3🔧❌ = 🏢💥

⚡📖
1. 🌱: 📖💥, 🔁🐛, 🔄?, 🧾 -> 🧠🐛 + 💭
2. 👬: 🔍✅💻, 🆚 -> 📃 !=
3. 💡: 🤏🧪 -> 👍 | 🆕💡
4. 🔧: 🧪, 🔧, 🔎 -> 0🐛, 🧪✅

🚫🌱?
🌱 = `env` | ⌛ | 🌍 -> 👣🏁
  📝🔎🏁 ⏩ 🔨 🔁 | ⌛ | 💥💬 ⏩ ➕🪵, ➕📡 -> 🔜
⚠️ 95% "🚫🌱" = 🔍🚫🏁

📄
`root-cause-tracing.md` 🔙🔍🐛
`defense-in-depth.md` 🥇🌱 ⏩ ➕🔎 @ 💯🧱
`condition-based-waiting.md` ⌛ -> ⏳🔔
