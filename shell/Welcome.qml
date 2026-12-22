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
    // 0 the welcome, 1 the look.
    property int page: 0
    readonly property var greetings: [
        "hello", "bonjour", "hola", "ciao", "こんにちは", "안녕하세요", "你好", "hallo", "olá", "salut"
    ]
    property int greetingIndex: 0
    readonly property var looks: [
        { key: "light", name: "Light" },
        { key: "dark", name: "Dark" },
        { key: "auto", name: "Auto" },
    ]
    readonly property QtObject size: Theme.size.welcome
    // Installed beside the shell; AMBROSIA_WALLPAPERS points a dev checkout elsewhere.
    readonly property string pictures: "file://" + (Quickshell.env("AMBROSIA_WALLPAPERS") || Quickshell.shellDir + "/../wallpapers")

    function choose(look) {
        if (look === "auto")
            Settings.appearance = "auto";
        else
            Appearance.setDark(look === "dark");
    }
    function step(by) {
        const at = looks.findIndex(look => look.key === Settings.appearance);
        choose(looks[Math.max(0, Math.min(looks.length - 1, at + by))].key);
    }
    function next() {
        if (page === 0) {
            page = 1;
            return;
        }
        Settings.welcome = false;
        Popups.welcomeOpen = false;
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
        if (!open) return;
        page = 0;
        greetingIndex = 0;
        Session.sound("service-login");
        keys.forceActiveFocus();
    }
    Timer {
        running: welcome.open && welcome.page === 0
        interval: 2200
        repeat: true
        onTriggered: welcome.greetingIndex = (welcome.greetingIndex + 1) % welcome.greetings.length
    }

    screen: home
    visible: (open || veil.opacity > 0) && shown
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambrosia-welcome"
    WlrLayershell.keyboardFocus: open && asking ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    BackgroundEffect.blurRegion: Region { item: veil }

    // KWin hands a layer surface the keyboard when it starts to ask for it,
    // not for as long as it asks: a window that opens while this is up
    // takes the keyboard away. So when it goes, this stops asking for a
    // moment and asks again. Quickshell sends what a window asks for with
    // the window's next frame, so each change has to draw one (`redrawn`).
    // Should that not bring it back (no frame went out: seen with the
    // screen dimmed), the window is put up afresh, which always does.
    property bool asking: true
    property bool shown: true
    readonly property bool hasKeyboard: veil.Window.active
    onHasKeyboardChanged: {
        if (open && asking && shown && !hasKeyboard) {
            asking = false;
            askAgain.start();
        }
    }
    Timer {
        id: askAgain
        interval: 80
        onTriggered: {
            welcome.asking = true;
            afresh.start();
        }
    }
    Timer {
        id: afresh
        interval: 300
        onTriggered: {
            if (!welcome.open || welcome.hasKeyboard) return;
            welcome.shown = false;
            Qt.callLater(() => welcome.shown = true);
        }
    }

    // The desktop behind, blurred by the compositor and quietened.
    Rectangle {
        id: veil
        anchors.fill: parent
        color: Theme.color.material.thin.tint
        opacity: welcome.open ? 1 : 0

        GlassPane { anchors.fill: parent; material: "thin" }
        Behavior on opacity { NumberAnimation { duration: Theme.fade.base } }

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
                    break;
                case Qt.Key_Left:
                case Qt.Key_Backtab:
                    if (welcome.page === 1) welcome.step(-1);
                    break;
                case Qt.Key_Right:
                case Qt.Key_Tab:
                    if (welcome.page === 1) welcome.step(1);
                    break;
                case Qt.Key_Home:
                case Qt.Key_1:
                    if (welcome.page === 1) welcome.choose("light");
                    break;
                case Qt.Key_2:
                    if (welcome.page === 1) welcome.choose("dark");
                    break;
                case Qt.Key_End:
                case Qt.Key_3:
                    if (welcome.page === 1) welcome.choose("auto");
                    break;
                case Qt.Key_Escape:
                    if (welcome.page === 1) welcome.page = 0;
                    break;
                case Qt.Key_Period:
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && welcome.page === 1)
                        welcome.page = 0;
                    break;
                }
                event.accepted = true;
            }
        }

        Item {
            id: panel
            anchors.centerIn: parent
            width: welcome.size.width
            height: welcome.size.height
            scale: welcome.open ? 1 : 0.96
            Behavior on scale { NumberAnimation { duration: Theme.fade.base; easing.type: Easing.OutCubic } }

            Glass {
                anchors.fill: parent
                material: "clear"
                radius: 26
                tint: Theme.dark ? Qt.rgba(0.11, 0.11, 0.12, 0.72) : Qt.rgba(1, 1, 1, 0.80)
                rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.42) : Qt.rgba(1, 1, 1, 0.88)
                edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0, 0, 0, 0.14)
                shadow: Theme.color.shadow.window
                ring: true
            }

            // The welcome.
            Column {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -Theme.space.s6
                width: parent.width - 2 * welcome.size.padding
                spacing: Theme.space.s4
                opacity: welcome.page === 0 ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: Theme.fade.base } }

                Icon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    name: "bowl"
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
                    text: "Welcome to Ambrosia"
                    style: Theme.text.largeTitle
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: "One choice to make, and it’s yours. Anything here can be changed later in System Settings."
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
                Behavior on opacity { NumberAnimation { duration: Theme.fade.base } }

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Choose Your Look"
                    style: Theme.text.largeTitle
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: "Select an appearance and see how the Dock, menus, buttons and windows adjust."
                    color: Theme.color.label.secondary
                }
                Item { width: 1; height: Theme.space.s10 }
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

                            // The ring round the chosen one.
                            Rectangle {
                                width: parent.width
                                height: picture.height + 2 * look.room
                                radius: Theme.radius.card + look.room
                                color: "transparent"
                                border.width: welcome.size.ring
                                border.color: Theme.accent.bg
                                visible: look.chosen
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
            }

            PushButton {
                anchors { left: parent.left; bottom: parent.bottom; margins: Theme.space.s6 }
                text: "Back"
                visible: welcome.page === 1
                onClicked: welcome.page = 0
            }
            PushButton {
                anchors { right: parent.right; bottom: parent.bottom; margins: Theme.space.s6 }
                text: "Continue"
                primary: true
                onClicked: welcome.next()
            }
        }
    }

    // A small picture of the desktop in one look: its wallpaper, the menu
    // bar, a window with a sidebar, the Dock. `width` may be a part of it
    // (Auto shows half of each); `full` is the whole picture's width.
    component Mini: Item {
        id: mini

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
                    color: mini.look.accents[Settings.accent].bg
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
