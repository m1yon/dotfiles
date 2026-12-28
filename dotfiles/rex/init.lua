-- Migrated from Herdr (~/.config/herdr/config.toml). The prefix is ctrl+space.

-- Press the prefix twice to send ctrl+space to the terminal.
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })

-- General
rex.bind("ctrl+space>,", "client.settings")
rex.bind("ctrl+space>shift+r", "client.config.reload")

-- Sessions (Herdr workspaces)
rex.bind("ctrl+space>w", "session.switch")
rex.bind("ctrl+space>g", "session.switch")
rex.bind("ctrl+space>shift+n", "session.new")
rex.bind("ctrl+space>shift+w", "session.rename")
rex.bind("ctrl+space>shift+d", "session.close")

-- Tabs
rex.bind("ctrl+space>t", "client.tab.new")
rex.bind("ctrl+space>shift+t", "client.tab.rename")
rex.bind("ctrl+space>[", "client.tab.previous")
rex.bind("ctrl+space>]", "client.tab.next")
rex.bind("ctrl+space>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+space>2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+space>3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+space>4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+space>5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+space>6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+space>7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+space>8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+space>9", "client.tab.goto", { index = 9 })
rex.bind("ctrl+space>d", "client.tab.close")

-- Panes
rex.bind("ctrl+space>shift+p", "pane.rename")
rex.bind("ctrl+space>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+space>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+space>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+space>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+space>shift+h", "pane.move", { direction = "left" })
rex.bind("ctrl+space>shift+j", "pane.move", { direction = "down" })
rex.bind("ctrl+space>shift+k", "pane.move", { direction = "up" })
rex.bind("ctrl+space>shift+l", "pane.move", { direction = "right" })
rex.bind("ctrl+space>tab", "pane.focus_next")
rex.bind("ctrl+space>shift+tab", "pane.focus_previous")
rex.bind("ctrl+space>v", "pane.split", { direction = "right" })
rex.bind("ctrl+space>s", "pane.split", { direction = "down" })
rex.bind("ctrl+space>c", "pane.close")
rex.bind("ctrl+space>z", "pane.zoom")
rex.bind("ctrl+space>b", "client.sidebar.toggle")

-- Resize mode
rex.mode("resize", { exclusive = true })
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/escape", "client.mode.exit")
rex.bind("ctrl+space>r", "client.mode.enter", { name = "resize" })
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })

-- Migrated from Ghostty: super+s=text:\x13, which is ctrl+s.
rex.bind("cmd+s", "pane.send_key", { key = "ctrl+s" })

-- Remote hosts
rex.host({ label = "nixbook", endpoint = "ssh://nixbook-tailnet" })
