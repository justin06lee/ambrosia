import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Ambrosia

// Ambrosia's login screen, in the manner of a Mac's: the desktop picture,
// the date and time at the top, and near the bottom the account's picture,
// its name and a password field; Sleep, Restart and Shut Down under them.
// Every size and color is a design token (the Ambrosia Theme module); SDDM
// loads this once per screen and hands it `sddm`, `userModel`,
// `sessionModel`, `keyboard` and `config` (theme.conf).
//
// The lock screen is this same file (session/plasma-shell: LockScreen.qml
// stands in for what SDDM hands over, and sets `lockScreen`): the one
// account, no buttons under it, and the desktop picture left to the locker,
// which draws the user's own behind this.
Item {
    id: root
    property string localeOverride: ""
    readonly property var uiLocale: localeOverride !== "" ? Qt.locale(localeOverride) : Qt.locale()
    readonly property string localeName: String(uiLocale.name || "en_US")
    readonly property bool isKorean: /^ko(?:$|[_-])/i.test(localeName)
    readonly property bool isArabic: /^ar(?:$|[_-])/i.test(localeName)
    readonly property bool isRtl: isArabic || Qt.application.layoutDirection === Qt.RightToLeft || uiLocale.textDirection === Qt.RightToLeft
    LayoutMirroring.enabled: root.isRtl
    LayoutMirroring.childrenInherit: true

    function t(source) {
        if (isKorean) {
            const ko = {
                "Enter Password": "암호 입력",
                "Your password is required to unlock": "잠금을 해제하려면 암호가 필요합니다",
                "Hint: %1": "힌트: %1",
                "Sleep": "잠자기",
                "Restart": "재시동",
                "Shut Down": "시스템 종료",
                "Switch User": "사용자 전환",
                "Password": "암호",
                "Show Password Hint": "암호 힌트 보기",
                "Submit Password": "암호 제출",
                "Enter password": "암호 입력",
                "Keyboard Layout: %1": "키보드 레이아웃: %1",
                "Session: %1": "세션: %1",
            };
            return ko[source] ?? source;
        }
        if (isArabic) {
            const ar = {
                "Enter Password": "أدخل كلمة السر",
                "Your password is required to unlock": "يلزم إدخال كلمة السر لفتح القفل",
                "Hint: %1": "تلميح: %1",
                "Sleep": "إسبات",
                "Restart": "إعادة التشغيل",
                "Shut Down": "إيقاف التشغيل",
                "Switch User": "تبديل المستخدم",
                "Password": "كلمة السر",
                "Show Password Hint": "إظهار تلميح كلمة السر",
                "Submit Password": "إرسال كلمة السر",
                "Enter password": "أدخل كلمة السر",
                "Keyboard Layout: %1": "تخطيط لوحة المفاتيح: %1",
                "Session: %1": "الجلسة: %1",
            };
            return ar[source] ?? source;
        }
        return source;
    }

    width: 1920
    height: 1200

    property bool lockScreen: false
    property bool showUser: true
    property bool showHints: false
    property string passwordHint: ""
    property string lockMessage: ""
    property bool showPowerButtons: true
    property bool showLargeClock: true
    property string clockWeight: "bold"
    property string clockFontStyle: "default"
    property int clock24Mode: -1
    property bool reduceTransparency: false
    property bool increaseContrast: false
    property bool showBorders: false
    property bool reduceMotion: false
    property int failedAttempts: 0
    property bool hintRevealed: false

    // Night from six to six, unless theme.conf says which.
    property date now: new Date()
    readonly property string appearance: (typeof config !== "undefined" && config && config.appearance) ? config.appearance : "auto"
    readonly property bool night: appearance === "dark"
        || (appearance !== "light" && (now.getHours() < 6 || now.getHours() >= 18))
    Binding { target: Theme; property: "dark"; value: root.night }
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    // The tokens are a Mac's points; a login screen is seen whole, so they
    // grow with the screen. macOS's lock and login screens always draw luminous
    // white Liquid Glass ink and frosted glass pills over a subtle wallpaper
    // scrim so they stay legible on any photo in Light or Dark mode.
    readonly property real u: Math.max(1, height / 900)
    readonly property color ink: Qt.rgba(1, 1, 1, 0.96)
    readonly property color faint: Qt.rgba(1, 1, 1, 0.80)
    readonly property color glass: root.reduceTransparency
        ? Qt.rgba(0.16, 0.16, 0.17, 0.92)
        : Qt.rgba(1, 1, 1, root.night ? 0.22 : 0.28)
    readonly property color rim: root.increaseContrast
        ? Qt.rgba(1, 1, 1, 0.86)
        : root.showBorders
            ? Qt.rgba(1, 1, 1, 0.68)
            : Qt.rgba(1, 1, 1, root.night ? 0.44 : 0.62)
    readonly property real rimWidth: (root.increaseContrast || root.showBorders) ? 1.25 : 0.75

    // Who is logging in, and into what: the last of each to start with.
    property int userIndex: Math.max(0, userModel.lastIndex)
    property string userName: userModel.lastUser
    property int sessionIndex: Math.max(0, sessionModel.lastIndex)
    property string sessionName: ""
    property bool busy: false

    function login() {
        if (busy || !userName) return;
        busy = true;
        sddm.login(userName, password.text, sessionIndex);
    }
    function choose(index) {
        if (busy || index < 0 || index >= users.count) return;
        userIndex = index;
        failedAttempts = 0;
        hintRevealed = false;
        password.text = "";
        password.forceActiveFocus();
    }
    function focusPassword() {
        password.forceActiveFocus();
    }
    Component.onDestruction: {
        password.text = "";
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false;
            root.failedAttempts += 1;
            password.text = "";
            if (!root.reduceMotion)
                shake.restart();
            password.forceActiveFocus();
        }
        function onLoginSucceeded() {
            root.failedAttempts = 0;
            root.hintRevealed = false;
            password.text = "";
            leave.start();
        }
    }

    component Glyph: Shape {
        id: glyph
        property string path
        property color color: root.ink
        property real size: 24 * root.u
        width: size
        height: size
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: glyph.color
            strokeWidth: 1.6
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            scale: Qt.size(glyph.size / 24, glyph.size / 24)
            PathSvg { path: glyph.path }
        }
    }

    // A round glass button with its name under it.
    component PowerButton: Item {
        id: button
        property string name
        property string path
        signal pressed()
        width: 64 * root.u
        height: disc.height + 6 * root.u + caption.height
        opacity: enabled ? 1 : 0.4
        activeFocusOnTab: enabled
        Accessible.role: Accessible.Button
        Accessible.name: name
        Keys.onSpacePressed: (event) => { if (button.enabled) { button.pressed(); event.accepted = true; } }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (button.enabled) { button.pressed(); event.accepted = true; } }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (button.enabled) { button.pressed(); event.accepted = true; } }

        Rectangle {
            id: disc
            anchors.horizontalCenter: parent.horizontalCenter
            width: Theme.size.control.large * root.u
            height: width
            radius: width / 2
            color: root.glass
            border.width: button.activeFocus ? 2 : root.rimWidth
            border.color: button.activeFocus ? Theme.accent.bg : root.rim
            // Liquid Glass top/bottom specular meniscus sheen.
            Rectangle {
                visible: !root.reduceTransparency
                anchors.fill: parent
                anchors.margins: 0.75
                radius: width / 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.26) }
                    GradientStop { position: 0.30; color: Qt.rgba(1, 1, 1, 0.0) }
                    GradientStop { position: 0.75; color: Qt.rgba(1, 1, 1, 0.0) }
                    GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.16) }
                }
            }
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: root.ink
                opacity: area.pressed ? 0.22 : area.containsMouse ? 0.10 : 0
            }
            Glyph {
                anchors.centerIn: parent
                size: 20 * root.u
                path: button.path
            }
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: 0.24
                shadowBlur: 0.5
                shadowVerticalOffset: 2
                blurMax: 16
            }
        }
        Text {
            id: caption
            anchors.top: disc.bottom
            anchors.topMargin: 6 * root.u
            anchors.horizontalCenter: parent.horizontalCenter
            text: button.name
            color: Qt.rgba(1, 1, 1, 0.88)
            font.family: Theme.uiFont
            font.pixelSize: Math.max(1, Math.round(Theme.text.caption.size * root.u))
            font.weight: Font.Medium
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: 0.40
                shadowBlur: 0.45
                shadowVerticalOffset: 1
                blurMax: 10
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            onClicked: button.pressed()
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: !root.lockScreen
        color: root.night ? "#1a1430" : "#f7e9d2"
    }
    Image {
        id: picture
        anchors.fill: parent
        visible: !root.lockScreen
        source: root.lockScreen ? "" : ((typeof config !== "undefined" && config && config.background) ? config.background : "")
            || "/usr/share/ambrosia/wallpapers/" + (root.night ? "nectar-night.png" : "nectar-day.png")
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: Qt.size(Math.max(1, Math.round(root.width)), Math.max(1, Math.round(root.height)))
        opacity: status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: root.reduceMotion ? 0 : Theme.fade.slow } }
    }

    // Subtle macOS-style top and bottom luminance scrim so the luminous white
    // Liquid Glass clock and password pill stay legible on bright wallpapers.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.24) }
            GradientStop { position: 0.32; color: Qt.rgba(0, 0, 0, 0.04) }
            GradientStop { position: 0.68; color: Qt.rgba(0, 0, 0, 0.04) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.30) }
        }
    }

    Item {
        id: content
        anchors.fill: parent

        // Clicking anywhere outside buttons keeps focus in the password pill.
        MouseArea {
            anchors.fill: parent
            z: -1
            onClicked: password.forceActiveFocus()
        }

        // The date over the luminous frosted glass time.
        Column {
            visible: root.showLargeClock
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.height * 0.082
            spacing: -2 * root.u
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: root.night ? 0.24 : 0.14
                shadowBlur: 0.7
                shadowVerticalOffset: 2
                blurMax: 24
            }

            Text {
                objectName: "lockDateLabel"
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.uiLocale.toString(root.now, root.isKorean ? "MMMM d일 dddd" : (root.isArabic ? "dddd، d MMMM" : "dddd, MMMM d"))
                color: Qt.rgba(1, 1, 1, 0.94)
                font.family: Theme.uiFont
                font.pixelSize: Math.max(1, Math.round(21 * root.u))
                font.weight: Font.DemiBold
                font.letterSpacing: root.isArabic ? 0 : (-0.2 * root.u)
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                // macOS 26/27 Lock Screen time: respects clock24 preference when set, else locale 12h/24h without AM/PM.
                text: {
                    if (root.clock24Mode === 1)
                        return Qt.formatTime(root.now, "HH:mm");
                    if (root.clock24Mode === 0)
                        return Qt.formatTime(root.now, "h:mm");
                    const locale = Qt.locale();
                    let s = root.now.toLocaleTimeString(locale, Locale.ShortFormat)
                        .replace(locale.amText, "").replace(locale.pmText, "").trim();
                    if (s.startsWith("0") && s.length >= 4 && s.charAt(1) !== ":" && s.charAt(1) !== "0") {
                        s = s.slice(1);
                    }
                    return s;
                }
                color: Qt.rgba(1, 1, 1, 0.90)
                font.family: root.clockFontStyle === "mono" ? Theme.monoFont
                    : root.clockFontStyle === "serif" ? "Noto Serif"
                    : Theme.uiFont
                font.pixelSize: Math.max(1, Math.round(112 * root.u))
                font.weight: root.clockWeight === "light" ? Font.Light
                    : root.clockWeight === "regular" ? Font.Normal
                    : root.clockWeight === "semibold" ? Font.DemiBold
                    : Font.Bold
                font.letterSpacing: -3.2 * root.u
                font.features: { "tnum": 1 }
            }
        }

        // The accounts, the chosen one larger; its password field under them.
        Column {
            id: account
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: power.top
            anchors.bottomMargin: root.height * 0.07
            spacing: Theme.space.s3 * root.u

            Row {
                visible: root.showUser
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Theme.space.s8 * root.u

                Repeater {
                    id: users
                    model: userModel

                    Item {
                        id: person
                        required property int index
                        required property string name
                        required property string realName
                        required property string icon
                        readonly property bool chosen: index === root.userIndex
                        readonly property string shown: realName || name
                        // SDDM's stand-in for an account without a picture.
                        readonly property bool faceless: icon === "" || icon.endsWith("/faces/.face.icon")
                        readonly property real side: (chosen ? 52 : 38) * root.u
                        onChosenChanged: if (chosen) root.userName = name
                        Component.onCompleted: if (chosen) root.userName = name

                        width: Math.max(side, label.implicitWidth)
                        height: 52 * root.u + Theme.space.s2 * root.u + label.height
                        opacity: chosen ? 1 : 0.7
                        activeFocusOnTab: users.count > 1
                        Accessible.role: Accessible.Button
                        Accessible.name: person.shown
                        Keys.onSpacePressed: (event) => { root.choose(person.index); event.accepted = true; }
                        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.choose(person.index); event.accepted = true; }
                        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.choose(person.index); event.accepted = true; }

                        Rectangle {
                            id: face
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: label.top
                            anchors.bottomMargin: Theme.space.s2 * root.u
                            width: person.side
                            height: person.side
                            radius: width / 2
                            color: root.glass
                            border.width: person.activeFocus ? 2.5 : root.rimWidth
                            border.color: person.activeFocus ? Theme.accent.bg : root.rim
                            Behavior on width { NumberAnimation { duration: root.reduceMotion ? 0 : Theme.fade.base; easing.type: Easing.OutCubic } }

                            // Liquid Glass top/bottom specular meniscus sheen.
                            Rectangle {
                                visible: !root.reduceTransparency
                                anchors.fill: parent
                                anchors.margins: 0.75
                                radius: width / 2
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.28) }
                                    GradientStop { position: 0.30; color: Qt.rgba(1, 1, 1, 0.0) }
                                    GradientStop { position: 0.76; color: Qt.rgba(1, 1, 1, 0.0) }
                                    GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.16) }
                                }
                            }
                            layer.enabled: true
                            layer.effect: MultiEffect {
                                shadowEnabled: true
                                shadowColor: "black"
                                shadowOpacity: 0.24
                                shadowBlur: 0.55
                                shadowVerticalOffset: 2
                                blurMax: 16
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: person.faceless || photo.status !== Image.Ready
                                textFormat: Text.PlainText
                                text: person.shown.trim().split(/\s+/).filter(Boolean).slice(0, 2).map(word => word.charAt(0).toUpperCase()).join("")
                                color: root.ink
                                font.family: Theme.uiFont
                                font.pixelSize: Math.max(1, Math.round(parent.width * 0.38))
                                font.weight: Font.DemiBold
                            }
                            Image {
                                id: photo
                                anchors.fill: parent
                                anchors.margins: 1
                                source: person.faceless ? ""
                                    : person.icon.startsWith("/") ? ("file://" + person.icon.split("/").map(encodeURIComponent).join("/"))
                                    : person.icon
                                sourceSize: Qt.size(128 * root.u, 128 * root.u)
                                fillMode: Image.PreserveAspectCrop
                                visible: false
                            }
                            Rectangle {
                                id: round
                                anchors.fill: photo
                                radius: width / 2
                                visible: false
                                layer.enabled: true
                            }
                            MultiEffect {
                                anchors.fill: photo
                                visible: !person.faceless && photo.status === Image.Ready
                                source: photo
                                maskEnabled: true
                                maskSource: round
                            }
                        }
                        Text {
                            id: label
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            textFormat: Text.PlainText
                            text: person.shown
                            color: root.ink
                            font.family: Theme.uiFont
                            font.pixelSize: Math.max(1, Math.round(15 * root.u))
                            font.weight: person.chosen ? Font.DemiBold : Font.Normal
                            layer.enabled: true
                            layer.effect: MultiEffect {
                                shadowEnabled: true
                                shadowColor: "black"
                                shadowOpacity: 0.38
                                shadowBlur: 0.45
                                shadowVerticalOffset: 1
                                blurMax: 10
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.choose(person.index)
                        }
                    }
                }
            }

            Rectangle {
                id: field
                anchors.horizontalCenter: parent.horizontalCenter
                width: 172 * root.u
                height: 28 * root.u
                radius: height / 2
                color: root.glass
                border.width: password.activeFocus ? 2 : root.rimWidth
                border.color: password.activeFocus ? Theme.accent.bg : root.rim
                opacity: root.busy ? 0.6 : 1

                // Liquid Glass pill specular meniscus sheen.
                Rectangle {
                    visible: !root.reduceTransparency
                    anchors.fill: parent
                    anchors.margins: 0.75
                    radius: height / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.24) }
                        GradientStop { position: 0.28; color: Qt.rgba(1, 1, 1, 0.0) }
                        GradientStop { position: 0.76; color: Qt.rgba(1, 1, 1, 0.0) }
                        GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.14) }
                    }
                }
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: "black"
                    shadowOpacity: 0.22
                    shadowBlur: 0.5
                    shadowVerticalOffset: 2
                    blurMax: 16
                }

                SequentialAnimation {
                    id: shake
                    NumberAnimation { target: nudge; property: "x"; to: -10 * root.u; duration: 50 }
                    NumberAnimation { target: nudge; property: "x"; to: 9 * root.u; duration: 70 }
                    NumberAnimation { target: nudge; property: "x"; to: -6 * root.u; duration: 70 }
                    NumberAnimation { target: nudge; property: "x"; to: 4 * root.u; duration: 70 }
                    NumberAnimation { target: nudge; property: "x"; to: 0; duration: 60 }
                }
                transform: Translate { id: nudge }

                TextInput {
                    id: password
                    anchors.fill: parent
                    anchors.leftMargin: 14 * root.u
                    anchors.rightMargin: ((go.visible || hintBtn.visible ? 28 : 14) + (caps.visible ? 22 : 0)) * root.u
                    horizontalAlignment: TextInput.AlignLeft
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    focus: true
                    enabled: !root.busy
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    color: root.ink
                    selectionColor: Theme.textHighlight
                    selectedTextColor: root.ink
                    selectByMouse: true
                    Accessible.role: Accessible.EditableText
                    Accessible.name: root.t("Password")
                    Accessible.description: root.t("Enter password")
                    Accessible.passwordEdit: true
                    font.family: Theme.uiFont
                    font.pixelSize: Math.max(1, Math.round(Theme.text.body.size * root.u))
                    onAccepted: root.login()
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                        if (text !== "") text = "";
                        else if (!root.busy && sddm.canSuspend) sddm.suspend();
                        event.accepted = true;
                    }
                    Keys.onPressed: event => {
                        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                            text = "";
                            event.accepted = true;
                        }
                    }
                    Keys.onLeftPressed: event => {
                        if (text === "" && users.count > 1) root.choose(root.userIndex - 1);
                        else event.accepted = false;
                    }
                    Keys.onRightPressed: event => {
                        if (text === "" && users.count > 1) root.choose(root.userIndex + 1);
                        else event.accepted = false;
                    }

                    Text {
                        anchors.fill: parent
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        visible: password.text === ""
                        text: root.t("Enter Password")
                        color: root.faint
                        font: password.font
                    }
                }
                // Caps Lock stays visible beside the submit or hint button while typing.
                Glyph {
                    id: caps
                    anchors.right: go.visible ? go.left : (hintBtn.visible ? hintBtn.left : parent.right)
                    anchors.rightMargin: (go.visible || hintBtn.visible ? 6 : 10) * root.u
                    anchors.verticalCenter: parent.verticalCenter
                    visible: typeof keyboard !== "undefined" && keyboard && Boolean(keyboard.capsLock)
                    size: 16 * root.u
                    color: root.faint
                    path: "M12 4.5 5 12h4v3.5h6V12h4zM9 18.5h6"
                }
                // macOS '?' password hint button inside the password pill after a failed attempt.
                Rectangle {
                    id: hintBtn
                    anchors.right: parent.right
                    anchors.rightMargin: 4 * root.u
                    anchors.verticalCenter: parent.verticalCenter
                    visible: password.text === "" && root.showHints && root.passwordHint.trim() !== "" && root.failedAttempts >= 1
                    width: parent.height - 8 * root.u
                    height: width
                    radius: width / 2
                    color: Qt.alpha(root.ink, hintArea.pressed ? 0.30 : (root.hintRevealed ? 0.24 : 0.16))
                    border.width: activeFocus ? 2 : 0
                    border.color: Theme.accent.bg
                    activeFocusOnTab: visible
                    Accessible.role: Accessible.Button
                    Accessible.name: root.t("Show Password Hint")
                    Keys.onSpacePressed: (event) => { root.hintRevealed = !root.hintRevealed; event.accepted = true; }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.hintRevealed = !root.hintRevealed; event.accepted = true; }
                    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.hintRevealed = !root.hintRevealed; event.accepted = true; }
                    Text {
                        anchors.centerIn: parent
                        text: "?"
                        color: root.ink
                        font.family: Theme.uiFont
                        font.pixelSize: Math.max(1, Math.round(12 * root.u))
                        font.weight: Font.Bold
                    }
                    MouseArea {
                        id: hintArea
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.hintRevealed = !root.hintRevealed
                    }
                }
                Rectangle {
                    id: go
                    anchors.right: parent.right
                    anchors.rightMargin: 4 * root.u
                    anchors.verticalCenter: parent.verticalCenter
                    visible: password.text !== ""
                    width: parent.height - 8 * root.u
                    height: width
                    radius: width / 2
                    color: Qt.alpha(root.ink, goArea.pressed ? 0.3 : 0.16)
                    border.width: activeFocus ? 2 : 0
                    border.color: Theme.accent.bg
                    activeFocusOnTab: visible
                    Accessible.role: Accessible.Button
                    Accessible.name: root.t("Submit Password")
                    Keys.onSpacePressed: (event) => { root.login(); event.accepted = true; }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.login(); event.accepted = true; }
                    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.login(); event.accepted = true; }
                    Glyph {
                        objectName: "submitArrowGlyph"
                        anchors.centerIn: parent
                        size: 14 * root.u
                        path: "M5 12h13.5M13 6.5l5.5 5.5-5.5 5.5"
                        transform: Scale { origin.x: width / 2; xScale: root.isRtl ? -1 : 1 }
                    }
                    MouseArea {
                        id: goArea
                        anchors.fill: parent
                        onClicked: root.login()
                    }
                }
            }

            // Quiet macOS 26 Lock Screen hint under the password pill (or password hint after 3 failed attempts or clicking '?').
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                readonly property bool revealHint: root.showHints && root.passwordHint.trim() !== "" && (root.hintRevealed || root.failedAttempts >= 3)
                visible: (root.lockScreen && !root.busy) || revealHint
                textFormat: Text.PlainText
                text: revealHint ? root.t("Hint: %1").replace("%1", root.passwordHint.trim()) : root.t("Your password is required to unlock")
                color: revealHint ? Qt.rgba(1, 1, 1, 0.90) : Qt.rgba(1, 1, 1, 0.72)
                font.family: Theme.uiFont
                font.pixelSize: Math.max(1, Math.round(11 * root.u))
                font.weight: Font.Medium
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: "black"
                    shadowOpacity: 0.34
                    shadowBlur: 0.45
                    shadowVerticalOffset: 1
                    blurMax: 10
                }
            }

            // Optional custom macOS Lock Screen message (System Settings -> Lock Screen -> Show message when locked).
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.lockMessage.trim() !== ""
                width: Math.min(implicitWidth, root.width * 0.56)
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                maximumLineCount: 3
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: root.lockMessage.trim()
                color: Qt.rgba(1, 1, 1, 0.88)
                font.family: Theme.uiFont
                font.pixelSize: Math.max(1, Math.round(12 * root.u))
                font.weight: Font.Medium
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: "black"
                    shadowOpacity: 0.40
                    shadowBlur: 0.45
                    shadowVerticalOffset: 1
                    blurMax: 10
                }
            }
        }

        Row {
            id: power
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.height * 0.05
            spacing: 28 * root.u
            // Kept for its room when locked, so the account stays where it
            // is at login.
            visible: !root.lockScreen && root.showPowerButtons

            PowerButton {
                name: root.t("Sleep")
                path: "M19.5 14.5A8 8 0 0 1 9.5 4.5a8 8 0 1 0 10 10z"
                enabled: sddm.canSuspend
                onPressed: sddm.suspend()
            }
            PowerButton {
                name: root.t("Restart")
                path: "M17.8 12.2A5.8 5.8 0 1 1 16.1 8.1M16.6 4.6v3.8h-3.8"
                enabled: sddm.canReboot
                onPressed: sddm.reboot()
            }
            PowerButton {
                name: root.t("Shut Down")
                path: "M12 3.5v8M7.2 6.3a7.5 7.5 0 1 0 9.6 0"
                enabled: sddm.canPowerOff
                onPressed: sddm.powerOff()
            }
        }

        // Lock screen Switch User button (only when the locker reports switching is available).
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.height * 0.05
            spacing: 28 * root.u
            visible: root.lockScreen && root.showPowerButtons && (Boolean(sddm.canSwitchUser) || sddm.canSuspend)

            PowerButton {
                visible: sddm.canSuspend
                name: root.t("Sleep")
                path: "M19.5 14.5A8 8 0 0 1 9.5 4.5a8 8 0 1 0 10 10z"
                enabled: sddm.canSuspend
                onPressed: sddm.suspend()
            }
            PowerButton {
                visible: Boolean(sddm.canSwitchUser)
                name: root.t("Switch User")
                path: "M12 12a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7zM6 19.5a6 6 0 0 1 12 0"
                enabled: Boolean(sddm.canSwitchUser)
                onPressed: if (typeof sddm.switchUser === "function") sddm.switchUser()
            }
        }

        // Top-right status row: keyboard input source switcher (when 2+ layouts) and session switcher.
        Row {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Theme.space.s4 * root.u
            spacing: 10 * root.u

            readonly property var layouts: (typeof keyboard !== "undefined" && keyboard && keyboard.layouts) ? keyboard.layouts : []
            readonly property int layoutCount: layouts ? layouts.length : 0
            readonly property string layoutShort: {
                if (layoutCount <= 1 || keyboard.currentLayout < 0 || keyboard.currentLayout >= layoutCount) return "";
                const cur = layouts[keyboard.currentLayout];
                const raw = cur ? String(cur.shortName || cur.longName || "") : "";
                return raw.slice(0, 3).toUpperCase();
            }

            Rectangle {
                id: layoutSwitchBtn
                visible: parent.layoutCount > 1 && parent.layoutShort !== ""
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(26 * root.u, layoutText.implicitWidth + 12 * root.u)
                height: 20 * root.u
                radius: 5 * root.u
                color: layoutArea.pressed ? Qt.rgba(1, 1, 1, 0.28) : (layoutArea.containsMouse ? Qt.rgba(1, 1, 1, 0.20) : Qt.rgba(1, 1, 1, 0.12))
                border.width: activeFocus ? 2 : root.rimWidth
                border.color: activeFocus ? Theme.accent.bg : ((root.increaseContrast || root.showBorders) ? root.rim : Qt.rgba(1, 1, 1, 0.36))
                activeFocusOnTab: visible
                Accessible.role: Accessible.Button
                Accessible.name: root.t("Keyboard Layout: %1").replace("%1", parent.layoutShort)
                function cycleLayout() {
                    if (parent.layoutCount > 1)
                        keyboard.currentLayout = (keyboard.currentLayout + 1) % parent.layoutCount;
                }
                Keys.onSpacePressed: (event) => { cycleLayout(); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } cycleLayout(); event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } cycleLayout(); event.accepted = true; }
                Text {
                    id: layoutText
                    anchors.centerIn: parent
                    textFormat: Text.PlainText
                    text: parent.parent.layoutShort
                    color: root.ink
                    font.family: Theme.uiFont
                    font.pixelSize: Math.max(1, Math.round(11 * root.u))
                    font.weight: Font.DemiBold
                }
                MouseArea {
                    id: layoutArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: layoutSwitchBtn.cycleLayout()
                }
            }

            // What to log into, when there is more than Ambrosia: click or press Space/Return for the next.
            Rectangle {
                id: sessionSwitchBtn
                anchors.verticalCenter: parent.verticalCenter
                visible: sessions.count > 1
                width: sessionLabel.implicitWidth + 12 * root.u
                height: 22 * root.u
                radius: 5 * root.u
                color: sessionArea.pressed ? Qt.rgba(1, 1, 1, 0.22) : (sessionArea.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent")
                border.width: activeFocus ? 2 : 0
                border.color: Theme.accent.bg
                activeFocusOnTab: visible
                Accessible.role: Accessible.Button
                Accessible.name: root.t("Session: %1").replace("%1", root.sessionName)
                function cycleSession() {
                    if (sessions.count > 0) root.sessionIndex = (root.sessionIndex + 1) % sessions.count;
                }
                Keys.onSpacePressed: (event) => { cycleSession(); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } cycleSession(); event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } cycleSession(); event.accepted = true; }
                Text {
                    id: sessionLabel
                    anchors.centerIn: parent
                    textFormat: Text.PlainText
                    text: root.sessionName
                    color: root.faint
                    font.family: Theme.uiFont
                    font.pixelSize: Math.max(1, Math.round(Theme.text.body.size * root.u))
                }
                MouseArea {
                    id: sessionArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sessionSwitchBtn.cycleSession()
                }
            }
        }
        Repeater {
            id: sessions
            model: sessionModel
            Item {
                required property int index
                required property string name
                readonly property bool chosen: index === root.sessionIndex
                onChosenChanged: if (chosen) root.sessionName = name
                Component.onCompleted: if (chosen) root.sessionName = name
            }
        }
    }

    // Logged in: the screen clears for the desktop.
    NumberAnimation {
        id: leave
        target: content
        property: "opacity"
        to: 0
        duration: root.reduceMotion ? 0 : Theme.fade.base
    }

    Component.onCompleted: password.forceActiveFocus()
}
