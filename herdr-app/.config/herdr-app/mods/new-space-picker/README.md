# New Space Picker

`new-space-picker` opens a native dialog for fuzzy-searching directories and creating a new space at the selected directory. Its companion mod, `new-space-picker-launcher`, provides the button and accepts a key command to open the dialog.

The picker scans only immediate child directories of its configured directory. Hidden directories are skipped. It also filters out directories already used by local spaces, including a project directory containing an existing space's terminal cwd. Selecting a result creates a local space named after that directory.

## Configure it in a layout

Add the launcher as a block in the layout where you want its button:

```json
{
  "id": "new-space-picker-launcher",
  "type": "block",
  "size": { "px": 152 },
  "content": {
    "mod": "new-space-picker-launcher",
    "props": {
      "directory": "~/Projects"
    }
  }
}
```

Set `directory` to a readable local path, either absolute (for example, `"/work/repos"`) or home-relative (for example, `"~/Developer"`). If omitted, it defaults to `~/Projects`. The path is passed from the launcher to the picker dialog.

Set `"hidden": true` in the launcher's `content.props` to render no button. Keep the launcher block in the layout so its key command can still reach it; use a 1 px block size to avoid reserving the button's width. Omit `hidden` or set it to `false` to show the button again.

## Configure a keypress

Add these bindings to the existing sections in `keys.json`:

```json
{
  "global": {
    "ctrl-shift-n": "new-space-picker-launcher.open"
  },
  "mod:new-space-picker": {
    "tab": "new-space-picker.toggle-selection",
    "shift-tab": "new-space-picker.focus-search",
    "up": "new-space-picker.previous",
    "down": "new-space-picker.next",
    "k": "new-space-picker.type-k",
    "j": "new-space-picker.type-j",
    "enter": "new-space-picker.accept"
  }
}
```

Merge these entries into the existing `global` and `mod:new-space-picker` sections rather than replacing other bindings. The global shortcut reaches the launcher while its copy is shown, so add the launcher block to any layout where you want the shortcut available.

In the picker, Tab starts result selection; Up/Down or `k`/`j` moves the highlight; Enter opens the selected result. Shift+Tab clears the highlight, focuses search, and selects the query text. When search has focus, `j` and `k` remain searchable characters.
