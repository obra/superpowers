-- Superpowers bootstrap for Maki (https://maki.sh).
--
-- Maki loads plugin/*.lua from the root of an installed package, so this file
-- and plugin.toml have to sit at the repository root.

local BOOTSTRAP_MARKER = "superpowers:using-superpowers bootstrap for maki"

local function read(path)
  local content, err = maki.fs.read(path)
  if not content then
    error("superpowers: cannot read " .. path .. ": " .. tostring(err))
  end
  return (content:gsub("\r\n", "\n"))
end

-- Maki names a package chunk after its absolute path, and Luau reports that as
-- `[string "<path>"]`, cutting a path that is too long and ending it in "...".
local function package_root()
  local source = debug.info(1, "s")
  local path = source:match('^%[string "(.+[/\\]plugin[/\\]superpowers%.lua)"%]$')
  if not path then
    error("superpowers: cannot locate the package from " .. source .. " (is the install path too long?)")
  end
  return maki.fs.dirname(maki.fs.dirname(path))
end

local function split_frontmatter(content)
  local yaml, body = content:match("^%-%-%-\n(.-)\n%-%-%-\n(.*)$")
  if not yaml then
    return {}, content
  end
  local frontmatter = maki.yaml.decode(yaml)
  return type(frontmatter) == "table" and frontmatter or {}, body
end

local function skill_index(skills_dir)
  local entries, err = maki.fs.dir(skills_dir)
  if not entries then
    error("superpowers: cannot list " .. skills_dir .. ": " .. tostring(err))
  end
  local lines = {}
  for _, entry in ipairs(entries) do
    local name, kind = entry[1], entry[2]
    local path = maki.fs.joinpath(skills_dir, name, "SKILL.md")
    if kind == "directory" and name ~= "using-superpowers" and maki.fs.metadata(path) then
      local description = split_frontmatter(read(path)).description
      lines[#lines + 1] = ("- superpowers:%s: %s"):format(name, tostring(description or ""))
    end
  end
  table.sort(lines)
  return table.concat(lines, "\n")
end

local function build_bootstrap()
  local skills_dir = maki.fs.joinpath(package_root(), "skills")
  local using_dir = maki.fs.joinpath(skills_dir, "using-superpowers")
  local _, body = split_frontmatter(read(maki.fs.joinpath(using_dir, "SKILL.md")))
  local tool_mapping = read(maki.fs.joinpath(using_dir, "references", "maki-tools.md"))

  return table.concat({
    "\n\n<EXTREMELY_IMPORTANT>",
    BOOTSTRAP_MARKER,
    "",
    "You have superpowers.",
    "",
    "The using-superpowers skill content is included below and is already loaded for this Maki session. "
      .. "Follow it now. Do not try to load using-superpowers again.",
    "",
    (body:gsub("^%s+", ""):gsub("%s+$", "")),
    "",
    (tool_mapping:gsub("%s+$", "")),
    "",
    "## Available Superpowers skills",
    "",
    "Skills directory: `" .. skills_dir .. "`",
    "",
    skill_index(skills_dir),
    "</EXTREMELY_IMPORTANT>",
  }, "\n")
end

-- Targeting the `system` prompt keeps the bootstrap out of subagents, which run
-- on the `research` and `general` prompts. The system prompt also survives
-- compaction, so nothing has to be injected again.
maki.api.register_prompt_hint({
  slot = "after_instructions",
  prompt = "system",
  content = build_bootstrap(),
})
