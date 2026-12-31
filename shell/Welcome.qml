import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import Ambrosia
import org.ambrosia.glass

// A new account's first minutes, as a Mac's setup ends: a welcome, then
// Choose Your Look (light, dark or auto, each as a small picture of the
// desktop; the choice takes at once, behind the panel too). It covers the
// first screen, the desktop blurred behind it, until it is done; an account
// sees it once (Settings.welcome, set when the shell finds no settings at
// all), and `ambrosia welcome` shows it again. Return continues, the arrows
// choose a look, Escape goes back a page.
PanelWindow {
    id: welcome

    // The screen this window was made for.
    required property ShellScreen home
    readonly property bool open: Popups.welcomeOpen
    // 0 the welcome, 1 appearance & accent, 2 Liquid Glass & Dock.
    property int page: 0
    readonly property var accents: [
        { key: "blue", name: Tr.t("Blue") },
        { key: "purple", name: Tr.t("Purple") },
        { key: "pink", name: Tr.t("Pink") },
        { key: "red", name: Tr.t("Red") },
        { key: "orange", name: Tr.t("Orange") },
        { key: "honey", name: Tr.t("Yellow") },
        { key: "green", name: Tr.t("Green") },
        { key: "graphite", name: Tr.t("Graphite") },
    ]
    readonly property var dockPositions: [
        { key: "left", name: Tr.t("Left") },
        { key: "bottom", name: Tr.t("Bottom") },
        { key: "right", name: Tr.t("Right") },
    ]
    readonly property var greetings: [
        "hello", "bonjour", "hola", "ciao", "こんにちは", "안녕하세요", "你好", "hallo", "olá", "salut"
    ]
    property int greetingIndex: 0
    readonly property var looks: [
        { key: "light", name: Tr.t("Light") },
        { key: "dark", name: Tr.t("Dark") },
        { key: "auto", name: Tr.t("Auto") },
    ]
    readonly property QtObject size: Theme.size.welcome
    // Installed beside the shell; AMBROSIA_WALLPAPERS points a dev checkout elsewhere.
    readonly property string pictures: FileKinds.url(Quickshell.env("AMBROSIA_WALLPAPERS") || (Quickshell.shellDir + "/../wallpapers"))

    function choose(look) {
        if (look === "auto")
            Settings.appearance = "auto";
        else
            Appearance.setDark(look === "dark");
    }
    function step(by) {
        const at = looks.findIndex(look => look.key === Settings.appearance);
        const idx = at < 0 ? 0 : at;
        choose(looks[Math.max(0, Math.min(looks.length - 1, idx + by))].key);
    }
    function next() {
        if (page < 2) {
            page += 1;
            return;
        }
        Settings.welcome = false;
        Popups.welcomeOpen = false;
    }
    function back() {
        if (page > 0) page -= 1;
    }

    // The settings are read a moment after the shell starts.
    function greet() {
        if (Settings.loaded && Settings.welcome)
            Popups.welcomeOpen = true;
    }
    Component.onCompleted: greet()
    Connections {
        target: Settings
        function onLoadedChanged() { welcome.greet(); }
    }
    onOpenChanged: {
        if (!open) {
            ensureFocus.stop();
            askAgain.stop();
            asking = true;
            return;
        }
        asking = true;
        page = 0;
        greetingIndex = 0;
        Session.sound("service-login");
        ensureFocus.restart();
        Qt.callLater(() => { if (welcome.open) keys.forceActiveFocus(); });
    }
    onVisibleChanged: {
        if (visible && open) {
            ensureFocus.restart();
            Qt.callLater(() => { if (welcome.open) keys.forceActiveFocus(); });
        }
    }
    onPageChanged: {
        if (open)
            Qt.callLater(() => { if (welcome.open) keys.forceActiveFocus(); });
    }
    Timer {
        running: welcome.open && welcome.page === 0
        interval: 2200
        repeat: true
        onTriggered: welcome.greetingIndex = (welcome.greetingIndex + 1) % welcome.greetings.length
    }

    screen: home
    visible: open || veil.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambrosia-welcome"
    WlrLayershell.keyboardFocus: asking ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    BackgroundEffect.blurRegion: Region { item: veil }

    // Reclaim Exclusive keyboard focus if a background/restored window steals
    // it while Welcome is up, without ever unmapping the PanelWindow (matching
    // Search.qml and Force Quit). Start with `asking: true` so the very first
    // Wayland map commit already requests WlrKeyboardFocus.Exclusive.
    property bool asking: true
    readonly property bool hasKeyboard: veil.Window.active
    onHasKeyboardChanged: {
        if (open && hasKeyboard) {
            ensureFocus.stop();
            if (!keys.activeFocus)
                keys.forceActiveFocus();
        } else if (open && asking && !hasKeyboard) {
            ensureFocus.restart();
        }
    }
    Timer {
        id: ensureFocus
        interval: 120
        onTriggered: {
            if (welcome.open && welcome.asking && !welcome.hasKeyboard) {
                welcome.asking = false;
                askAgain.restart();
            }
        }
    }
    Timer {
        id: askAgain
        interval: 45
        onTriggered: {
            if (!welcome.open) return;
            welcome.asking = true;
            keys.forceActiveFocus();
        }
    }

    // The desktop behind, blurred by the compositor and quietened.
    Rectangle {
        id: veil
        anchors.fill: parent
        color: Theme.reduceTransparency
            ? (Theme.dark ? "#1c1b1a" : "#e6e6e8")
            : Theme.color.material.thin.tint
        opacity: welcome.open ? 1 : 0

        GlassPane { anchors.fill: parent; visible: !Theme.reduceTransparency; material: "thin" }
        Behavior on opacity { NumberAnimation { duration: Settings.reduceMotion ? 0 : Theme.fade.base } }

        // Something that changes with `asking`, so that a frame is drawn.
        Rectangle {
            id: redrawn
            width: 1
            height: 1
            color: welcome.asking ? "#01000000" : "#02000000"
        }

        // Nothing under it takes a click while it is up.
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            hoverEnabled: true
            onWheel: wheel => wheel.accepted = true
        }

        Item {
            id: keys
            anchors.fill: parent
            focus: welcome.open
            Keys.onPressed: event => {
                switch (event.key) {
                case Qt.Key_Return:
                case Qt.Key_Enter:
                case Qt.Key_Space:
                    welcome.next();
                    event.accepted = true;
                    break;
                case Qt.Key_Left:
                    if (welcome.page === 1) welcome.step(-1);
                    else if (welcome.page === 2) {
                        const i = welcome.dockPositions.findIndex(p => p.key === Settings.dockPosition);
                        Settings.dockPosition = welcome.dockPositions[Math.max(0, (i < 0 ? 1 : i) - 1)].key;
                    }
                    event.accepted = true;
                    break;
                case Qt.Key_Right:
                    if (welcome.page === 1) welcome.step(1);
                    else if (welcome.page === 2) {
                        const i = welcome.dockPositions.findIndex(p => p.key === Settings.dockPosition);
                        Settings.dockPosition = welcome.dockPositions[Math.min(welcome.dockPositions.length - 1, (i < 0 ? 1 : i) + 1)].key;
                    }
                    event.accepted = true;
                    break;
                case Qt.Key_Home:
                case Qt.Key_1:
                    if (welcome.page === 1) welcome.choose("light");
                    else if (welcome.page === 2) Settings.glassTint = 0.0;
                    event.accepted = true;
                    break;
                case Qt.Key_2:
                    if (welcome.page === 1) welcome.choose("dark");
                    else if (welcome.page === 2) Settings.glassTint = 1.0;
                    event.accepted = true;
                    break;
                case Qt.Key_End:
                case Qt.Key_3:
                    if (welcome.page === 1) welcome.choose("auto");
                    event.accepted = true;
                    break;
                case Qt.Key_Escape:
                    welcome.back();
                    event.accepted = true;
                    break;
                case Qt.Key_Period:
                    if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) {
                        welcome.back();
                        event.accepted = true;
                    }
                    break;
                default:
                    // Leave Tab / Backtab unhandled so Qt walks activeFocusOnTab controls.
                    break;
                }
            }

            Item {
                id: panel
                LayoutMirroring.enabled: Tr.isRtl
                LayoutMirroring.childrenInherit: true
                anchors.centerIn: parent
                width: welcome.size.width
                height: welcome.size.height
                scale: (welcome.open || Settings.reduceMotion) ? 1 : 0.96
                Behavior on scale { NumberAnimation { duration: Settings.reduceMotion ? 0 : Theme.fade.base; easing.type: Easing.OutCubic } }

                Glass {
                    anchors.fill: parent
                    material: "regular"
                    radius: 26
                    tint: Theme.dark ? Qt.rgba(0.14, 0.14, 0.15, 0.88) : Qt.rgba(0.96, 0.96, 0.97, 0.94)
                    rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.42) : Qt.rgba(1, 1, 1, 0.88)
                    edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0, 0, 0, 0.14)
                    shadow: Theme.color.shadow.window
                    ring: true
                }
                Rectangle {
                    anchors.fill: parent
                    radius: 26
                    visible: !Theme.reduceTransparency
                    color: Theme.dark ? Qt.rgba(0.14, 0.14, 0.15, 0.48) : Qt.rgba(0.96, 0.96, 0.97, 0.68)
                }

            // The welcome.
            Column {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -Theme.space.s6
                width: parent.width - 2 * welcome.size.padding
                spacing: Theme.space.s4
                opacity: welcome.page === 0 ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: Settings.reduceMotion ? 0 : Theme.fade.base } }

                Icon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    name: "scoop"
                    size: welcome.size.mark
                    color: Theme.color.label.primary
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: welcome.greetings[welcome.greetingIndex]
                    font.pixelSize: 34
                    font.weight: Font.Light
                    color: Theme.accent.bg
                    opacity: 0.92
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Tr.t("Welcome to Ambrosia")
                    style: Theme.text.largeTitle
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: Tr.t("Make Ambrosia feel like yours. Anything here can be changed later in System Settings.")
                    color: Theme.color.label.secondary
                }
            }

            // Choose Your Look.
            Column {
                anchors { top: parent.top; topMargin: welcome.size.padding + Theme.space.s4; horizontalCenter: parent.horizontalCenter }
                width: parent.width - 2 * welcome.size.padding
                spacing: Theme.space.s2
                opacity: welcome.page === 1 ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: Settings.reduceMotion ? 0 : Theme.fade.base } }

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Tr.t("Choose Your Look")
                    style: Theme.text.largeTitle
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: Tr.t("Select an appearance and see how the Dock, menus, buttons and windows adjust.")
                    color: Theme.color.label.secondary
                }
                Item { width: 1; height: Theme.space.s6 }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: welcome.size.lookGap

                    Repeater {
                        model: welcome.looks

                        Item {
                            id: look
                            required property var modelData
                            readonly property bool chosen: Settings.appearance === modelData.key
                            readonly property int room: welcome.size.ring + welcome.size.ringGap

                            width: welcome.size.lookWidth + 2 * room
                            height: picture.height + 2 * room + Theme.space.s2 + name.height
                            activeFocusOnTab: welcome.page === 1
                            Accessible.role: Accessible.RadioButton
                            Accessible.name: look.modelData.name
                            Accessible.checked: look.chosen
                            Keys.onSpacePressed: event => { welcome.choose(look.modelData.key); event.accepted = true; }
                            Keys.onReturnPressed: event => { welcome.choose(look.modelData.key); welcome.next(); event.accepted = true; }
                            Keys.onEnterPressed: event => { welcome.choose(look.modelData.key); welcome.next(); event.accepted = true; }

                            // The ring round the chosen or focused one.
                            Rectangle {
                                width: parent.width
                                height: picture.height + 2 * look.room
                                radius: Theme.radius.card + look.room
                                color: "transparent"
                                border.width: welcome.size.ring
                                border.color: Theme.accent.bg
                                visible: look.chosen || look.activeFocus
                            }
                            Rectangle {
                                visible: look.activeFocus
                                x: -3; y: -3
                                width: parent.width + 6
                                height: picture.height + 2 * look.room + 6
                                radius: Theme.radius.card + look.room + 3
                                color: "transparent"
                                border.width: 2
                                border.color: Qt.alpha(Theme.accent.bg, 0.85)
                            }
                            ClippingRectangle {
                                id: picture
                                x: look.room
                                y: look.room
                                width: welcome.size.lookWidth
                                height: welcome.size.lookHeight
                                radius: Theme.radius.card
                                color: "transparent"
                                border.width: 1
                                border.color: Theme.dark ? "#28ffffff" : "#18000000"

                                // Auto is both: light on the left, dark on the right.
                                Mini {
                                    width: look.modelData.key === "auto" ? parent.width / 2 : parent.width
                                    full: parent.width
                                    night: look.modelData.key === "dark"
                                }
                                Mini {
                                    visible: look.modelData.key === "auto"
                                    x: parent.width / 2
                                    width: parent.width / 2
                                    full: parent.width
                                    night: true
                                }
                            }
                            Label {
                                id: name
                                anchors { top: picture.bottom; topMargin: look.room + Theme.space.s2; horizontalCenter: parent.horizontalCenter }
                                text: look.modelData.name
                                font.weight: look.chosen ? Font.DemiBold : Theme.text.body.weight
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: welcome.choose(look.modelData.key)
                            }
                        }
                    }
                }
                Item { width: 1; height: Theme.space.s5 }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Tr.t("Accent Color")
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 10
                    Repeater {
                        model: welcome.accents
                        Item {
                            id: sw
                            required property var modelData
                            readonly property bool chosen: Settings.accent === modelData.key
                            readonly property color swatchColor: (Theme.dark ? Theme.darkColors : Theme.lightColors).accents[modelData.key]?.bg ?? Theme.accent.bg
                            width: 26; height: 26
                            activeFocusOnTab: welcome.page === 1
                            Accessible.role: Accessible.RadioButton
                            Accessible.name: modelData.name
                            Accessible.checked: chosen
                            Keys.onSpacePressed: event => { Settings.accent = sw.modelData.key; event.accepted = true; }
                            Keys.onReturnPressed: event => { Settings.accent = sw.modelData.key; welcome.next(); event.accepted = true; }
                            Keys.onEnterPressed: event => { Settings.accent = sw.modelData.key; welcome.next(); event.accepted = true; }
                            Rectangle {
                                visible: sw.activeFocus
                                anchors.centerIn: parent
                                width: 30; height: 30; radius: 15
                                color: "transparent"
                                border.width: 2
                                border.color: Theme.accent.bg
                            }
                            Rectangle {
                                visible: sw.chosen
                                anchors.centerIn: parent
                                width: 26; height: 26; radius: 13
                                color: "transparent"
                                border.width: 2
                                border.color: Qt.alpha(sw.swatchColor, Theme.dark ? 0.65 : 0.55)
                            }
                            Rectangle {
                                anchors.centerIn: parent
                                width: 20; height: 20; radius: 10
                                color: sw.swatchColor
                                border.width: 0.5
                                border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.16)
                                Rectangle {
                                    visible: sw.chosen
                                    anchors.centerIn: parent
                                    width: 7; height: 7; radius: 3.5
                                    color: "#ffffff"
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Settings.accent = sw.modelData.key
                            }
                        }
                    }
                }
            }

            // Personalize Your Desktop: Liquid Glass & Dock Position.
            Column {
                anchors { top: parent.top; topMargin: welcome.size.padding + Theme.space.s4; horizontalCenter: parent.horizontalCenter }
                width: parent.width - 2 * welcome.size.padding
                spacing: Theme.space.s2
                opacity: welcome.page === 2 ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: Settings.reduceMotion ? 0 : Theme.fade.base } }

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Tr.t("Liquid Glass & Dock")
                    style: Theme.text.largeTitle
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: Tr.t("Choose your glass translucency and where the Dock sits on your screen.")
                    color: Theme.color.label.secondary
                }
                Item { width: 1; height: Theme.space.s6 }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Tr.t("Liquid Glass")
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 14
                    Repeater {
                        model: [
                            { label: Tr.t("Clear"), detail: Tr.t("Luminous & translucent"), value: 0.0 },
                            { label: Tr.t("Tinted"), detail: Tr.t("Increased contrast"), value: 1.0 },
                        ]
                        Rectangle {
                            id: glassCard
                            required property var modelData
                            readonly property bool chosen: (modelData.value < 0.5) ? (Settings.glassTint < 0.5) : (Settings.glassTint >= 0.5)
                            width: 170; height: 64; radius: 14
                            activeFocusOnTab: welcome.page === 2
                            Accessible.role: Accessible.RadioButton
                            Accessible.name: glassCard.modelData.label + ", " + glassCard.modelData.detail
                            Accessible.checked: glassCard.chosen
                            Keys.onSpacePressed: event => { Settings.glassTint = glassCard.modelData.value; event.accepted = true; }
                            Keys.onReturnPressed: event => { Settings.glassTint = glassCard.modelData.value; welcome.next(); event.accepted = true; }
                            Keys.onEnterPressed: event => { Settings.glassTint = glassCard.modelData.value; welcome.next(); event.accepted = true; }
                            color: Theme.dark
                                ? Qt.rgba(1, 1, 1, modelData.value < 0.5 ? 0.08 : 0.18)
                                : Qt.rgba(1, 1, 1, modelData.value < 0.5 ? 0.42 : 0.84)
                            border.width: (chosen || activeFocus) ? 2.5 : 1
                            border.color: (chosen || activeFocus) ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0, 0, 0, 0.12))
                            Rectangle {
                                visible: glassCard.activeFocus
                                anchors.fill: parent
                                anchors.margins: -3
                                radius: 17
                                color: "transparent"
                                border.width: 2
                                border.color: Qt.alpha(Theme.accent.bg, 0.85)
                            }
                            Column {
                                anchors.centerIn: parent
                                spacing: 2
                                Label {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: glassCard.modelData.label
                                    font.weight: glassCard.chosen ? Font.DemiBold : Font.Medium
                                }
                                Label {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: glassCard.modelData.detail
                                    style: Theme.text.caption
                                    color: Theme.color.label.secondary
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Settings.glassTint = glassCard.modelData.value
                            }
                        }
                    }
                }
                Item { width: 1; height: Theme.space.s6 }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Tr.t("Dock Position")
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 12
                    Repeater {
                        model: welcome.dockPositions
                        Rectangle {
                            id: dockPill
                            required property var modelData
                            readonly property bool chosen: Settings.dockPosition === modelData.key
                            width: 108; height: 36; radius: 18
                            activeFocusOnTab: welcome.page === 2
                            Accessible.role: Accessible.RadioButton
                            Accessible.name: Tr.t("Dock Position") + ": " + dockPill.modelData.name
                            Accessible.checked: dockPill.chosen
                            Keys.onSpacePressed: event => { Settings.dockPosition = dockPill.modelData.key; event.accepted = true; }
                            Keys.onReturnPressed: event => { Settings.dockPosition = dockPill.modelData.key; welcome.next(); event.accepted = true; }
                            Keys.onEnterPressed: event => { Settings.dockPosition = dockPill.modelData.key; welcome.next(); event.accepted = true; }
                            color: chosen ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.06))
                            Rectangle {
                                visible: dockPill.activeFocus
                                anchors.fill: parent
                                anchors.margins: -3
                                radius: 21
                                color: "transparent"
                                border.width: 2
                                border.color: Theme.accent.bg
                            }
                            Label {
                                anchors.centerIn: parent
                                text: dockPill.modelData.name
                                color: dockPill.chosen ? Theme.accent.fg : Theme.color.label.primary
                                font.weight: dockPill.chosen ? Font.DemiBold : Font.Normal
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Settings.dockPosition = dockPill.modelData.key
                            }
                        }
                    }
                }
            }

            PushButton {
                id: backBtn
                anchors { left: parent.left; bottom: parent.bottom; margins: Theme.space.s6 }
                text: Tr.t("Back")
                visible: welcome.page > 0
                onClicked: welcome.back()
            }
            Row {
                anchors { horizontalCenter: parent.horizontalCenter; verticalCenter: nextBtn.verticalCenter }
                spacing: 8
                Repeater {
                    model: 3
                    Rectangle {
                        required property int index
                        readonly property bool current: welcome.page === index
                        width: 7; height: 7; radius: 3.5
                        color: current ? Theme.accent.bg : (Theme.dark ? Qt.rgba(1, 1, 1, 0.26) : Qt.rgba(0, 0, 0, 0.18))
                    }
                }
            }
            PushButton {
                id: nextBtn
                anchors { right: parent.right; bottom: parent.bottom; margins: Theme.space.s6 }
                text: welcome.page === 2 ? Tr.t("Get Started") : Tr.t("Continue")
                primary: true
                onClicked: welcome.next()
            }
            }
        }
    }

    // A small picture of the desktop in one look: its wallpaper, the menu
    // bar, a window with a sidebar, the Dock. `width` may be a part of it
    // (Auto shows half of each); `full` is the whole picture's width.
    component Mini: Item {
        id: mini
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true

        property bool night
        property real full: width
        readonly property QtObject look: night ? Theme.darkColors : Theme.lightColors

        height: parent.height
        clip: true

        ClippingRectangle {
            // The whole picture, of which this may show the left or the right part.
            x: -mini.x
            width: mini.full
            height: mini.height
            radius: Theme.radius.card
            color: mini.look.bg.window

            Image {
                anchors.fill: parent
                source: welcome.pictures + (mini.night ? "/nectar-night.png" : "/nectar-day.png")
                sourceSize.width: 2 * mini.full
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            // The menu bar.
            Rectangle {
                width: parent.width
                height: Math.round(parent.height * 0.07)
                color: Qt.alpha(mini.look.bg.window, 0.6)
            }
            // A window: a floating sidebar, its lights, a default button.
            Rectangle {
                x: Math.round(parent.width * 0.2)
                y: Math.round(parent.height * 0.2)
                width: Math.round(parent.width * 0.6)
                height: Math.round(parent.height * 0.5)
                radius: 6
                color: mini.look.bg.window
                border.width: 1
                border.color: mini.look.separator
                clip: true

                Rectangle {
                    x: 3
                    y: 3
                    width: Math.round(parent.width * 0.28)
                    height: parent.height - 6
                    radius: 4
                    color: mini.look.bg.sidebar
                }
                Row {
                    x: 6
                    y: 6
                    spacing: 3
                    Repeater {
                        model: [Theme.windowControls.close, Theme.windowControls.minimize, Theme.windowControls.zoom]
                        Rectangle {
                            required property color modelData
                            width: 4.5
                            height: 4.5
                            radius: 2.25
                            color: modelData
                        }
                    }
                }
                Rectangle {
                    anchors { right: parent.right; bottom: parent.bottom; margins: 6 }
                    width: 22
                    height: 8
                    radius: 4
                    color: mini.look.accents[Settings.accent]?.bg ?? mini.look.accents.blue.bg
                }
            }
            // The Dock (full-capsule Liquid Glass pill).
            Rectangle {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 4 }
                width: Math.round(parent.width * 0.44)
                height: Math.round(parent.height * 0.11)
                radius: height / 2
                color: Qt.alpha(mini.look.bg.window, 0.72)
                border.width: 0.5
                border.color: mini.night ? "#38ffffff" : "#30ffffff"
            }
        }
    }
}
