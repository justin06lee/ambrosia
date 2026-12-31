import QtCore
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import org.kde.plasma.private.sessions
import org.kde.plasma.private.mpris as Mpris
import Ambrosia

// Ambrosia's lock screen: the login screen's own picture (Login.qml is the
// SDDM theme's Main.qml) for the one account, over the user's desktop
// picture, which KDE's locker draws behind this from kscreenlockerrc (the
// shell keeps that in step with its own; shell/Wallpaper.qml).
//
// KDE's locker (kscreenlocker_greet) loads this from the Plasma shell
// package the session names (/etc/xdg/ambrosia/plasmashellrc) and hands it
// `authenticator`, `kscreenlocker_userName`, `kscreenlocker_userImage` and
// `wallpaper`. A file here that doesn't load makes it fall back to its
// built-in screen; one that loads and doesn't unlock keeps its user out,
// so the talk with PAM below is as Plasma's own lock screen has it, and
// `loginctl unlock-session` from a console always lets in.
//
// To look at it without locking:
//   /usr/lib/kscreenlocker_greet --testing --shell org.ambrosia.desktop
Item {
    id: lock
    readonly property string localeName: String(Qt.locale().name || "en_US")
    readonly property bool isKorean: /^ko(?:$|[_-])/i.test(localeName)
    readonly property bool isArabic: /^ar(?:$|[_-])/i.test(localeName)
    readonly property bool isRtl: isArabic || Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft
    LayoutMirroring.enabled: lock.isRtl
    LayoutMirroring.childrenInherit: true

    function t(source) {
        if (isKorean) {
            const ko = {
                "Do Not Disturb": "방해금지 모드",
                "Sleep": "수면",
                "Reduce Interruptions": "방해 줄이기",
                "Focus": "집중 모드",
                "Paused": "일시 정지됨",
                "Now Playing": "지금 재생 중",
            };
            return ko[source] ?? source;
        }
        if (isArabic) {
            const ar = {
                "Do Not Disturb": "عدم الإزعاج",
                "Sleep": "النوم",
                "Reduce Interruptions": "تقليل المقاطعات",
                "Focus": "التركيز",
                "Paused": "متوقف مؤقتاً",
                "Now Playing": "قيد التشغيل الآن",
            };
            return ar[source] ?? source;
        }
        return source;
    }

    // What the locker looks for on this item.
    property bool viewVisible: false
    property bool locked: false

    // PAM has asked for the password and waits for it.
    property bool asked: false
    // A password typed before PAM asked: given as soon as it does.
    property string pending: ""
    property bool held: false
    // Let in without a password being asked (an account with none): Return
    // or the arrow leaves.
    property bool open: false

    // User preferences from System Settings -> Lock Screen, Wallpaper & Accessibility (~/.config/ambrosia/settings.json).
    property bool prefShowUser: true
    property bool prefShowHints: false
    property string prefPasswordHint: ""
    property bool prefShowMessage: false
    property string prefLockMessage: ""
    property bool prefShowLiveActivities: true
    property bool prefShowPowerButtons: true
    property bool prefShowLargeClock: true
    property string prefClockWeight: "bold"
    property string prefClockFont: "default"
    property int prefClock24Mode: -1
    property bool prefReduceTransparency: false
    property bool prefIncreaseContrast: false
    property bool prefShowBorders: false
    property bool prefReduceMotion: false
    property string prefFocusLabel: ""
    property double prefDndUntil: 0

    Timer {
        interval: 5000
        repeat: true
        running: lock.prefFocusLabel !== "" && lock.prefDndUntil > 0
        onTriggered: {
            if (Date.now() >= lock.prefDndUntil) {
                lock.prefFocusLabel = "";
                lock.prefDndUntil = 0;
            }
        }
    }
    Component.onDestruction: {
        lock.pending = "";
        lock.held = false;
    }

    // Active Spotlight/MenuBar countdown timer synced via ~/.config/ambrosia/timer-state.json.
    property bool liveTimerActive: false
    property bool liveTimerPaused: false
    property double liveTimerEndsAt: 0
    property int liveTimerRemaining: 0
    property string liveTimerLabel: ""

    function formatTimer(secs) {
        const raw = Number(secs);
        const s = Number.isFinite(raw) ? Math.max(0, Math.floor(raw)) : 0;
        const h = Math.floor(s / 3600);
        const m = Math.floor((s % 3600) / 60);
        const r = s % 60;
        const pad = n => (n < 10 ? "0" : "") + n;
        return h > 0 ? (h + ":" + pad(m) + ":" + pad(r)) : (m + ":" + pad(r));
    }

    Timer {
        interval: 1000
        repeat: true
        running: lock.liveTimerActive && !lock.liveTimerPaused && lock.prefShowLiveActivities
        onTriggered: {
            const rem = Math.ceil((lock.liveTimerEndsAt - Date.now()) / 1000);
            if (rem <= 0) {
                lock.liveTimerActive = false;
                lock.liveTimerRemaining = 0;
            } else {
                lock.liveTimerRemaining = rem;
            }
        }
    }

    Component.onCompleted: {
        const cfgBase = StandardPaths.writableLocation(StandardPaths.GenericConfigLocation);
        if (cfgBase) {
            try {
                const url = cfgBase + "/ambrosia/settings.json";
                const xhr = new XMLHttpRequest();
                xhr.open("GET", url);
                xhr.onreadystatechange = function() {
                    if (xhr.readyState !== XMLHttpRequest.DONE) return;
                    if (!xhr.responseText || xhr.responseText.length > (8 << 20)) return;
                    try {
                        const data = JSON.parse(xhr.responseText);
                        if (!data || typeof data !== "object") return;
                        if (typeof data.lockShowUser === "boolean") lock.prefShowUser = data.lockShowUser;
                        if (typeof data.lockShowHints === "boolean") lock.prefShowHints = data.lockShowHints;
                        if (typeof data.lockPasswordHint === "string") lock.prefPasswordHint = data.lockPasswordHint;
                        if (typeof data.lockShowMessage === "boolean") lock.prefShowMessage = data.lockShowMessage;
                        if (typeof data.lockMessage === "string") lock.prefLockMessage = data.lockMessage;
                        if (typeof data.lockShowLiveActivities === "boolean") lock.prefShowLiveActivities = data.lockShowLiveActivities;
                        if (typeof data.lockShowPowerButtons === "boolean") lock.prefShowPowerButtons = data.lockShowPowerButtons;
                        if (typeof data.largeClock === "string") lock.prefShowLargeClock = data.largeClock !== "never";
                        if (typeof data.screenSaverClock === "boolean" && !data.screenSaverClock) lock.prefShowLargeClock = false;
                        if (typeof data.lockClockWeight === "string") lock.prefClockWeight = data.lockClockWeight;
                        if (typeof data.lockClockFont === "string") lock.prefClockFont = data.lockClockFont;
                        if (typeof data.clock24 === "boolean") lock.prefClock24Mode = data.clock24 ? 1 : 0;
                        if (typeof data.reduceTransparency === "boolean") lock.prefReduceTransparency = data.reduceTransparency;
                        if (typeof data.increaseContrast === "boolean") lock.prefIncreaseContrast = data.increaseContrast;
                        if (typeof data.showBorders === "boolean") lock.prefShowBorders = data.showBorders;
                        if (typeof data.reduceMotion === "boolean") lock.prefReduceMotion = data.reduceMotion;
                        const dndExpired = typeof data.dndUntil === "number" && data.dndUntil > 0 && Date.now() >= data.dndUntil;
                        lock.prefDndUntil = (typeof data.dndUntil === "number" && Number.isFinite(data.dndUntil) && data.dndUntil > 0) ? data.dndUntil : 0;
                        if (data.doNotDisturb === true && !dndExpired) {
                            const fm = String(data.focusMode || "dnd");
                            if (fm === "sleep") lock.prefFocusLabel = "Sleep";
                            else if (fm === "reduce") lock.prefFocusLabel = "Reduce Interruptions";
                            else if (fm.indexOf("custom:") === 0 && typeof data.focusCustomList === "string") {
                                const cid = fm.slice(7);
                                let name = "Focus";
                                try {
                                    const parsed = JSON.parse(data.focusCustomList);
                                    if (Array.isArray(parsed)) {
                                        for (let i = 0; i < parsed.length; i++)
                                            if (parsed[i] && parsed[i].id === cid && parsed[i].name) name = String(parsed[i].name);
                                    }
                                } catch (e) {}
                                lock.prefFocusLabel = name;
                            } else {
                                lock.prefFocusLabel = "Do Not Disturb";
                            }
                        } else {
                            lock.prefFocusLabel = "";
                        }
                    } catch (e) {}
                };
                xhr.send();
            } catch (e) {}
            try {
                const tUrl = cfgBase + "/ambrosia/timer-state.json";
                const txhr = new XMLHttpRequest();
                txhr.open("GET", tUrl);
                txhr.onreadystatechange = function() {
                    if (txhr.readyState !== XMLHttpRequest.DONE || !txhr.responseText || txhr.responseText.length > (1 << 20)) return;
                    try {
                        const td = JSON.parse(txhr.responseText);
                        if (td && td.active) {
                            const paused = Boolean(td.paused);
                            const endsAt = Number(td.endsAt || 0);
                            const rem = paused ? Number(td.remainingSeconds || 0) : Math.ceil((endsAt - Date.now()) / 1000);
                            if (Number.isFinite(rem) && rem > 0) {
                                lock.liveTimerPaused = paused;
                                lock.liveTimerEndsAt = endsAt;
                                lock.liveTimerRemaining = rem;
                                lock.liveTimerLabel = String(td.label || "");
                                lock.liveTimerActive = true;
                            }
                        }
                    } catch (e) {}
                };
                txhr.send();
            } catch (e) {}
        }
    }

    function answer(password) {
        if (open) {
            pending = "";
            held = false;
            Qt.quit();
        } else if (asked) {
            asked = false;
            authenticator.respond(password);
        } else {
            pending = password;
            held = true;
            authenticator.startAuthenticating();
        }
    }

    implicitWidth: 800
    implicitHeight: 600

    Connections {
        target: authenticator

        function onPromptForSecretChanged() {
            if (lock.held) {
                const password = lock.pending;
                lock.pending = "";
                lock.held = false;
                authenticator.respond(password);
            } else {
                lock.asked = true;
            }
        }
        // `kind` is 0 for the password, something else for a fingerprint
        // reader and the like, which fail on their own.
        function onFailed(kind) {
            if (kind != 0) return;
            lock.asked = false;
            lock.held = false;
            lock.pending = "";
            sddm.loginFailed();
            authenticator.startAuthenticating();
        }
        function onSucceeded() {
            lock.pending = "";
            lock.held = false;
            lock.asked = false;
            // Ends what is still asking, so nothing times out behind us.
            authenticator.stopAuthenticating();
            if (authenticator.hadPrompt) {
                sddm.loginSucceeded();
                Qt.quit();
            } else {
                lock.open = true;
            }
        }
    }

    // PAM is kept asking for as long as the screen is locked, so a
    // password typed at any time has someone to go to.
    Timer {
        interval: 1000
        running: !authenticator.unlocked
        repeat: true
        triggeredOnStart: true
        onTriggered: authenticator.startAuthenticating()
    }

    // The locker draws the picture kscreenlockerrc names under this item;
    // when it has none to draw, ours.
    // The locker's colors are the session's: dark when its window color is.
    SystemPalette { id: system }
    property bool night: system.window.hslLightness < 0.5
    Image {
        anchors.fill: parent
        visible: typeof wallpaper === "undefined" || !wallpaper
        source: visible ? "/usr/share/ambrosia/wallpapers/" + (lock.night ? "nectar-night.png" : "nectar-day.png") : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    SessionManagement {
        id: sessionManagement
    }

    // What SDDM hands its theme, as the locker has it.
    QtObject {
        id: sddm
        readonly property bool canSuspend: sessionManagement.canSuspend
        readonly property bool canSwitchUser: sessionManagement.canSwitchUser
        readonly property bool canReboot: false
        readonly property bool canPowerOff: false
        signal loginFailed()
        signal loginSucceeded()
        function login(user, password, session) {
            lock.answer(password);
        }
        function suspend() {
            if (sessionManagement.canSuspend)
                sessionManagement.suspend();
        }
        function switchUser() {
            if (sessionManagement.canSwitchUser)
                sessionManagement.switchUser();
        }
        function reboot() {}
        function powerOff() {}
    }
    ListModel {
        id: userModel
        readonly property int lastIndex: 0
        readonly property string lastUser: typeof kscreenlocker_userName === "string" ? kscreenlocker_userName : ""
        Component.onCompleted: {
            const uname = typeof kscreenlocker_userName === "string" ? kscreenlocker_userName : "";
            const img = typeof kscreenlocker_userImage === "string" ? kscreenlocker_userImage : "";
            append({
                name: uname,
                realName: uname,
                icon: img === "" ? ""
                    : img.startsWith("file://") ? img
                    : "file://" + img.split("/").map(encodeURIComponent).join("/"),
            });
        }
    }
    ListModel {
        id: sessionModel
        readonly property int lastIndex: 0
    }
    KeyboardIndicator.KeyState {
        id: capsLockState
        key: Qt.Key_CapsLock
    }
    QtObject {
        id: keyboard
        readonly property bool capsLock: capsLockState.locked
    }
    QtObject {
        id: config
        readonly property string appearance: lock.night ? "dark" : "light"
        readonly property string background: ""
    }

    Login {
        id: loginView
        anchors.fill: parent
        focus: true
        lockScreen: true
        showUser: lock.prefShowUser
        showHints: lock.prefShowHints
        passwordHint: lock.prefPasswordHint
        lockMessage: lock.prefShowMessage ? lock.prefLockMessage : ""
        showPowerButtons: lock.prefShowPowerButtons
        showLargeClock: lock.prefShowLargeClock
        clockWeight: lock.prefClockWeight
        clockFontStyle: lock.prefClockFont
        clock24Mode: lock.prefClock24Mode
        reduceTransparency: lock.prefReduceTransparency
        increaseContrast: lock.prefIncreaseContrast
        showBorders: lock.prefShowBorders
        reduceMotion: lock.prefReduceMotion
    }

    // macOS 27 Lock Screen active Focus status capsule (0 px when Focus is off).
    Rectangle {
        id: focusPill
        readonly property real u: Math.max(1, lock.height / 900)
        visible: lock.prefFocusLabel !== ""
        anchors.horizontalCenter: parent.horizontalCenter
        y: lock.height * (lock.prefShowLargeClock ? 0.30 : 0.18)
        width: focusRow.implicitWidth + 24 * u
        height: 28 * u
        radius: height / 2
        color: lock.prefReduceTransparency
            ? Qt.rgba(0.16, 0.16, 0.18, 0.90)
            : Qt.rgba(0.18, 0.17, 0.24, lock.night ? 0.52 : 0.44)
        border.width: (lock.prefIncreaseContrast || lock.prefShowBorders) ? 1.25 : 0.75
        border.color: Qt.rgba(1, 1, 1, lock.prefIncreaseContrast ? 0.85 : lock.prefShowBorders ? 0.68 : 0.36)
        z: 5

        Row {
            id: focusRow
            anchors.centerIn: parent
            spacing: 6 * focusPill.u

            Shape {
                id: moonShape
                anchors.verticalCenter: parent.verticalCenter
                width: 13 * focusPill.u
                height: 13 * focusPill.u
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: -1
                    fillColor: "#a284ff"
                    scale: Qt.size(moonShape.width / 24, moonShape.height / 24)
                    PathSvg { path: "M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" }
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                textFormat: Text.PlainText
                text: lock.t(lock.prefFocusLabel)
                color: Qt.rgba(1, 1, 1, 0.94)
                font.family: Theme.uiFont
                font.pixelSize: Math.max(1, Math.round(12 * focusPill.u))
                font.weight: Font.Medium
            }
        }
    }

    // macOS 27 Lock Screen Live Activity Countdown Timer capsule (0 px when idle or Live Activities off).
    Rectangle {
        id: timerPill
        readonly property real u: Math.max(1, lock.height / 900)
        visible: lock.prefShowLiveActivities && lock.liveTimerActive && lock.liveTimerRemaining > 0
        anchors.horizontalCenter: parent.horizontalCenter
        y: focusPill.visible ? (focusPill.y + focusPill.height + 10 * u) : (lock.height * (lock.prefShowLargeClock ? 0.30 : 0.18))
        width: timerRow.implicitWidth + 24 * u
        height: 28 * u
        radius: height / 2
        color: lock.prefReduceTransparency
            ? Qt.rgba(0.16, 0.16, 0.18, 0.90)
            : Qt.rgba(0.22, 0.18, 0.12, lock.night ? 0.56 : 0.46)
        border.width: (lock.prefIncreaseContrast || lock.prefShowBorders) ? 1.25 : 0.75
        border.color: Qt.rgba(1, 1, 1, lock.prefIncreaseContrast ? 0.85 : lock.prefShowBorders ? 0.68 : 0.36)
        z: 5

        Row {
            id: timerRow
            anchors.centerIn: parent
            spacing: 7 * timerPill.u

            Shape {
                id: clockShape
                anchors.verticalCenter: parent.verticalCenter
                width: 13 * timerPill.u
                height: 13 * timerPill.u
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: "#ff9f0a"
                    strokeWidth: 1.8
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    scale: Qt.size(clockShape.width / 18, clockShape.height / 18)
                    PathSvg { path: "M9 2.5 A6.5 6.5 0 1 1 9 15.5 A6.5 6.5 0 1 1 9 2.5 M9 5.5 V9.2 L11.8 10.8" }
                }
            }
            Text {
                visible: lock.liveTimerLabel !== ""
                anchors.verticalCenter: parent.verticalCenter
                textFormat: Text.PlainText
                text: lock.liveTimerLabel
                color: Qt.rgba(1, 1, 1, 0.84)
                font.family: Theme.uiFont
                font.pixelSize: Math.max(1, Math.round(12 * timerPill.u))
                font.weight: Font.Medium
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: lock.formatTimer(lock.liveTimerRemaining) + (lock.liveTimerPaused ? (" · " + lock.t("Paused")) : "")
                color: "#ffb340"
                font.family: Theme.uiFont
                font.pixelSize: Math.max(1, Math.round(12 * timerPill.u))
                font.weight: Font.DemiBold
                font.features: ({ "tnum": 1 })
            }
        }
    }

    // macOS 26/27 Lock Screen Liquid Glass Now Playing media capsule (MPRIS).
    Repeater {
        id: mediaPlayers
        model: Mpris.MultiplexerModel {}

        delegate: Rectangle {
            id: mediaCard
            readonly property real u: Math.max(1, lock.height / 900)
            readonly property bool activeMedia: model.playbackStatus > Mpris.PlaybackStatus.Stopped
            visible: lock.prefShowLiveActivities && index === 0 && activeMedia && model.canControl
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.max(
                lock.height * (lock.prefShowLargeClock ? 0.36 : 0.24),
                timerPill.visible ? (timerPill.y + timerPill.height + 12 * u)
                    : (focusPill.visible ? (focusPill.y + focusPill.height + 12 * u) : 0)
            )
            width: 320 * u
            height: 66 * u
            radius: 20 * u
            color: lock.prefReduceTransparency
                ? Qt.rgba(0.16, 0.16, 0.17, 0.92)
                : Qt.rgba(1, 1, 1, lock.night ? 0.20 : 0.26)
            border.width: (lock.prefIncreaseContrast || lock.prefShowBorders) ? 1.25 : 0.75
            border.color: lock.prefIncreaseContrast
                ? Qt.rgba(1, 1, 1, 0.86)
                : lock.prefShowBorders
                    ? Qt.rgba(1, 1, 1, 0.68)
                    : Qt.rgba(1, 1, 1, lock.night ? 0.42 : 0.58)
            z: 5

            Rectangle {
                visible: !lock.prefReduceTransparency
                anchors.fill: parent
                anchors.margins: 0.75
                radius: parent.radius - 0.75
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.24) }
                    GradientStop { position: 0.30; color: Qt.rgba(1, 1, 1, 0.0) }
                    GradientStop { position: 0.76; color: Qt.rgba(1, 1, 1, 0.0) }
                    GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.14) }
                }
            }
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: 0.24
                shadowBlur: 0.55
                shadowVerticalOffset: 3
                blurMax: 18
            }

            // Album artwork tile
            Rectangle {
                id: artBox
                anchors { left: parent.left; leftMargin: 11 * mediaCard.u; verticalCenter: parent.verticalCenter }
                width: 44 * mediaCard.u
                height: 44 * mediaCard.u
                radius: 10 * mediaCard.u
                color: Qt.rgba(1, 1, 1, 0.14)
                clip: true

                Image {
                    id: artImg
                    anchors.fill: parent
                    source: {
                        const u = String(model.artUrl || "");
                        return /^(?:https?|file):\/\//i.test(u) ? u : "";
                    }
                    sourceSize: Qt.size(Math.max(1, Math.round(88 * mediaCard.u)), Math.max(1, Math.round(88 * mediaCard.u)))
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: status === Image.Ready
                }
                Text {
                    anchors.centerIn: parent
                    visible: artImg.status !== Image.Ready
                    text: "♪"
                    color: Qt.rgba(1, 1, 1, 0.85)
                    font.pixelSize: Math.max(1, Math.round(20 * mediaCard.u))
                }
            }

            Column {
                anchors {
                    left: artBox.right
                    leftMargin: 10 * mediaCard.u
                    right: transportRow.left
                    rightMargin: 8 * mediaCard.u
                    verticalCenter: parent.verticalCenter
                }
                spacing: 2 * mediaCard.u

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    textFormat: Text.PlainText
                    text: (model.track && model.track.length > 0) ? model.track : (model.identity || lock.t("Now Playing"))
                    color: Qt.rgba(1, 1, 1, 0.96)
                    font.family: Theme.uiFont
                    font.pixelSize: Math.max(1, Math.round(13 * mediaCard.u))
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    textFormat: Text.PlainText
                    text: model.artist || model.identity || ""
                    visible: text.length > 0
                    color: Qt.rgba(1, 1, 1, 0.76)
                    font.family: Theme.uiFont
                    font.pixelSize: Math.max(1, Math.round(11 * mediaCard.u))
                    elide: Text.ElideRight
                }
            }

            // Transport controls: Previous / Play-Pause / Next
            Row {
                id: transportRow
                anchors.right: parent.right
                anchors.rightMargin: 10 * mediaCard.u
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4 * mediaCard.u

                Rectangle {
                    width: 28 * mediaCard.u; height: 28 * mediaCard.u; radius: width / 2
                    color: prevMa.pressed ? Qt.rgba(1, 1, 1, 0.28) : prevMa.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : "transparent"
                    opacity: model.canGoPrevious ? 1 : 0.35
                    Shape {
                        id: prevShape
                        anchors.centerIn: parent; width: 14 * mediaCard.u; height: 14 * mediaCard.u
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeWidth: -1; fillColor: Qt.rgba(1, 1, 1, 0.95)
                            scale: Qt.size(prevShape.width / 24, prevShape.height / 24)
                            PathSvg { path: "M6 5h2.2v14H6zM18 6v12l-9-6z" }
                        }
                    }
                    MouseArea {
                        id: prevMa; anchors.fill: parent; hoverEnabled: true; enabled: model.canGoPrevious
                        onClicked: { if (model.container) model.container.Previous(); loginView.focusPassword(); }
                    }
                }
                Rectangle {
                    width: 32 * mediaCard.u; height: 32 * mediaCard.u; radius: width / 2
                    color: ppMa.pressed ? Qt.rgba(1, 1, 1, 0.32) : ppMa.containsMouse ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(1, 1, 1, 0.12)
                    Shape {
                        id: ppShape
                        anchors.centerIn: parent; width: 16 * mediaCard.u; height: 16 * mediaCard.u
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeWidth: -1; fillColor: Qt.rgba(1, 1, 1, 0.98)
                            scale: Qt.size(ppShape.width / 24, ppShape.height / 24)
                            PathSvg { path: model.playbackStatus === Mpris.PlaybackStatus.Playing ? "M6.5 5h4v14h-4zM13.5 5h4v14h-4z" : "M8 5.2v13.6L19 12z" }
                        }
                    }
                    MouseArea {
                        id: ppMa; anchors.fill: parent; hoverEnabled: true
                        onClicked: { if (model.container) model.container.PlayPause(); loginView.focusPassword(); }
                    }
                }
                Rectangle {
                    width: 28 * mediaCard.u; height: 28 * mediaCard.u; radius: width / 2
                    color: nextMa.pressed ? Qt.rgba(1, 1, 1, 0.28) : nextMa.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : "transparent"
                    opacity: model.canGoNext ? 1 : 0.35
                    Shape {
                        id: nextShape
                        anchors.centerIn: parent; width: 14 * mediaCard.u; height: 14 * mediaCard.u
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeWidth: -1; fillColor: Qt.rgba(1, 1, 1, 0.95)
                            scale: Qt.size(nextShape.width / 24, nextShape.height / 24)
                            PathSvg { path: "M15.8 5H18v14h-2.2zM6 6v12l9-6z" }
                        }
                    }
                    MouseArea {
                        id: nextMa; anchors.fill: parent; hoverEnabled: true; enabled: model.canGoNext
                        onClicked: { if (model.container) model.container.Next(); loginView.focusPassword(); }
                    }
                }
            }
        }
    }
}
