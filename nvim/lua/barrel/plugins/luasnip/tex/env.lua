local luasnip = require("luasnip")
local d = luasnip.dynamic_node
local i = luasnip.insert_node
local s = luasnip.snippet
local f = luasnip.function_node
local sn = luasnip.snippet_node

local fmta = require("luasnip.extras.fmt").fmta
local rep = require("luasnip.extras").rep

local line_begin = require("luasnip.extras.expand_conditions").line_begin
local utils = require("barrel.plugins.luasnip.tex.utils")

-- Deliberate prefixes prevent words such as "also", "case", and "equation"
-- from expanding before they have been typed. Matrices/cases require math.
local function text_line(line, trigger)
  return line_begin(line, trigger) and utils.in_textzone()
end
local function math_line(line, trigger)
  return line_begin(line, trigger) and utils.in_mathzone()
end

local function latex_line(line, trigger)
  return not utils.is_quarto() and text_line(line, trigger)
end

local function math_block(environment)
  return d(1, function()
    local open, close
    if utils.is_quarto() then
      open, close = "$$", "$$"
      if environment == "align*" then
        open, close = "$$\n\\begin{aligned}", "\\end{aligned}\n$$"
      end
    elseif environment then
      open, close = "\\begin{" .. environment .. "}", "\\end{" .. environment .. "}"
    else
      open, close = "\\[", "\\]"
    end
    return sn(nil, fmta(open .. "\n    <>\n" .. close, { i(1) }))
  end)
end

return {
  s(
    { trig = "mm", snippetType = "autosnippet" },
    fmta("<><><>", {
      f(function() return utils.is_quarto() and "$" or "\\( " end),
      d(1, utils.get_visual),
      f(function() return utils.is_quarto() and "$" or " \\)" end),
    }),
    { condition = utils.in_textzone }
  ),

  s(
    { trig = ";env", snippetType = "autosnippet" },
    fmta(
      [[
      \begin{<>}
          <>
      \end{<>}
    ]],
      {
        i(1),
        i(2),
        rep(1), -- this node repeats insert node i(1)
      }
    ),
    { condition = latex_line }
  ),

  s(
    { trig = ";dm", snippetType = "autosnippet", dscr = "Expands ';dm' into \\[...\\] display math" },
    { math_block() },
    { condition = text_line }
  ),

  s(
    { trig = ";eq", snippetType = "autosnippet", dscr = "Expands ';eq' into an equation environment" },
    { math_block("equation*") },
    { condition = text_line }
  ),

  s(
    { trig = "pm", snippetType = "autosnippet", dscr = "Expands 'pm' into a pmatrix environment" },
    fmta(
      [[
      \begin{pmatrix}
          <>
      \end{pmatrix}
      ]],
      { i(1) }
    ),
    { condition = math_line }
  ),

  s(
    { trig = "bm", snippetType = "autosnippet", dscr = "Expands 'bm' into a bmatrix environment" },
    fmta(
      [[
      \begin{bmatrix}
          <>
      \end{bmatrix}
      ]],
      { i(1) }
    ),
    { condition = math_line }
  ),

  s(
    { trig = "ca", snippetType = "autosnippet", dscr = "Expands 'ca' into a cases environment" },
    fmta(
      [[
      \begin{cases}
          <>
      \end{cases}
      ]],
      { i(1) }
    ),
    { condition = math_line }
  ),

  s(
    { trig = ";ali", snippetType = "autosnippet", dscr = "Expands ';ali' into an align environment" },
    { math_block("align*") },
    { condition = text_line }
  ),
}
