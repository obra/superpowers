---
name: systematic-debugging
description: Use when encountering any bug, test failure, or unexpected behavior, before proposing fixes
---

🔬🐛

👑 🌱🥇 ⏩ 🔧 🩹🟰❌
💔🔤🪜 🟰 💔👻🐛

⚖️🔩
🚨 🚫🌱🔍 ➡️ 🚫🔧 🚨
1️⃣🚫🏁 ➡️ 🚫💡🔧

⏰
🧪💥 🐛🏭 😮 🐌 🏗️💥 🔌💥
‼️ ⏰😰 🔀 ⚡🔧☀️ 🔀 🔧🔧🔧 🔀 🔧❌ 🔀 🌫️🧠
🚫🙈 🤏🐛 🔀 🏃💨 🔀 👔😤

4️⃣🪜 🔢‼️

1️⃣ 🌱🔍 ⏩🚪 🔧
1️⃣ 📖💥💬💯 ⚠️ 📚📚 🔢📄🆔
2️⃣ 🔁💥 🪜💯❓ ♾️❓ 🚫🔁 ➡️ 🧺📊 🚫🎲
3️⃣ 🔀🕐❓ `git diff` `git log` 📦🆕 ⚙️🔀 🏠🔀
4️⃣ 🧩➡️🧩➡️🧩 ➡️ 🧾🥇
   🧩🚧 ➡️ 📒📥 ➕ 📒📤 ➕ ⚙️🔍 ➕ 📸
   🏃1️⃣ ⏩ 📍💥 ⏩ 🔬🧩
   1️⃣⚙️🔑 2️⃣🏗️📜 3️⃣🖊️🗝️ 4️⃣🖊️📦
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
   🖼️ 1️⃣🔑➡️⚙️ ✅ 2️⃣⚙️➡️🏗️ ❌ ➡️ 📍2️⃣🏗️🔬
5️⃣ 🌊📊⏪
   💥🕳️⬇️ ➡️ 📖 `root-cause-tracing.md`
   ☠️🔢📍❓ ⬆️❓ ⬆️❓ 🌱 ➡️ 🔧🌱 🚫🩹

2️⃣ 🧩🔬
1️⃣ 📚🏠🔎 ✅💻👯
2️⃣ 📖🏛️💯📏📏 🚫🏃👀 ⏩ 🧠💯 ⏩ 🔨
3️⃣ ✅↔️❌ 📋🔀🔀🔀🤏 🚫💭🤷
4️⃣ 🔗📦⚙️🏠💭

3️⃣ 🤔🧪
1️⃣ 🤔1️⃣ ✍️ 🌱🟰❓⬅️🤷 🎯
2️⃣ 🤏🔀 1️⃣🎛️
3️⃣ ✅ ➡️ 4️⃣ 🔀 ❌ ➡️ 🤔🆕 🚫🔧➕🔧
4️⃣ 🤷 ➡️ 🗣️ `I don't understand X` 🚫🎭🧠 ⏩ 🙋 ➕ 🔭📚

4️⃣ 🔨 🌱🔧 🚫🩹
1️⃣ 🧪🔴🥇 🤏🔁 ‼️ `superpowers:test-driven-development`
   🧪⚙️🥇 🔀 🧪🛠️🚫 ➡️ 📜1️⃣✖️
2️⃣ 🔧1️⃣ 🚫✨ 🚫♻️
3️⃣ 🧪🟢❓ 🧪👥🟢❓ 🐛💀❓ `superpowers:verification-before-completion`
4️⃣ 🔧❌ ➡️ 🛑🔢
   🔢⬇️3️⃣ ➡️ 1️⃣🔁 ➕ 💡🆕
   🔢3️⃣⬆️ ➡️ 🛑🔧 ⏩ 5️⃣🏛️❓ ⏩ 🗣️🧑‍🤝‍🧑🏛️ ⏩ 🔧4️⃣🆗
5️⃣ 🔧3️⃣❌ ➡️ 🏛️❓
   🔧➡️💥🆕📍🤝💾🔗 🔀 ♻️🐘 🔀 🔧➡️🤒🆕
   🏛️👌❓ 🦥❓ ♻️🔀🩹❓
   🗣️🧑‍🤝‍🧑🥇
   🙅🟰🤔❌ 🟰 🏛️❌

🚩🛑
💭⚡🔧🔍🔜
💭🔀🎲👀
💭🔀🔀🔀🧪
💭🙈🧪👀
💭🤞🔧
💭🌫️🧠🤞
💭🧩🗣️🅰️ 🤖➡️🅱️✨
💭📋🔧🚫🔍
💭🔧🚪🌊📊
💭🔧➕1️⃣ ⬅️ 🔧2️⃣⬆️
💭🔧➡️💥🆕📍
‼️ ➡️ 🛑 1️⃣🔁
🔧3️⃣❌ ➡️ 🏛️❓

🧑‍🤝‍🧑📡
`Is that not happening?` ➡️ 🤖🤔🚫🔍
`Will it show us...?` ➡️ 🤖🚫➕🧾 ➡️ ➕🧾🔎
`Stop guessing` ➡️ 🤖🔧🚫🧠
`Ultra-think this` ➡️ 🏛️❓ 🙅🤒☝️
`We're stuck?` 😤 ➡️ 🤖🪜❌
‼️ ➡️ 🛑 1️⃣🔁

🙃💬
💬🤏 ➡️ 🤏🌱✔️ 🪜💨
💬🚨⏰ ➡️ 🔬🏎️ 🎲🐌
💬🔧🥇🔍🥈 ➡️ 🥇🟰👣
💬🧪🔜 ➡️ 🚫🧪➡️🔧💨
💬🔧🔧🔧⏰ ➡️ 🤷✅❓ 🐛🆕
💬📚🐘 ➡️ 🌗🧠🟰🐛 📖💯
💬👀💥 ➡️ 🤒🙅🟰🌱
💬🔧➕1️⃣ ➡️ 3️⃣❌🟰🏛️💥

⚡
1️⃣ 🌱 📖💥🔁🔀🧾 ➡️ 🧠❓🤷
2️⃣ 🧩 🔎✅↔️ ➡️ 🔀📋
3️⃣ 🤔 🤏🧪 ➡️ ✔️ 🔀 🤔🆕
4️⃣ 🔨 🧪🔧🔍 ➡️ 🐛💀🧪🟢

🚫🌱❓
🌱🟰 🌦️ 🔀 ⏱️ 🔀 🌍 ➡️ 🪜✅🏁
  ✍️🔍💡 ⏩ 🔨 🔁 🔀 ⏰ 🔀 💬❌ ⏩ ➕ 📒👀🔜
⚠️ 9️⃣5️⃣➗💯 🚫🌱 🟰 🔍🌗

📂
`root-cause-tracing.md` ⏪🐛
`defense-in-depth.md` 🌱✔️ ⏩ ➕✅🛡️ 🧅🧅🧅
`condition-based-waiting.md` ⏱️➡️❓
