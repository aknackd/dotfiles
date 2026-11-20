import { View, div, svg } from "gpui-kit";
import { h_flex, v_flex, Input, InputState, ScrollHandle } from "gpui-base";
import { closeOverlay, home, nextCommand, panes, props, run, spaces, theme, checking } from "herdr";
import * as fs from "fs/promises";

const RESULT_LIMIT = 80;

async function directoriesAtDepthOne(root) {
  const entries = await fs.readdir(root, { withFileTypes: true });
  return entries
    .filter((entry) => entry.isDirectory() && !entry.name.startsWith("."))
    .map((entry) => ({
      name: entry.name,
      path: root.endsWith("/") ? `${root}${entry.name}` : `${root}/${entry.name}`,
      relative: entry.name,
    }))
    .sort((a, b) => a.name.localeCompare(b.name));
}

function fuzzyScore(candidate, query) {
  const text = candidate.toLowerCase();
  const search = query.toLowerCase();
  let cursor = 0;
  let previous = -2;
  let first = -1;
  let score = 0;

  for (const char of search) {
    const index = text.indexOf(char, cursor);
    if (index < 0) return null;
    if (first < 0) first = index;

    if (index === previous + 1) score += 12;
    if (index === 0 || text[index - 1] === "/") score += 9;
    else if (index > 0 && /[^a-z0-9]/.test(text[index - 1])) score += 4;
    score -= (index - cursor) * 0.4;

    previous = index;
    cursor = index + 1;
  }

  return score - first * 0.05 - text.length * 0.002;
}

function searchDirectories(directories, query) {
  if (!query.trim()) {
    return {
      items: directories.slice(0, RESULT_LIMIT),
      total: directories.length,
    };
  }

  const matches = [];
  for (const directory of directories) {
    const score = fuzzyScore(directory.relative, query.trim());
    if (score !== null) matches.push({ directory, score });
  }
  matches.sort(
    (a, b) => b.score - a.score || a.directory.relative.localeCompare(b.directory.relative),
  );

  return {
    items: matches.slice(0, RESULT_LIMIT).map((match) => match.directory),
    total: matches.length,
  };
}

function normalizePath(path) {
  return path.replace(/\/+$/, "") || "/";
}

function expandDirectory(directory) {
  if (directory === "~") return home();
  if (directory.startsWith("~/")) return `${home()}${directory.slice(1)}`;
  return directory;
}

export default class NewSpacePicker extends View {
  init(_props, cx) {
    const configuredDirectory = props()?.directory;
    this.directoryLabel =
      typeof configuredDirectory === "string" && configuredDirectory.trim()
        ? configuredDirectory.trim()
        : "~/Projects";
    this.root = normalizePath(expandDirectory(this.directoryLabel));
    this.directories = [];
    this.query = "";
    this.loading = false;
    this.error = null;
    this.selecting = false;
    this.selectedIndex = 0;
    this.dialogFocus = cx.focus_handle();
    this.resultsScroll = ScrollHandle.new();
    this.search = InputState.new({
      placeholder: `Fuzzy search in ${this.directoryLabel}...`,
    });

    this.search.on("change", (_event, cx) => {
      this.query = this.search.value();
      this.selectedIndex = this.selecting ? 0 : -1;
      this.resultsScroll.scroll_to_item(0);
      cx.notify();
    });
    if (!checking()) {
      this.loading = true;
      this.search.focus();
      cx.spawn(async (taskCx) => {
        try {
          this.directories = await directoriesAtDepthOne(this.root);
        } catch (error) {
          this.error = error instanceof Error ? error.message : String(error);
        }
        this.loading = false;
        taskCx.notify();
      });
      cx.spawn(async (taskCx) => {
        for (;;) {
          const command = (await nextCommand()).split(".").pop();
          if (command === "toggle-selection") {
            this.toggleSelection();
          } else if (command === "previous") {
            if (this.selecting) this.moveSelection(-1);
          } else if (command === "next") {
            if (this.selecting) this.moveSelection(1);
          } else if (command === "type-k") {
            if (this.selecting) this.moveSelection(-1);
            else this.insertSearchText("k");
          } else if (command === "type-j") {
            if (this.selecting) this.moveSelection(1);
            else this.insertSearchText("j");
          } else if (command === "focus-search") {
            this.focusSearch(true);
          } else if (command === "accept") {
            this.acceptSelection();
          } else {
            continue;
          }
          taskCx.notify();
        }
      });
    }
  }

  select(directory) {
    const overlay = props()?.overlay;
    if (overlay) closeOverlay(overlay);
    run("space.new", {
      name: directory.name,
      folder: directory.path,
    });
  }

  toggleSelection() {
    if (this.selecting) return this.focusSearch();
    this.selecting = true;
    this.selectedIndex = 0;
    this.dialogFocus.focus();
    this.resultsScroll.scroll_to_item(0);
  }

  focusSearch(selectAll = false) {
    this.selecting = false;
    this.selectedIndex = -1;
    this.search.focus();
    if (selectAll) {
      this.search.set_selected_range({ start: 0, end: this.search.value().length });
    }
  }

