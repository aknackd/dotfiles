import { View, div } from "gpui-kit";
import { h_flex } from "gpui-base";
import { checking, nextCommand, openOverlay, props, theme } from "herdr";
import { svg } from "gpui";

export default class NewSpacePickerLauncher extends View {
  init(_props, cx) {
    this.width = 0;
    if (!checking()) {
      cx.spawn(async (taskCx) => {
        for (;;) {
          const command = (await nextCommand()).split(".").pop();
          if (command !== "open") continue;
          this.openPicker();
          taskCx.notify();
        }
      });
    }
  }

  openPicker() {
    const directory = props()?.directory ?? "~/Projects";
    openOverlay({
      mod: "new-space-picker",
      props: { directory },
      kind: "dialog",
      modal: true,
      width: 720,
      height: 600,
    });
  }

  render() {
    if (props()?.hidden === true) {
      return div().id("new-space-picker-launcher-hidden").size_full();
    }

    const t = theme();
    const compact = this.width > 0 && this.width < 140;

    return h_flex()
      .id("new-space-picker-launcher")
      .size_full()
      .items_center()
      .when(compact, (element) => element.justify_center())
      .when(!compact, (element) => element.px(12))
      .on_size_change((size, cx) => {
        if (this.width !== size.width) {
          this.width = size.width;
          cx.notify();
        }
      })
      .child(
        h_flex()
          .id("open-new-space-picker")
          .h(24)
          .gap(4)
          .px(compact ? 0 : 4)
          .items_center()
          .rounded(8)
          .cursor_pointer()
          .text_color(t.muted)
          .hover((style) => style.bg(t.hover))
          .tooltip("New Space")
          .on_click(() => this.openPicker())
          // .child(div().font_semibold().text_color(t.accent).child("＋"))
          .child(svg("mods/new-space-picker-launcher/plus.svg").size(15))
          .when(!compact, (element) => element.child(div().text_size(13).child("New Space"))),
      );
  }
}
