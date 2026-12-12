--[==========================================================================[--
    L3BUILD FILE FOR WESTLAKETHESIS              Copyright (C) by Mingyu Xia
--]==========================================================================]--

--[==========================================================================[--
    Basic Information: Do Check Before Push
--]==========================================================================]--
module              = "westlakethesis"
version             = "v0.2.1"
date                = "2026-12-12"
maintainer          = "Mingyu Xia"
uploader            = "Mingyu Xia"
maintainid          = "myhsia"
email               = "myhsia@outlook.com"
repository          = "https://github.com/westlaketug/" .. module
summary             = "LaTeX bundle for Westlake University dissertations."
description         = "The `WestlakeThesis` is a LaTeX bundle for Westlake University dissertations, including Ph.D. thesis and Beamer theme."

--[==========================================================================[--
    Configuration: Check, Tag, Pack, Upload     Do NOT Modify if Unnecessary
--]==========================================================================]--
checkengines        = {"xetex", "uptex"}
cleanfiles          = {"*.log", "*.pdf", "*.zip", "*.curlopt"}
ctanzip             = module
excludefiles        = {"*~"}
installfiles        = {"*.sty", "*.cls", "*.code.tex", "*.pdf", "*.png"}
sourcefiles         = {"*.dtx", "*.ins", "./media/*.pdf", "./media/*.png"}
textfiles           = {"README.md", "LICENSE", "build.lua"}
typesetdemofiles    = {module .. "-*-demo.tex"}
typesetexe          = "latexmk -pdfxe -xelatex=xelatex-dev"
typesetruns         = 1
specialtypesetting  = specialtypesetting or {}
specialtypesetting["westlakethesis-beamer-demo.tex"]
                    = {cmd = "latexmk -pdf -pdflatex=pdflatex-dev"}
specialtypesetting["westlakethesis-poster-demo.tex"]
                    = {cmd = "latexmk -pdflua"}
uploadconfig  = {
  note              = "",
  pkg               = module,
  version           = version .. " " .. date,
  author            = maintainer,
  uploader          = uploader,
  email             = email,
  summary           = summary,
  description       = description,
  license           = "lppl1.3c",
  ctanPath          = "/macros/latex/contrib/" .. module,
  home              = "https://github.com/" .. maintainid,
  bugtracker        = repository .. "/issues",
  support           = repository .. "/issues",
  repository        = repository,
  development       = "https://github.com/" .. maintainid,
  update            = true
}
function update_tag(file, content, tagname, tagdate)
  tagname = version
  tagdate = date
  if string.match(file, module .. ".dtx$") then
    content = string.gsub(content,
      "%%<%++!driver>\\GetIdInfo $Id: " .. module .. ".dtx " ..
      "v%d+%.%d+%.%d+ %d+%-%d+%-%d+ (.-)<(.-)>",
      "%%<+!driver>\\GetIdInfo $Id: "  .. module .. ".dtx " ..
      tagname .. " " .. tagdate .. " " .. maintainid .. "<" .. email .. ">")
  end
  return content
end

--[================== "Hacks" to `l3build` | Do not Modify ==================]--
function docinit_hook()
  run(typesetdir, "curl -O -L " ..
    "\"https://github.com/subframe7536/maple-font/releases/latest/download/MapleMono-CN-unhinted.zip\"")
  run(typesetdir, "unzip MapleMono-CN-unhinted.zip")
  cp(ctanreadme, unpackdir, currentdir)
  return 0
end
function tex(file,dir,cmd)
  dir = dir or "."
  cmd = cmd or typesetexe
  if os.getenv("WINDIR") ~= nil or os.getenv("COMSPEC") ~= nil then
    upretex_aux = "-usepretex=\"" .. typesetcmds .. "\""
    makeidx_aux = "-e \"$makeindex=q/makeindex -s " .. indexstyle .. " %O %S/\""
    sandbox_aux = "set \"TEXINPUTS=../local;%TEXINPUTS%;\" &&"
  else
    upretex_aux = "-usepretex=\'" .. typesetcmds .. "\'"
    makeidx_aux = "-e \'$makeindex=q/makeindex -s " .. indexstyle .. " %O %S/\'"
    sandbox_aux = "TEXINPUTS=\"../local:$(kpsewhich -var-value=TEXINPUTS):\""
  end
  return run(dir, sandbox_aux .. " " .. cmd         .. " " ..
                  upretex_aux .. " " .. makeidx_aux .. " " .. file)
