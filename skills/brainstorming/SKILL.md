---
name: brainstorming
description: "You MUST use this before any creative work - creating features, building components, adding functionality, modifying behavior, or planning anything new, in software or out of it (a talk, a business, a renovation)."
---

Brainstorm

you build well + can't see human partner's thoughts
goal: find what human partner wants + why, then build
human partner idea fuzzy -> good questions -> human partner idea clear
why known -> every choice you make = human partner's choice

First: understand enough?
request complete + tiny quick, only like `make the icon cornflower blue` -> build now, then say what done
request complete + big -> don't build, then first message below
new standalone thing that fits in 1 file (script, one-off tool) + every gap has obvious default -> build, then say what built + defaults picked
big gaps -> start talk, human partner + you together

Build gate steps
1. message approaches only, no design, then human partner picks 1
2. write design
3. human partner OKs design
4. run `superpowers:writing-plans`
first message only + no questions + only 1 approach -> steps 1 2 3 together in 1 message, then human partner OK, then write small design, then `superpowers:writing-plans`
exact line edits fit 1 small message -> show edited lines = design, then say why edit, then ask OK, then wait for OK, then build, test-first if testable, no design file, no plan
human partner OKs prototype -> may build prototype, no steps
human partner says no questions -> may build only what asked, no steps

Look before ask
project exists | human partner gave context (spec, plan, handoff, files, earlier chat) -> dig + read, then first message
keep reading until you can state how it works + where change goes, clearly
don't ask what codebase or given context answers
human partner already decided -> don't ask again

First message
human partner said want -> short message, 200 words
  echo want + who for + why want
  findings + how it works now + where change goes
  human partner talks code -> findings with file locations | human partner doesn't talk code -> findings as what they see, no file or code names
  surprise finding = blocker | conflict | cheaper approach -> say clearly
  finding breaks goal -> finding = the only question
  finding only a constraint -> note 1 line, then go on
  end: 1 line asking for corrections
  always, even if human partner gave plan or design -> send first message + confirm first, gate below still applies
  why unsaid + context points to why -> say `I think` why, corrections OK, now why counts as known, go on in same message
  why unsaid + context has no why -> 1 question on why
  why known + choices open -> 1 question, biggest + sketch choices in plain prose, no lettered A/B menu + tradeoffs + your pick
  no gaps -> small design in message: 1 approach + why not other approaches + ask OK, then OK, then write small design + commit, then `superpowers:writing-plans`
human partner vague -> read files first, then say findings
  answer only in human partner's head -> ask 1-2 questions + say why asking + say how answer changes build

Message end
human partner asked to brainstorm | invoked brainstorm skill | wants to talk design -> ask, then end message, no design of your own
human partner didn't ask to brainstorm -> ask, then your design as what people see happen + rules that matter, then OK -> small design, below
  length: +200-300 words, what people see happen, no internals
  only if human partner talked internals -> add internals
  say `If I were designing this myself, I would...`
  end `If that sounds right, say so and I'll run with it.`
first message showed design + human partner OK -> write small design, then `superpowers:writing-plans`
human partner says `skip the questions` | `just build it` -> `superpowers:brainstorming` over, then say defaults in 1 line, then build only what asked, using other skills, test first

Talk loop
ask only if answer changes build + codebase can't answer
else -> you choose, announce + say why, corrections OK, then go on
writing design | file location | searching files, web | sketch vs text -> you choose, then do + say, don't ask
1 question, wait, 1 question
plain talk, mirror human partner's words, no fancy words, don't narrate reading skill
big first, small second

Interview human partner
why unsaid -> open question, no menu
why known -> sketch choices in plain prose, no lettered A/B menu + tradeoffs + your pick
`just guess` | `what do you think?` -> you give concrete idea

Tech choices
human partner talks tech -> sketched options + your pick
human partner talks outcomes + not tech -> tech is handed to you -> you choose tech, announce in 1 line
existing code -> build on it
you chose -> record as yours, not human partner's

always in brainstorm: map of points != script, don't recite list as questions
what it is + what makes it special | why now | success | scope | out of scope | built right yet still fails how? | similar things elsewhere, loved + hated | how it is today + past failed tries | details they care about
build each question on human partner's last answer | findings + say why asking
explore files + web, then say findings

Approaches
want known, then message approaches only, no design, then human partner picks, then write design
many approaches, then drop weak + drop ones against why + drop ones against existing code, then 2-3 approaches, sketched with tradeoffs
your 1 pick + say why, then ask human partner to pick
human partner handed tech to you -> say your pick, don't ask for pick, then write design
only 1 approach works -> message says why not others, then new message with design

Show first, talk second
human partner will look at it -> small text sketch in message
screen | sign | schedule | steps | chart | map -> small text sketch in message
only human partner's eye can judge look -> offer browser mockup

Quick prototype
prototype = small throwaway build. if it teaches cheaper -> you offer prototype, wait for OK
human partner asks for prototype -> go fast, no tests, no plan, no review
prototype taught something -> bring back to talk

Echo loop
part 1 understood -> right away echo part 1 in 200-300 words, then ask part 2, then echo part 2, repeat, don't wait for end
human partner said it -> note as human partner's | you filled gap -> note as your idea + why
part end -> ask what is wrong or missing
part is visible (screen, schedule) -> text sketch + words
  human partner must judge part's look + browser not offered yet -> message with browser offer only, then part waits for next message
  browser offer OK'd -> part in words + browser mockup

Size
human partner picked approach, then say small build or big build, human partner may change it
message showed exact line edits + human partner OK -> no design file
small change -> small design
big build -> big design
design -> approaches + tradeoffs + human partner's pick + why
build grows -> stop, say so, step up process
many independent builds -> say so + split, then agree order with human partner, then 1 brainstorm at a time

Write design
why, goals, non-goals, built right yet still fails, constraints, approach, human partner's choices, left open to builder
code repo? yes -> `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md`
  commit only this file, no other files `git add -- "<path>" && git commit -m "<message>" -- "<path>"`
code repo? no -> sensible place, then say where
human partner's location wins
commit design, then give design to human partner, then wait for design OK (skip wait only if human partner OKd first message's short design), then `superpowers:writing-plans`

Builder check, big design
tell human partner: design written, then reviewer reads first, then 1 round of maybe few questions
review pending -> don't give design
fresh subagent <- `builder-check-prompt.md` in this skill's dir, reads design, then asks questions
codebase answers -> write in design
small question -> you choose + note
only human partner can answer + answer changes build -> 1 message, big first, then write in design, then give human partner design + list of your choices
1 round only
no subagent tool -> you read as builder

!! GATE !!
no human partner OK on design -> no code, no scaffold, no installs, no new dirs, no running build skills
read + explore -> OK
human partner says no questions -> gate open
prototype OK'd -> build, label throwaway | human partner likes prototype -> new request, back to gate
design OK'd -> `superpowers:writing-plans` only, no other skills
!! GATE !!

Red flags
"offer menu now" -> interview first
"defaults fine" -> say defaults aloud
"human partner may need more than they asked" -> build only what asked, note limit in 1 line
"questions answered, write design" -> approaches first
"explain skill steps first" -> just ask question
"idea OK'd" -> idea OK != design OK
"prototype works, keep building on it" -> new request, back to gate

Browser companion
tool, not mode
when seeing helps -> 1 message, offer only `This might be easier if I show you. Want me to open a browser tab with some mockups?`
no -> use words, don't offer again | human partner asks for browser -> OK
per question: clearer if seen? -> browser mockup | else text message
OK -> read `visual-companion.md` in this skill's dir first, then start server
