-- Rex-only leader: Cmd+; (press, release, then type the suffix).
-- Keep LazyVim's Ctrl+h/j/k/l and Space leader inside the terminal.
rex.bind("cmd+;>h", "pane.focus", { direction = "left" })
rex.bind("cmd+;>j", "pane.focus", { direction = "down" })
rex.bind("cmd+;>k", "pane.focus", { direction = "up" })
rex.bind("cmd+;>l", "pane.focus", { direction = "right" })

-- LazyVim's window layout shortcuts: -, |, wd, wm.
rex.bind("cmd+;>-", "pane.split", { direction = "down" })
rex.bind("cmd+;>shift+\\", "pane.split", { direction = "right" })
rex.bind("cmd+;>w>d", "pane.close")
rex.bind("cmd+;>w>m", "pane.zoom")

-- LazyVim's tab group: Tab followed by the tab command.
rex.bind("cmd+;>tab>tab", "client.tab.new")
rex.bind("cmd+;>tab>[", "client.tab.previous")
rex.bind("cmd+;>tab>]", "client.tab.next")
rex.bind("cmd+;>tab>d", "client.tab.close")
rex.bind("cmd+;>tab>o", "client.tab.close_others")
