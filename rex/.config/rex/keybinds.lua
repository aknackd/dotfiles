-- Tabs
rex.bind("ctrl+shift+t", "client.tab.new")
rex.bind("ctrl+pagedown", "client.tab.next")
rex.bind("ctrl+pageup", "client.tab.previous")
rex.bind("cmd+shift+]", "client.tab.next")
rex.bind("cmd+shift+[", "client.tab.previous")

-- Sessions
rex.bind("ctrl+shift+pagedown", "session.next")
rex.bind("ctrl+shift+pageup", "session.previous")

-- Panes
rex.bind("ctrl+\\", "pane.split.right")
rex.bind("ctrl+-", "pane.split.down")
rex.bind("ctrl+shift+h", "pane.focus.left")
rex.bind("ctrl+shift+l", "pane.focus.right")
rex.bind("ctrl+shift+k", "pane.focus.up")
rex.bind("ctrl+shift+j", "pane.focus.down")
rex.bind("ctrl+shift+z", "pane.zoom")

-- Sidebar
rex.bind("cmd+s", "client.sidebar.toggle")
rex.bind("ctrl+s", "client.sidebar.toggle")

-- Actions
rex.bind("ctrl+shift+n", "open_project")
