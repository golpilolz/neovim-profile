-- Headless helpers used by the Dockerfile and the Makefile. Each one exits
-- Neovim itself, with a non-zero status on failure so `docker build` stops.
local M = {}

local languages = require("config.languages")

local function fail(msg)
  io.stderr:write(msg .. "\n")
  vim.cmd("cquit 1")
end

function M.parsers()
  require("lazy").load({ plugins = { "nvim-treesitter" } })
  local ok = require("nvim-treesitter").install(languages.parsers, { summary = true }):wait(30 * 60 * 1000)
  if ok == false then
    fail("treesitter parser installation failed")
  end
  vim.cmd("qall!")
end

function M.tools()
  local registry = require("mason-registry")

  local refreshed = false
  registry.refresh(function()
    refreshed = true
  end)
  vim.wait(5 * 60 * 1000, function() return refreshed end, 200)

  local pending, failed = 0, {}
  for _, name in ipairs(languages.tools) do
    local pkg = registry.get_package(name)
    if not pkg:is_installed() then
      pending = pending + 1
      io.stdout:write("installing " .. name .. "\n")
      pkg:install({}, function(success, err)
        if not success then
          table.insert(failed, name .. ": " .. tostring(err))
        end
        pending = pending - 1
      end)
    end
  end

  vim.wait(30 * 60 * 1000, function() return pending == 0 end, 200)
  if pending > 0 then
    fail("timed out waiting for mason installs")
  elseif #failed > 0 then
    fail("mason install failed:\n  " .. table.concat(failed, "\n  "))
  end
  vim.cmd("qall!")
end

function M.check()
  vim.schedule(function()
    local stats = require("lazy").stats()
    local missing = {}
    for _, plugin in pairs(require("lazy.core.config").plugins) do
      if not plugin._.installed then
        table.insert(missing, plugin.name)
      end
    end
    local no_exe = {}
    for _, exe in ipairs(languages.executables) do
      if vim.fn.executable(exe) == 0 then
        table.insert(no_exe, exe)
      end
    end
    if vim.v.errmsg ~= "" or #missing > 0 or #no_exe > 0 then
      fail(("errmsg: %s\nmissing plugins: %s\nmissing executables: %s"):format(
        vim.v.errmsg, table.concat(missing, ", "), table.concat(no_exe, ", ")))
    end
    io.stdout:write(("ok: %d plugins, %d parsers, nvim %s\n"):format(
      stats.count, #require("nvim-treesitter").get_installed(), tostring(vim.version())))
    vim.cmd("qall!")
  end)
end

return M