  insertSearchText(character) {
    const value = this.search.value();
    const range = this.search.selected_range();
    const start = Math.max(0, Math.min(range.start, value.length));
    const end = Math.max(start, Math.min(range.end, value.length));
    const next = `${value.slice(0, start)}${character}${value.slice(end)}`;
    const cursor = start + character.length;
    this.search.set_value(next);
    this.search.set_selected_range({ start: cursor, end: cursor });
    this.query = next;
    this.selectedIndex = -1;
    this.resultsScroll.scroll_to_item(0);
  }

  moveSelection(direction) {
    const items = searchDirectories(this.availableDirectories(), this.query).items;
    if (!items.length) return;
    this.selectedIndex = (this.selectedIndex + direction + items.length) % items.length;
    this.resultsScroll.scroll_to_item(this.selectedIndex);
  }

  availableDirectories() {
    const localSpaces = spaces().filter((space) => space.machine === null);
    const localTabs = new Set(localSpaces.flatMap((space) => space.tabs.map((tab) => tab.id)));
    const existingFolders = [
      ...localSpaces.map((space) => space.folder),
      ...panes()
        .filter((pane) => localTabs.has(pane.tab))
        .map((pane) => pane.cwd),
    ]
      .filter(Boolean)
      .map(normalizePath);

    return this.directories.filter((directory) => {
      const path = normalizePath(directory.path);
      return !existingFolders.some((folder) => path === folder || folder.startsWith(`${path}/`));
    });
  }

  acceptSelection() {
    const items = searchDirectories(this.availableDirectories(), this.query).items;
    const choice = items[this.selecting ? this.selectedIndex : 0];
    if (choice) this.select(choice);
  }

  render() {
    const t = theme();
    const result = searchDirectories(this.availableDirectories(), this.query);
    const rows = result.items.map((directory, index) =>
      h_flex()
        .id(`directory-${index}`)
        .h(36)
        .px(10)
        .gap(12)
        .items_center()
        .rounded(6)
        .cursor_pointer()
        .when(this.selecting && index === this.selectedIndex, (style) =>
          style.bg(t.selected).border(1).border_color(t.accent),
        )
        .hover((style) => style.bg(t.hover))
        .on_hover((hovered, cx) => {
          if (hovered && this.selecting && this.selectedIndex !== index) {
            this.selectedIndex = index;
            cx.notify();
          }
        })
        .on_click(() => this.select(directory))
        .child(div().truncate().font_bold().text_color(t.foreground).child(directory.name))
        .child(div().flex_1().truncate().text_size(10).text_color(t.muted).child(directory.path)),
    );

    let summary = `${result.total} available directories`;
    if (result.total > RESULT_LIMIT) {
      summary = `Showing ${RESULT_LIMIT} of ${result.total} available directories`;
    }
    if (this.loading) summary = `Scanning ${this.directoryLabel}…`;
    if (this.error) summary = `Could not read ${this.directoryLabel}: ${this.error}`;

    const emptyMessage = this.loading
      ? "Loading…"
      : this.error
        ? `Check that ${this.directoryLabel} exists and is readable.`
        : "No matching unused directories.";

    return v_flex()
      .id("new-space-picker")
      .size_full()
      .track_focus(this.dialogFocus)
      .p(18)
      .gap(12)
      .bg(t.surface)
      .text_color(t.foreground)
      .child(
        h_flex()
          .items_center()
          .justify_between()
          .child(v_flex().gap(3).child(div().text_size(17).font_semibold().child("New Space")))
          .child(
            div()
              .id("close-picker")
              .size(28)
              .flex()
              .items_center()
              .justify_center()
              .rounded(6)
              .cursor_pointer()
              .text_color(t.muted)
              .hover((style) => style.bg(t.hover).text_color(t.foreground))
              .on_click(() => {
                const overlay = props()?.overlay;
                if (overlay) closeOverlay(overlay);
              })
              .child(svg("mods/new-space-picker/x.svg").size(15)),
            // .child("×"),
          ),
      )
      .child(
        h_flex()
          .h(40)
          .px(10)
          .gap(8)
          .items_center()
          .rounded(7)
          .border(1)
          .border_color(t.border)
          .bg(t.background)
          .child(svg("mods/new-space-picker/search.svg").size(15).text_color(t.muted))
          // .child(div().text_color(t.muted).text_size(25).child("⌕"))
          .child(Input.new(this.search).flex_1()),
      )
      .child(
        div()
          .h(18)
          .text_size(11)
          .text_color(this.error ? t.blocked : t.dim)
          .child(summary),
      )
      .child(
        v_flex()
          .id("directory-results")
          .flex_1()
          .gap(2)
          .overflow_y_scrollbar()
          .track_scroll(this.resultsScroll)
          .children(
            rows.length
              ? rows
              : [div().px(10).py(14).text_size(13).text_color(t.muted).child(emptyMessage)],
          ),
      )
      .child(
        div()
          .text_size(11)
          .text_color(t.dim)
          .child(
            this.selecting
              ? "↑/↓ or j/k move · Enter opens selected · Shift+Tab clears selection"
              : "Type to filter · Enter opens best match · Tab selects results · Shift+Tab clears selection",
          ),
      );
  }
}
