import { Plugin, usePlugin } from "@opencode/plugin/tui";
import { createEffect, createSignal, onCleanup, onMount } from "solid-js";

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
    const [lastPromptAt, setLastPromptAt] = createSignal<number>();

    onMount(() => {
        const timer = setInterval(() => setNow(Date.now()), 1000);
        const stop = context.data.on("session.inbox.enqueued", (event) => {
            if (
                event.data.sessionID === props.sessionID &&
                event.data.item.type === "user"
            ) {
                setLastPromptAt(event.created);
            }
        });

        onCleanup(() => {
            clearInterval(timer);
            stop();
        });
    });

    createEffect(() => {
        const sessionID = props.sessionID;
        setLastPromptAt(undefined);

        void context.data.session.sync(sessionID).catch(() => {});
        void context.data.session.message
            .sync(sessionID)
            .then(() => {
                if (props.sessionID !== sessionID) return;

                const latestPrompt = context.data.session.message
                    .list(sessionID)
                    .reduce(
                        (latest, message) =>
                            message.type === "user"
                                ? Math.max(latest, message.time.created)
                                : latest,
                        0,
                    );

                if (latestPrompt > 0) {
                    setLastPromptAt((current) =>
                        Math.max(current ?? 0, latestPrompt),
                    );
                }
            })
            .catch(() => {});
    });

    const created = () =>
        context.data.session.get(props.sessionID)?.time.created;
    const duration = () => formatDuration(now() - (created() ?? now()));
    const lastPromptDuration = () => {
        const sentAt = lastPromptAt();
        return sentAt === undefined ? undefined : formatDuration(now() - sentAt);
    };

    return (
        <text fg={context.theme.text.muted}>
            ⏱ {duration()}
            {lastPromptDuration() ? (
                <>
                    {" ("}
                    <span
                        style={{
                            fg: context.theme.text.feedback.warning.base,
                        }}
                    >
                        {lastPromptDuration()}
                    </span>
                    {")"}
                </>
            ) : null}
            {" ·"}
        </text>
    );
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
