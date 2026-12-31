import Quickshell
import Quickshell.Services.Polkit
import QtQuick

// The password a program needs before it may change the system. The shell
// is the session's polkit agent (Plasma's own is kept from starting, as
// plasmashell is): what polkit asks comes up as our confirmation, with a
// lock and a password field, as a Mac asks. A wrong password shakes it and
// asks again; Cancel, Escape or a click beside it refuses.
Scope {
    id: authorization

    // Our dialog is up for the request in hand.
    property bool asking: false
    // For a sheet to reach (tools/qmlshot/sheets/desktop-password.qml).
    readonly property alias agent: agent

    function requesterFor(flow) {
        const actionId = String(flow?.actionId ?? "").toLowerCase();
        if (actionId.startsWith("org.freedesktop.timedate1.")
            || actionId.startsWith("org.freedesktop.hostname1.")
            || actionId.startsWith("org.freedesktop.systemd1.")
            || actionId.startsWith("org.opensuse.cupspkhelper.")
            || actionId.startsWith("org.freedesktop.networkmanager.")
            || actionId.startsWith("org.freedesktop.accounts."))
            return { name: Tr.t("System Settings"), icon: Quickshell.iconPath("org.ambrosia.settings", "") };
        if (actionId.startsWith("org.freedesktop.packagekit.") || actionId.startsWith("org.kde.discover."))
            return { name: Tr.t("Software Update"), icon: Quickshell.iconPath("org.ambrosia.settings", "") };
        if (actionId.startsWith("org.freedesktop.udisks2."))
            return { name: "Disk Utility", icon: Quickshell.iconPath("org.ambrosia.diskutility", "") };
        const iconFromFlow = flow?.iconName ? Quickshell.iconPath(flow.iconName, "") : "";
        if (Apps.activeName) {
            const entry = Apps.entryFor(Apps.activeId, Apps.activeName);
            const iconName = entry?.icon ? Apps.iconName(entry.icon) : "";
            const appIcon = iconFromFlow || (iconName ? Quickshell.iconPath(iconName, "") : "");
            return { name: Apps.activeName, icon: appIcon };
        }
        return { name: "", icon: iconFromFlow };
    }

    function ask() {
        const flow = agent.flow;
        if (asking || !agent.isActive || !flow || !flow.isResponseRequired) return;
        const who = flow.selectedIdentity?.displayName ?? "";
        const req = requesterFor(flow);
        const ids = Array.from(flow.identities ?? []);
        const names = ids.map(id => id?.displayName || "").filter(Boolean);
        const rawMsg = String(flow.message ?? "").trim();
        const title = req.name
            ? Tr.fmt("%1 wants to make changes.", req.name)
            : (rawMsg || Tr.t("Authentication is required."));
        const prompt = who
            ? Tr.fmt("Enter the password for “%1” to allow this.", who)
            : Tr.t("Enter your password to allow this.");
        const body = req.name && rawMsg ? `${rawMsg}\n\n${prompt}` : prompt;
        const targetScreen = (Quickshell.screens && Quickshell.screens.length > 0) ? Quickshell.screens[0] : null;
        if (!targetScreen) {
            flow.cancelAuthenticationRequest();
            return;
        }
        asking = true;
        Popups.confirm(targetScreen, {
            glyph: "lock",
            appIcon: req.icon,
            title: title,
            text: body,
            account: who,
            accounts: names,
            selectAccount: idx => {
                if (idx >= 0 && idx < ids.length && ids[idx])
                    flow.selectedIdentity = ids[idx];
            },
            placeholder: Tr.t("Password"),
            password: true,
            // An answer that isn't a secret (a code read off a device) is shown.
            shown: flow.responseVisible,
            accept: Tr.t("OK"),
            // Stays up until polkit has said yes or no.
            hold: true,
            action: answer => flow.submit(answer),
            cancel: () => {
                authorization.asking = false;
                flow.cancelAuthenticationRequest();
            },
        });
    }

    function done() {
        if (!asking) return;
        asking = false;
        Popups.finish();
    }

    PolkitAgent {
        id: agent
        onAuthenticationRequestStarted: authorization.ask()
        onIsActiveChanged: isActive ? authorization.ask() : authorization.done()
    }

    Connections {
        target: agent.flow
        function onIsResponseRequiredChanged() { authorization.ask(); }
        // Polkit starts over for the same account by itself.
        function onAuthenticationFailed() {
            if (authorization.asking) {
                Session.sound("bell");
                Popups.refused();
            }
        }
        function onAuthenticationSucceeded() { authorization.done(); }
        function onAuthenticationRequestCancelled() { authorization.done(); }
    }
}
