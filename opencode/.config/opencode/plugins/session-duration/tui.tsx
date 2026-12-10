import { Plugin, usePlugin } from "@opencode/plugin/tui";
import { createSignal, onCleanup, onMount } from "solid-js";

function formatDuration(milliseconds: number) {
    const totalSeconds = Math.floor(Math.max(0, milliseconds) / 1000);
    const hours = Math.floor(totalSeconds / 3600);
    const minutes = Math.floor((totalSeconds % 3600) / 60);
    const seconds = totalSeconds % 60;
    const pad = (value: number) => String(value).padStart(2, "0");

    if (hours > 0) {
        return `${hours}:${pad(minutes)}:${pad(seconds)}`;
    }

    return `${pad(minutes)}:${pad(seconds)}`;
}

function SessionDuration(props: { sessionID: string }) {
    const context = usePlugin();
    const [now, setNow] = createSignal(Date.now());

    onMount(() => {
        const timer = setInterval(() => setNow(Date.now()), 1000);
        void context.data.session.sync(props.sessionID).catch(() => {});

        onCleanup(() => clearInterval(timer));
    });

    const created = () =>
        context.data.session.get(props.sessionID)?.time.created;
    const duration = () => formatDuration(now() - (created() ?? now()));

    return <text fg={context.theme.text.muted}>⏱ {duration()} ·</text>;
}

export default Plugin.define({
    id: "dotfiles.session-duration",
    setup(context) {
        context.ui.slot({
            append: "prompt.footer.status",
            render: ({ sessionID }) =>
                sessionID ? <SessionDuration sessionID={sessionID} /> : null,
        });
    },
});
