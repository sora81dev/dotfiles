local function natural_key(path)
  return (path:gsub("%d+", function(digits)
    return string.rep("0", math.max(0, 32 - #digits)) .. digits
  end))
end

require('neo-tree').setup({
  sort_function = function(a, b)
    if a.type == b.type then
      return natural_key(a.path) < natural_key(b.path)
    else
      return a.type < b.type
    end
  end,
  filesystem = {
    filtered_items = {
      hide_dotfiles = false,
      always_show_by_pattern = {
        "*.out"
      }
    }
  }
})
