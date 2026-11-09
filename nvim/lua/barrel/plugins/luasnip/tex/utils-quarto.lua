local M = {}

local LITERAL_NODES = {
  fenced_code_block = true, indented_code_block = true, code_span = true,
  minus_metadata = true, plus_metadata = true, html_block = true, html_tag = true,
}
local MATH_NODES = {
  inline_formula = true, displayed_equation = true, math_environment = true,
}
local TEXT_COMMANDS = {
  ["\\text"] = true, ["\\intertext"] = true, ["\\shortintertext"] = true,
  ["\\emph"] = true, ["\\textit"] = true, ["\\textbf"] = true,
  ["\\texttt"] = true, ["\\textrm"] = true, ["\\textsc"] = true,
  ["\\textsf"] = true,
}

-- Inspect Markdown first, then its injected inline/LaTeX trees. Parsing the
-- whole buffer as LaTeX would mistake dollars in code and YAML for formulas.
function M.context()
  local cursor = vim.api.nvim_win_get_cursor(0)
  local row, col = cursor[1] - 1, cursor[2]
  local line = vim.api.nvim_get_current_line()
  if vim.api.nvim_get_mode().mode:sub(1, 1) == "i" then col = col - 1 end
  col = math.max(0, math.min(col, #line - 1))

  local context = { math = false, formula = false, literal = false, comment = false }
  local ok, parser = pcall(vim.treesitter.get_parser, 0, "markdown")
  if not ok or not parser or not pcall(parser.parse, parser, true) then
    context.literal = true -- Fail closed when context detection is unavailable.
    return context
  end

  local latex_node
  parser:for_each_tree(function(tree, language)
    local root = tree:root()
    if not vim.treesitter.is_in_node_range(root, row, col) then return end
    local node = root:named_descendant_for_range(row, col, row, col)
    if language:lang() == "latex" then
      latex_node = node
      return
    end
    while node do
      local kind = node:type()
      if LITERAL_NODES[kind] then context.literal = true end
      if kind == "latex_block" then context.formula = true end
      if kind == "html_block" or kind == "html_tag" then
        local text = vim.treesitter.get_node_text(node, 0)
        if text:match("^<!%-%-") then context.comment = true end
      end
      node = node:parent()
    end
  end)

  local mode
  while latex_node do
    local kind = latex_node:type()
    if kind == "comment" or kind == "line_comment" then context.comment = true end
    if mode == nil then
      if kind == "text_mode" then mode = false end
      if kind == "generic_command" then
        local command = latex_node:field("command")[1] or latex_node:child(0)
        if command and TEXT_COMMANDS[vim.treesitter.get_node_text(command, 0)] then mode = false end
      end
      if MATH_NODES[kind] then mode = true end
    end
    latex_node = latex_node:parent()
  end
  context.math = context.formula and mode ~= false and not context.literal and not context.comment
  return context
end

return M
