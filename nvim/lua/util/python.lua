-- Works out which Python interpreter a project uses, so basedpyright, the
-- debugger and the test runner all agree on the same environment.
local M = {}

local is_win = vim.fn.has("win32") == 1

-- Path to the python executable inside a virtualenv (Scripts\ on Windows, bin/ elsewhere)
function M.venv_python(venv)
  local exe = is_win and (venv .. "/Scripts/python.exe") or (venv .. "/bin/python")
  if vim.uv.fs_stat(exe) then
    return exe
  end
end

-- Order: an activated venv ($VIRTUAL_ENV), then .venv/ or venv/ in the
-- project root, then whatever python is on PATH.
function M.python_path(root)
  if vim.env.VIRTUAL_ENV then
    local exe = M.venv_python(vim.env.VIRTUAL_ENV)
    if exe then
      return exe
    end
  end

  root = root or vim.fn.getcwd()
  for _, name in ipairs({ ".venv", "venv" }) do
    local exe = M.venv_python(root .. "/" .. name)
    if exe then
      return exe
    end
  end

  local exe = vim.fn.exepath(is_win and "python" or "python3")
  if exe ~= "" then
    return exe
  end
end

return M
