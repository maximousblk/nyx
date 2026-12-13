-- Server half of "New Remora Project": the Windows client's action in hosts/remora/rex.lua
-- prompts for the name and calls this one, which runs where the files live.
rex.action{
  name = "create_project",
  title = "Create Project",
  args = { name = "string" },
  run = function(_, args)
    local name = args.name
    if not name:match("^[%w][%w._%-]*$") then error("Invalid project name: " .. name, 0) end
    local dir = os.getenv("HOME") .. "/projects/" .. name
    local mkdir, mkdir_err = rex.exec({ "mkdir", "--", dir }, { timeout = 20 })
    if not mkdir then error(tostring(mkdir_err), 0) end
    if not mkdir.ok then error(mkdir.stderr, 0) end
    assert(io.open(dir .. "/DEVLOG.md", "a")):close()
    local session, session_err = rex.call("session.create", {
      label = name,
      windows = { {
        layout = rex.layout.block{
          flavor = "com.superlogical.terminal.shell",
          options = { cwd = dir, command = { "omp" } },
        },
      } },
    })
    if not session then error(tostring(session_err), 0) end
    return { session_id = session.session_id }
  end,
}

rex.set("resume.trust.omp", {
  command = { "omp", { "--resume", "--restore" }, rex.match.under("/") },
})
