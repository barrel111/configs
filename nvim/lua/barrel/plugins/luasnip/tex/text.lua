local ls = require("luasnip")
local s = ls.snippet
local d = ls.dynamic_node
local f = ls.function_node

local fmta = require("luasnip.extras.fmt").fmta

local utils = require("barrel.plugins.luasnip.tex.utils")

local function formatting(command, prefix, suffix)
  return fmta("<><><>", {
    f(function() return utils.is_quarto() and prefix or ("\\" .. command .. "{") end),
    d(1, utils.get_visual),
    f(function() return utils.is_quarto() and suffix or "}" end),
  })
end

return {
  s(
    { trig = ";tt", snippetType = "autosnippet", dscr = "Expands ';tt' into '\\texttt{}'" },
    formatting("texttt", "`", "`"),
    { condition = utils.in_textzone }
  ),

  s(
    { trig = ";tb", snippetType = "autosnippet", dscr = "Expands ';tb' into '\\textbf{}'" },
    formatting("textbf", "**", "**"),
    { condition = utils.in_textzone }
  ),

  s(
    { trig = ";tii", snippetType = "autosnippet", dscr = "Expands ';tii' into '\\textit{}'" },
    formatting("textit", "*", "*"),
    { condition = utils.in_textzone }
  ),

  s(
    { trig = ";emp", snippetType = "autosnippet", dscr = "Expands ';emp' into '\\emph{}'" },
    formatting("emph", "*", "*"),
    { condition = utils.in_textzone }
  ),

  s(
    { trig = ";tsc", snippetType = "autosnippet", dscr = "Expands ';tsc' into '\\textsc{}'" },
    formatting("textsc", "[", "]{.smallcaps}"),
    { condition = utils.in_textzone }
  ),

  s(
    { trig = "txt", snippetType = "autosnippet", wordTrig = false, dscr = "Text inside math" },
    fmta("\\text{<>}", { d(1, utils.get_visual) }),
    { condition = utils.in_mathzone }
  ),
}
