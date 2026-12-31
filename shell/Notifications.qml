import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import QtQuick
import Ambrosia

// Notification banners, top right; NotificationStore keeps what they show.
// A banner slides in from the edge of the screen and leaves after a few
// seconds, or stays until answered when it's urgent or its app says it never
// expires; clicking it runs the notification's default action. Banners step
// aside while the control center or the notification center is open.
Scope {
    // Built afresh per first screen, as the menu bar is per screen: a window
    // whose screen goes away (a monitor unplugged, a switch to a console)
    // doesn't come back on its own. The store stays, and with it the
    // banners being shown.
    Variants {
        model: Quickshell.screens.slice(0, 1)

        PanelWindow {
            id: banners

            required property ShellScreen modelData

            readonly property int bannerWidth: 344
            // Out past the screen's edge.
            readonly property int offscreen: bannerWidth + Theme.space.s6
            readonly property bool away: (Popups.kind === "controlCenter" || Popups.kind === "notificationCenter") && Popups.screen === screen

            screen: modelData
            // Up while the last banner slides away, then gone: a Transition
            // of a view never says it is running, and one that was read
            // here kept an empty window on the screen for good.
            visible: NotificationStore.banners.count > 0 || lingering.running
            Timer {
                id: lingering
                interval: Theme.exit.smooth.duration + 60
            }
            Connections {
                target: NotificationStore.banners
                function onCountChanged() {
                    if (NotificationStore.banners.count === 0) lingering.restart();
                }
            }
            anchors { top: true; right: true }
            // Room for the shadow on the left and below; 12pt below bar, 16pt from right edge (macOS 26).
            // Ignore layer exclusiveZone so the menu bar's zone never double-offsets margins.top.
            margins.top: Settings.menuBarHeight + 12
            implicitWidth: bannerWidth + Theme.space.s8 + 16
            implicitHeight: Math.max(96, stack.height + Theme.space.s8)
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "ambrosia-notifications"
            mask: Region { item: banners.away ? nothing : stack }
            BackgroundEffect.blurRegion: Region {
                regions: {
                    stack.count;
                    const list = [];
                    if (banners.away) return list;
                    const children = stack.contentItem.children;
                    for (let i = 0; i < children.length; i++) {
                        if (children[i].blurArea) list.push(children[i].blurArea);
                    }
                    return list;
                }
            }

            Item { id: nothing }

            ListView {
                id: stack
                LayoutMirroring.enabled: Tr.isRtl
                LayoutMirroring.childrenInherit: true
                anchors { top: parent.top; right: parent.right; rightMargin: 16 }
                width: banners.bannerWidth
                height: contentHeight
                spacing: 6
                interactive: false
                model: NotificationStore.banners
                opacity: banners.away ? 0 : 1
                transform: Translate {
                    x: (banners.away && !Settings.reduceMotion) ? banners.offscreen : 0
                    Behavior on x { NumberAnimation { duration: Settings.reduceMotion ? 0 : (banners.away ? Theme.exit.smooth.duration : Theme.spring.smooth.duration); easing.type: Easing.OutQuart } }
                }
                Behavior on opacity { NumberAnimation { duration: banners.away ? Theme.fade.fast : Theme.fade.base } }

                // In on the smooth spring, out on its quicker exit (or pure cross-fade with Reduce Motion).
                add: Transition {
                    NumberAnimation { property: "x"; from: Settings.reduceMotion ? 0 : banners.offscreen; to: 0; duration: Settings.reduceMotion ? 0 : Theme.spring.smooth.duration; easing.type: Easing.OutQuart }
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.fade.base }
                }
                remove: Transition {
                    NumberAnimation { property: "x"; to: Settings.reduceMotion ? 0 : banners.offscreen; duration: Settings.reduceMotion ? 0 : Theme.exit.smooth.duration; easing.type: Easing.OutQuart }
                    NumberAnimation { property: "opacity"; to: 0; duration: Theme.fade.fast }
                }
                // One pushed down while still arriving has its arrival cut
                // short: this finishes it, or it would stay faint and aside.
                displaced: Transition {
                    NumberAnimation { property: "y"; duration: Settings.reduceMotion ? 0 : Theme.spring.smooth.duration; easing.type: Easing.OutQuart }
                    NumberAnimation { property: "x"; to: 0; duration: Settings.reduceMotion ? 0 : Theme.spring.smooth.duration; easing.type: Easing.OutQuart }
                    NumberAnimation { property: "opacity"; to: 1; duration: Theme.fade.base }
                }

                delegate: NotificationCard {
                    id: banner
                    required property int nid
                    readonly property var notification: NotificationStore.live(nid)
                    readonly property Region blurArea: Region { item: banner; radius: 19 }
                    readonly property var entry: notification ? NotificationStore.entryOf(notification) : null

                    width: banners.bannerWidth
                    appName: notification?.appName || entry?.name || ""
                    iconSource: notification ? NotificationStore.iconOf(notification, entry) : ""
                    iconPlain: notification ? NotificationStore.plainOf(notification, entry) : false
                    summary: notification ? NotificationStore.summaryOf(notification) : ""
                    body: notification ? NotificationStore.bodyOf(notification) : ""
                    // Its actions other than the default one (a click on the banner).
                    buttons: notification ? notification.actions.filter(a => a.identifier !== "default") : []

                    onActivated: NotificationStore.openLive(nid)
                    onCloseClicked: notification?.dismiss()
                    onCloseAllClicked: NotificationStore.clearBanners()
                    onSwipedDismiss: NotificationStore.bannerDone(banner.nid)
                    onContextRequested: (gx, gy) => {
                        const app = banner.appName;
                        const items = [];
                        const copyBody = [banner.summary, banner.body].filter(s => s && s.trim() !== "").join("\n");
                        if (copyBody !== "") {
                            items.push({
                                text: Tr.t("Copy Notification Text"),
                                action: () => Session.copyText(copyBody)
                            });
                            items.push({ separator: true });
                        }
                        for (const entry of NotificationStore.appMenuEntries(app, () => NotificationStore.bannerDone(banner.nid)))
                            items.push(entry);
                        items.push({ text: Tr.t("Notification Settings…"), action: () => Session.settings("notifications") });
                        items.push({ separator: true });
                        items.push({ text: Tr.t("Dismiss"), action: () => banner.notification?.dismiss() });
                        if (NotificationStore.banners.count > 1)
                            items.push({ text: Tr.t("Clear All Banners"), action: () => NotificationStore.clearBanners() });
                        const sx = banners.modelData.width - banners.implicitWidth + gx;
                        Popups.openMenu(banners.modelData, "notif-banner", items, Math.max(8, sx - 200), Math.max(8, gy));
                    }

                    // Leaves on its own unless urgent or the app says it never expires (0: a
                    // pairing request waits for its answer, and expiring it would refuse); the
                    // app may ask for longer. Quickshell gives the timeout in milliseconds.
                    Timer {
                        running: banner.notification !== null
                            && banner.notification.urgency !== NotificationUrgency.Critical
                            && !(Settings.notificationsAlerts ?? []).includes(banner.appName)
                            && banner.notification.expireTimeout !== 0 && !banner.hovered
                        interval: banner.notification?.expireTimeout > 0
                            ? Math.min(Math.max(1000, banner.notification.expireTimeout), 60000)
                            : 5000
                        onTriggered: NotificationStore.bannerDone(banner.nid)
                    }
                }
            }
        }
    }
}
