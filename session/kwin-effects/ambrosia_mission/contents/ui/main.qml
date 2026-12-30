import QtQuick
import org.kde.kwin as KWin
import org.kde.kirigami as Kirigami
import Ambrosia

// Mission Control: every window of this desktop spread out so each can be
// seen, under a strip of the desktops (a Mac's Spaces), with the menu bar
// and the Dock left where they are. The same spread with one app's windows
// only is a Mac's App Exposé. A click on a window goes to it; Esc, a click
// beside the windows or the key again leaves.
//
// KWin draws nothing else while this is up (a scene effect), so what stays
// on screen is drawn here: MissionScreen.qml, once a screen.
KWin.SceneEffect {
    id: effect

    // "all": this desktop's windows and the desktops' strip. "app": the
    // front app's windows, minimized ones too, on every desktop.
    property string mode: "all"
    // The app whose windows "app" shows, as KWin knows it.
    property string appClass: ""
    // Whether the windows are spread out. Off first, so they fly back, and
    // the effect ends when they have.
    property bool shown: false
    // The active window when Mission Control opened, restored on Escape/cancel
    // if KWin leaves activeWindow null after releasing the SceneEffect grab.
    property var prevActiveWindow: null
    property bool pickedWindow: false
    readonly property bool reduceMotion: Kirigami.Units.longDuration === 0
    readonly property int duration: reduceMotion ? 0
        : ((configuration.Duration ?? 0) > 0 ? configuration.Duration : Theme.exit.smooth.duration)

    function markPicked() {
        pickedWindow = true;
    }

    function finishHide() {
        effect.visible = false;
        if (!pickedWindow) {
            const prev = prevActiveWindow;
            if (prev && !prev.deleted && !prev.minimized
                && (!KWin.Workspace.activeWindow || KWin.Workspace.activeWindow === prev)) {
                KWin.Workspace.activeWindow = prev;
            }
        }
        prevActiveWindow = null;
        pickedWindow = false;
    }

    function show(what) {
        if (visible && shown && mode === what) {
            hide();
            return;
        }
        const front = KWin.Workspace.activeWindow;
        if (what === "app") {
            if (!front || front.deleted || front.skipSwitcher || !(front.normalWindow || front.dialog)) return;
            const cls = String(front.resourceClass || "");
            if (!cls) return;
            appClass = cls;
        }
        if (!visible) {
            prevActiveWindow = (front && !front.deleted && (front.normalWindow || front.dialog)) ? front : null;
            pickedWindow = false;
        }
        leave.stop();
        mode = what;
        visible = true;
        shown = true;
    }

    function hide() {
        if (!visible) return;
        shown = false;
        if (duration <= 0)
            finishHide();
        else
            leave.restart();
    }

    // Trackpad gesture preferences from Settings ▸ Trackpad ▸ More Gestures.
    readonly property int missionFingers: configuration.MissionControlFingers ?? 3
    readonly property int appExposeFingers: configuration.AppExposeFingers ?? 3
    readonly property bool pinchSearchEnabled: configuration.PinchSearch ?? true
    readonly property bool showDesktopEnabled: configuration.ShowDesktop ?? true

    // Fingers on a trackpad: up for Mission Control, down for the app's
    // windows, and the other way out of either.
    function swipe(up, fingers) {
        if (visible && shown) {
            if ((mode === "all") !== up && (fingers === missionFingers || fingers === appExposeFingers))
                hide();
            return;
        }
        if (up && missionFingers === fingers) show("all");
        else if (!up && appExposeFingers === fingers) show("app");
    }

    Timer {
        id: leave
        interval: effect.duration
        onTriggered: effect.finishHide()
    }

    delegate: MissionScreen { mission: effect }

    // A Mac's ⌃↑ and ⌃↓. Ctrl with an arrow is an app's own here (by word
    // in text), so the keys are chords nothing else has, and the Mac-first
    // keyboard (packaging/keyd) presses them for ⌃↑ and ⌃↓.
    KWin.ShortcutHandler {
        name: "Ambrosia Mission Control"
        text: "Mission Control"
        sequence: "Meta+Ctrl+Alt+Up"
        onActivated: effect.show("all")
    }

    KWin.ShortcutHandler {
        name: "Ambrosia App Windows"
        text: "Application Windows"
        sequence: "Meta+Ctrl+Alt+Down"
        onActivated: effect.show("app")
    }

    // A Mac's fingers up and down, three of them (its setting as it comes)
    // or four, honoring Settings ▸ Trackpad ▸ More Gestures.
    KWin.SwipeGestureHandler {
        direction: KWin.SwipeGestureHandler.Direction.Up
        fingerCount: 3
        onActivated: effect.swipe(true, 3)
    }
    KWin.SwipeGestureHandler {
        direction: KWin.SwipeGestureHandler.Direction.Down
        fingerCount: 3
        onActivated: effect.swipe(false, 3)
    }
    KWin.SwipeGestureHandler {
        direction: KWin.SwipeGestureHandler.Direction.Up
        fingerCount: 4
        onActivated: effect.swipe(true, 4)
    }
    KWin.SwipeGestureHandler {
        direction: KWin.SwipeGestureHandler.Direction.Down
        fingerCount: 4
        onActivated: effect.swipe(false, 4)
    }

    // A Mac's pinch with the thumb and three fingers brings up its apps:
    // here, Search, where apps are found. The same fingers spread show the
    // desktop, and pinched again bring the windows back (the windows
    // effect's Show Desktop, session/kwin-effects/ambrosia_windows). An
    // effect can't run a program or reach another effect, so each is a
    // shortcut pressed by name through KDE's shortcut service. Not while
    // Mission Control is up.
    component Press: KWin.DBusCall {
        service: "org.kde.kglobalaccel"
        dbusInterface: "org.kde.kglobalaccel.Component"
        method: "invokeShortcut"
    }
    Press { id: search; path: "/component/kwin"; arguments: ["Ambrosia Spotlight"] }
    Press { id: notifications; path: "/component/org_ambrosia_notifications_desktop"; arguments: ["_launch"] }
    Press { id: quicknote; path: "/component/org_ambrosia_quicknote_desktop"; arguments: ["_launch"] }
    Press { id: controlcenter; path: "/component/org_ambrosia_controlcenter_desktop"; arguments: ["_launch"] }
    Press { id: sleepDisplay; path: "/component/org_ambrosia_sleepdisplay_desktop"; arguments: ["_launch"] }
    Press { id: aside; path: "/component/kwin"; arguments: ["Ambrosia Windows Aside"] }
    Press { id: back; path: "/component/kwin"; arguments: ["Ambrosia Windows Back"] }

    // Whether the spread has put the windows aside: the windows effect
    // brings them back when any window comes forward, so that ends it here.
    property bool desktopShown: false
    Connections {
        target: KWin.Workspace
        function onWindowActivated(window) {
            if (window && window.normalWindow) effect.desktopShown = false;
        }
    }
    KWin.PinchGestureHandler {
        direction: KWin.PinchGestureHandler.Direction.Expanding
        fingerCount: 4
        onActivated: {
            if (effect.visible || !effect.showDesktopEnabled) return;
            effect.desktopShown = true;
            aside.call();
        }
    }
    KWin.PinchGestureHandler {
        direction: KWin.PinchGestureHandler.Direction.Contracting
        fingerCount: 4
        onActivated: {
            if (effect.visible) return;
            if (effect.desktopShown) {
                effect.desktopShown = false;
                back.call();
            } else if (effect.pinchSearchEnabled) {
                search.call();
            }
        }
    }

    // Hot Corners configured in Settings ▸ Desktop & Dock ▸ Hot Corners…
    // ("desktop" and "lock" are handled natively by KWin [ElectricBorders]).
    readonly property string cornerTopLeft: String(configuration.CornerTopLeft ?? "none")
    readonly property string cornerTopRight: String(configuration.CornerTopRight ?? "none")
    readonly property string cornerBottomLeft: String(configuration.CornerBottomLeft ?? "none")
    readonly property string cornerBottomRight: String(configuration.CornerBottomRight ?? "none")

    function isMissionCorner(action) {
        return action === "overview" || action === "windows" || action === "search"
            || action === "notifications" || action === "quicknote"
            || action === "controlcenter" || action === "sleep";
    }
    function runHotCorner(action) {
        if (action === "overview") effect.show("all");
        else if (action === "windows") effect.show("app");
        else if (action === "search") search.call();
        else if (action === "notifications") notifications.call();
        else if (action === "quicknote") quicknote.call();
        else if (action === "controlcenter") controlcenter.call();
        else if (action === "sleep") sleepDisplay.call();
    }

    KWin.ScreenEdgeHandler {
        edge: KWin.ScreenEdgeHandler.TopLeftEdge
        mode: KWin.ScreenEdgeHandler.Pointer
        enabled: effect.isMissionCorner(effect.cornerTopLeft)
        onActivated: effect.runHotCorner(effect.cornerTopLeft)
    }
    KWin.ScreenEdgeHandler {
        edge: KWin.ScreenEdgeHandler.TopRightEdge
        mode: KWin.ScreenEdgeHandler.Pointer
        enabled: effect.isMissionCorner(effect.cornerTopRight)
        onActivated: effect.runHotCorner(effect.cornerTopRight)
    }
    KWin.ScreenEdgeHandler {
        edge: KWin.ScreenEdgeHandler.BottomLeftEdge
        mode: KWin.ScreenEdgeHandler.Pointer
        enabled: effect.isMissionCorner(effect.cornerBottomLeft)
        onActivated: effect.runHotCorner(effect.cornerBottomLeft)
    }
    KWin.ScreenEdgeHandler {
        edge: KWin.ScreenEdgeHandler.BottomRightEdge
        mode: KWin.ScreenEdgeHandler.Pointer
        enabled: effect.isMissionCorner(effect.cornerBottomRight)
        onActivated: effect.runHotCorner(effect.cornerBottomRight)
    }
}
