{ pkgs, ... }:
let
  # The CLI ships inside the app bundle and isn't on PATH by default.
  rexCli = pkgs.writeShellScriptBin "rex" ''
    exec "/Applications/Rex Beta.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex" "$@"
  '';
in
{
  home.packages = [ rexCli ];

  # Mirrors the tmux keymap in ./tmux.nix. tmux's prefix is S-F3, which Ghostty
  # produces from the physical F13 key; Rex reads keys natively, so its prefix is F13.
  # Apply changes with `rex config reload` (Rex doesn't watch the file).
  xdg.configFile."rex/init.lua".text = ''
    local P = "f13"

    local function bind(key, action, args)
      rex.bind(P .. ">" .. key, action, args)
    end

    -- prefix twice sends it through
    bind("f13", "pane.send_key", { key = "f13" })

    bind("r", "client.config.reload")

    -- windows of the current session (tmux windows)
    local function show_window(view, index)
      local w = view.windows and view.windows[index]
      if w then
        rex.client.queue("session.select", { session_id = view.session_id, window_id = w.window_id })
      end
    end

    local function step_window(step)
      local view = rex.session.view({})
      local n = #(view.windows or {})
      if n == 0 then
        return
      end
      local current = 1
      for i, w in ipairs(view.windows) do
        if w.window_id == view.active_window_id then
          current = i
        end
      end
      show_window(view, (current - 1 + step) % n + 1)
    end

    rex.action({
      name = "session_window_goto",
      title = "Go to window N of the current session",
      args = { index = "number" },
      run = function(_, args)
        show_window(rex.session.view({}), args.index)
      end,
    })
    rex.action({
      name = "session_window_next",
      title = "Next window in the current session",
      run = function()
        step_window(1)
      end,
    })
    rex.action({
      name = "session_window_previous",
      title = "Previous window in the current session",
      run = function()
        step_window(-1)
      end,
    })

    bind("c", "client.tab.new")
    bind("n", "session_window_next")
    bind("p", "session_window_previous")
    bind(",", "client.tab.rename")
    bind("shift+7", "client.tab.close")            -- &
    for i = 1, 9 do
      bind(tostring(i), "session_window_goto", { index = i })
    end

    -- splits
    bind("shift+5", "pane.split", { direction = "right" })  -- %
    bind("shift+2", "pane.split", { direction = "down" })   -- "

    -- panes
    bind("h", "pane.focus.left")
    bind("j", "pane.focus.down")
    bind("k", "pane.focus.up")
    bind("l", "pane.focus.right")
    bind("o", "pane.focus_next")
    bind("z", "pane.zoom")
    bind("x", "pane.close")
    bind("space", "pane.balance")
    bind("f", "pane.new_floating")

    -- sessions
    bind("shift+n", "session.new")
    bind("s", "session.switch")
    bind("w", "session.switch")
    bind("shift+4", "session.rename")              -- $
    bind("shift+9", "session.previous")            -- (
    bind("shift+0", "session.next")                -- )
  '';
}
