-- md2typ.lua — pandoc filter that lets several Markdown files become chapters
-- of one Typst manual (see build.sh).
--
-- Each file is converted on its own, so two problems appear once they are put
-- side by side:
--   * heading anchors repeat from one file to the next (several "configuration"
--     sections), and a repeated Typst label cannot be referenced;
--   * links point at other .md files, which no longer exist in the PDF.
--
-- The filter prefixes every anchor with the chapter's slug, turns a link to a
-- file that is part of the manual into an internal link, and sends a link to
-- anything else in the repository to GitHub, at the tag being built.
--
-- Metadata, passed by build.sh with -M:
--   doc_slug       label of this chapter (e.g. "reference")
--   source_path    path of this file, relative to the repository root
--   chapter_title  title shown for the chapter (replaces the file's own H1)
--   repo_url       https://github.com/<org>/<repo>
--   repo_ref       tag or commit the GitHub links point at
--   manual_docs    "path=slug,path=slug,…" for every file in the manual

local stringify = pandoc.utils.stringify

local slug, src_dir, chapter_title, repo_url, repo_ref
local docs = {}
local first_h1_seen = false

local function dirname(path)
  return path:match("^(.*)/[^/]*$") or ""
end

-- Resolve "../examples/README.md" against "docs" -> "examples/README.md".
local function normalize(path)
  local parts = {}
  for part in path:gmatch("[^/]+") do
    if part == ".." then
      table.remove(parts)
    elseif part ~= "." then
      table.insert(parts, part)
    end
  end
  return table.concat(parts, "/")
end

local function read_meta(meta)
  slug = stringify(meta.doc_slug)
  src_dir = dirname(stringify(meta.source_path))
  chapter_title = meta.chapter_title and stringify(meta.chapter_title) or ""
  repo_url = stringify(meta.repo_url)
  repo_ref = stringify(meta.repo_ref)
  for entry in stringify(meta.manual_docs):gmatch("[^,]+") do
    local path, label = entry:match("^(.-)=(.+)$")
    docs[path] = label
  end
end

local function header(h)
  if h.level == 1 and not first_h1_seen then
    first_h1_seen = true
    h.identifier = slug
    if chapter_title ~= "" then
      h.content = pandoc.Inlines(chapter_title)
    end
  elseif h.identifier ~= "" then
    h.identifier = slug .. "--" .. h.identifier
  end
  return h
end

local function link(l)
  local target = l.target
  if target:match("^%a[%w+.-]*:") then
    return nil -- http:, https:, mailto: …
  end
  local path, anchor = target:match("^([^#]*)#?(.*)$")
  if path == "" then
    l.target = "#" .. slug .. "--" .. anchor
    return l
  end
  local trailing_slash = path:sub(-1) == "/"
  local resolved = normalize((src_dir ~= "" and (src_dir .. "/") or "") .. path)
  local label = docs[resolved]
  if label then
    l.target = "#" .. label .. (anchor ~= "" and ("--" .. anchor) or "")
  else
    local kind = (trailing_slash or not resolved:match("%.[%w]+$")) and "tree" or "blob"
    l.target = repo_url .. "/" .. kind .. "/" .. repo_ref .. "/" .. resolved
      .. (anchor ~= "" and ("#" .. anchor) or "")
  end
  return l
end

-- Typst has no horizontal rule element; pandoc emits a call to a function
-- that only its standalone template defines.
local function rule()
  return pandoc.RawBlock("typst", "#line(length: 100%, stroke: 0.5pt + luma(190))")
end

return {
  { Meta = read_meta },
  { Header = header, Link = link, HorizontalRule = rule },
}
