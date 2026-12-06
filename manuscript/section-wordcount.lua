--[[
section-wordcount.lua — word counts per section for Quarto/pandoc

Counts the words under each heading of a given level (default: level 1)
and replaces placeholder spans with the count:

    [sec-intro]{.wordcount}        -> words in the section with id #sec-intro
    [total]{.wordcount}            -> sum over all counted sections
    [n-refs]{.wordcount}           -> number of unique works cited
    [ref-words]{.wordcount}        -> words in the reference list

What is counted: running prose (paragraphs, lists, block quotes, headings
of subsections, inline R results). What is NOT counted: code blocks, raw
typst/LaTeX, tables, figures and their captions, display/inline math,
footnotes, citation keys, and anything inside a ::: {.no-count} div.

Options (YAML):
    wordcount-sections-level: 1   # heading level that defines a section
    wordcount-sections-print: true  # print a summary in the render log
]]

local level = 1
local print_summary = true

local function count_words(blocks)
  local skip = {
    CodeBlock = function() return {} end,
    RawBlock  = function() return {} end,
    RawInline = function() return {} end,
    Table     = function() return {} end,
    Figure    = function() return {} end,
    Image     = function() return {} end,
    Math      = function() return {} end,
    Note      = function() return {} end,
    Cite      = function() return {} end,
    Div = function(el)
      if el.classes:includes("no-count") or el.classes:includes("cell-output-display") then
        return {}
      end
    end,
    Span = function(el)
      if el.classes:includes("wordcount") then return {} end
    end,
  }
  local cleaned = pandoc.Pandoc(blocks):walk(skip)
  local n = 0
  -- blocks arrive already flattened (see flatten), so stringifying each
  -- one separately keeps words at block boundaries apart
  for _, b in ipairs(cleaned.blocks) do
    local txt = pandoc.utils.stringify(b)
    for token in txt:gmatch("%S+") do
      if token:find("[%w]") then n = n + 1 end
    end
  end
  return n
end

-- stringify(Div/BulletList) can glue paragraphs together, so flatten first
local function flatten(blocks)
  local out = {}
  local function add(bs)
    for _, b in ipairs(bs) do
      if b.t == "Div" then
        if not (b.classes:includes("no-count")) then add(b.content) end
      elseif b.t == "BlockQuote" then
        add(b.content)
      elseif b.t == "BulletList" or b.t == "OrderedList" then
        for _, item in ipairs(b.content) do add(item) end
      elseif b.t == "DefinitionList" then
        for _, item in ipairs(b.content) do
          table.insert(out, pandoc.Plain(item[1]))
          for _, def in ipairs(item[2]) do add(def) end
        end
      else
        table.insert(out, b)
      end
    end
  end
  add(blocks)
  return out
end

function Pandoc(doc)
  local m = doc.meta
  if m["wordcount-sections-level"] then
    level = tonumber(pandoc.utils.stringify(m["wordcount-sections-level"])) or 1
  end
  if m["wordcount-sections-print"] ~= nil then
    print_summary = m["wordcount-sections-print"] == true
  end

  -- collect top-level blocks per section
  local sections, order = {}, {}
  local current = nil
  for _, b in ipairs(flatten(doc.blocks)) do
    if b.t == "Header" and b.level <= level then
      if b.level == level and not b.classes:includes("no-count")
         and not b.classes:includes("unnumbered-nocount") then
        current = b.identifier
        sections[current] = { title = pandoc.utils.stringify(b.content), blocks = {} }
        table.insert(order, current)
      else
        current = nil
      end
    elseif current then
      table.insert(sections[current].blocks, b)
    end
  end

  local counts, total = {}, 0
  for _, id in ipairs(order) do
    counts[id] = count_words(sections[id].blocks)
    total = total + counts[id]
  end
  counts["total"] = total

  -- number of unique works cited (= entries in the reference list,
  -- unless you use nocite)
  -- Quarto cross-references (@fig-, @tbl-, ...) are also Cite elements
  -- at this stage; skip them so only bibliography entries are counted
  local xref_prefixes = { "fig-", "tbl-", "sec-", "eq-", "lst-", "thm-" }
  local function is_xref(id)
    for _, p in ipairs(xref_prefixes) do
      if id:sub(1, #p) == p then return true end
    end
    return false
  end

  local cited, n_refs = {}, 0
  doc.blocks:walk({
    Cite = function(el)
      for _, c in ipairs(el.citations) do
        if not is_xref(c.id) and not cited[c.id] then
          cited[c.id] = true
          n_refs = n_refs + 1
        end
      end
    end
  })
  counts["n-refs"] = n_refs

  -- words in the reference list: run citeproc on a copy of the document
  -- (the real bibliography is still built by Quarto as usual)
  local ref_words = 0
  local ok, processed = pcall(pandoc.utils.citeproc, doc)
  if ok and processed then
    processed.blocks:walk({
      Div = function(el)
        if el.identifier == "refs" then
          for _, b in ipairs(flatten(el.content)) do
            local txt = pandoc.utils.stringify(b)
            for token in txt:gmatch("%S+") do
              if token:find("[%w]") then ref_words = ref_words + 1 end
            end
          end
        end
      end
    })
  else
    io.stderr:write("[section-wordcount] could not process citations: "
      .. tostring(processed) .. "\n")
  end
  counts["ref-words"] = ref_words

  if print_summary then
    io.stderr:write("\nWords per section:\n------------------\n")
    for _, id in ipairs(order) do
      io.stderr:write(string.format("%6d  %s (#%s)\n", counts[id], sections[id].title, id))
    end
    io.stderr:write(string.format("%6d  total\n", total))
    io.stderr:write(string.format("%6d  unique references cited\n", n_refs))
    io.stderr:write(string.format("%6d  words in reference list\n\n", ref_words))
  end

  -- replace placeholders in body and metadata
  return doc:walk({
    Span = function(el)
      if el.classes:includes("wordcount") then
        local key = pandoc.utils.stringify(el.content)
        if counts[key] then
          return pandoc.Str(tostring(counts[key]))
        else
          io.stderr:write("[section-wordcount] unknown section id: " .. key .. "\n")
          return pandoc.Str("??")
        end
      end
    end
  })
end