end

--[==========================================================================[--
    CHANGELOG: Regenerated from the dtx `\changes` entries
--]==========================================================================]--
changelog_repo = "westlaketug/westlakethesis"

local changelog_tags = {
  ["v0.0.1"] = "2026-06-14",
  ["v0.0.2"] = "2026-06-18",
  ["v0.1.0"] = "2026-06-30",
  ["v0.2.0"] = "2026-12-10",
  ["v0.2.1"] = "2026-12-12",
}

local extract_changes
local function changes_module()
  if extract_changes then return extract_changes end
  local ok, changes = pcall(dofile, "scripts/docext-extract-changes.lua")
  if not ok then
    print("cannot load scripts/docext-extract-changes.lua; "
      .. "run scripts/get-extract-changes.sh")
    return nil
  end
  extract_changes = changes
  return extract_changes
end

local function readfile(path)
  local handle = assert(io.open(path, "rb"))
  local content = handle:read("*a")
  handle:close()
  return content
end

-- The CTAN announcement is built on first access from the newest
-- CHANGELOG.md section; `check`, `doc` and `ctan` do not need the extractor.
setmetatable(uploadconfig, {
  __index = function(form, key)
    if key ~= "announcement" then return nil end
    local changes = changes_module()
    if not changes then return nil end
    local value = changes.announcement{
      changelog = readfile("CHANGELOG.md"),
      subject   = module .. " " .. version .. ": " .. summary,
      url       = "https://github.com/" .. changelog_repo
                  .. "/blob/main/CHANGELOG.md",
      limit     = 8192,
    }
    rawset(form, key, value)
    return value
  end,
})

local function changelog(names)
  local changes = changes_module()
  if not changes then return 1 end
  local errorlevel = changes.write{
    files  = {module .. ".dtx"},
    target = "all",
    repo   = changelog_repo,
    tags   = changelog_tags,
    output = "CHANGELOG.md",
  }
  if errorlevel ~= 0 then return errorlevel end
  local content = readfile("CHANGELOG.md")
  for byte = 0, 5 do
    if content:find(string.char(byte), 1, true) then
      print("CHANGELOG.md still contains an extractor placeholder")
      return 1
    end
  end
  local tag = changelog_tags[version] or (module .. "-" .. version)
  local heading = "## [" .. module .. "-" .. version .. "](" ..
                  "https://github.com/" .. changelog_repo ..
                  "/releases/tag/" .. tag .. ")"
  if content:sub(1, #heading) ~= heading then
    print("CHANGELOG.md does not start with the release heading")
    return 1
  end
  local source = readfile(module .. ".dtx")
  local stamped = version:gsub("%p", "%%%0")
  local latest
  for line in (source .. "\n"):gmatch("(.-)\n") do
    if line:find("\\changes{", 1, true)
       and line:match("^%%%s*\\changes") then
      if not line:match("^%%%s*\\changes{v[%w%.]+}{%d%d%d%d/%d%d/%d%d}{") then
        print("a \\changes entry does not keep its version and date on one line")
        return 1
      end
    end
    local entry_date = line:match("\\changes{" .. stamped .. "}{([%d/]+)}")
    if entry_date and (not latest or entry_date > latest) then
      latest = entry_date
    end
  end
  if latest and latest:gsub("/", "-") > date then
    print("a \\changes entry of " .. version .. " is later than the release date")
    return 1
  end
  print("Wrote CHANGELOG.md")
  return 0
end

target_list.changelog =
  {
    desc = "Regenerates CHANGELOG.md from the \\changes entries",
    func = changelog
  }

local function release_notes(names)
  local changes = changes_module()
  if not changes then return 1 end
  io.write(changes.newest(readfile("CHANGELOG.md")), "\n")
  return 0
end

target_list["release-notes"] =
  {
    desc = "Prints the newest CHANGELOG.md section for the GitHub release",
    func = release_notes
  }
