import QtQuick
import QtQuick.Effects
import Ambrosia

// Apple Music / Store Sign-In sheet, pixel-matched to macOS 27.3 Music's
// StoreAuthDialog.nib (522×230 pt).
Item {
    id: sheet

    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string headingText: "Sign in to Apple Music"
    property string explanationText: "Enter your Apple Account and password to access your Apple Music library and store purchases."
    property string errorText: ""
    property string accountText: ""
    property string passwordText: ""
    property bool rememberPassword: true
    property string checkboxLabel: "Remember this password"
    property var onSignIn: null
    property var onCreateAccount: null

    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#3b3a3a" : "#efefef")
        : (Theme.dark ? "#2f2f2f" : "#f7f7f7")
    readonly property color ctrlPressed: Theme.dark ? "#4a4949" : "#dfdfdf"
    readonly property color accentBlue: "#017aff"
    readonly property color accentPressed: "#0066d6"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color chkFill: rememberPassword
        ? (activeControls ? (Theme.dark ? "#0d7eff" : "#0078fb") : (Theme.dark ? "#3e3e3e" : "#cbcbcb"))
        : (Theme.dark ? "#403f3f" : "#ebebeb")
    readonly property color chkMark: activeControls ? "#ffffff" : (Theme.dark ? "#e5e5e5" : "#303030")
    readonly property color headingInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color mutedInk: Theme.dark ? "#c8c8c8" : "#555555"
    readonly property color btnInk: Theme.dark ? "#e5e5e5" : "#303030"

    function open(cb) {
        accountText = "";
        passwordText = "";
        errorText = "";
        rememberPassword = true;
        onSignIn = cb || null;
        visible = true;
        acctInput.forceActiveFocus();
    }

    function dismiss() {
        visible = false;
        onSignIn = null;
    }

    function submit() {
        const cb = onSignIn;
        const a = accountText.trim();
        const p = passwordText;
        const rem = rememberPassword;
        dismiss();
        if (cb) cb(a, p, rem);
    }

    visible: false
    anchors.fill: parent
    z: 96

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 522
        height: 230
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 64×64 icon slot (20, 20)
        Canvas {
            x: 20; y: 20; width: 64; height: 64
            onPaint: {
                const c = getContext("2d");
                c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath(); c.roundedRect(3, 8, 22, 11, 3, 3); c.fill();
                c.beginPath(); c.roundedRect(3, 12, 58, 42, 4, 4); c.fill();
                const g = c.createLinearGradient(0, 17, 0, 56);
                g.addColorStop(0, "#6ed2fb"); g.addColorStop(1, "#3baee9");
                c.fillStyle = g;
                c.beginPath(); c.roundedRect(3, 17, 58, 39, 4, 4); c.fill();
            }
        }

        // Message heading (x=104, y=20, w=398, h=16)
        Text {
            x: 104; y: 20; width: 398; height: 16
            text: sheet.headingText
            color: sheet.matchNib ? sheet.mutedInk : sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Explanation (x=104, y=47, w=398, h=14)
        Text {
            x: 104; y: 47; width: 398; height: 14
            text: sheet.explanationText
            color: sheet.mutedInk
            font.family: Theme.uiFont; font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Error line (x=104, y=72, w=398, h=14)
        Text {
            x: 104; y: 72; width: 398; height: 14
            text: sheet.errorText
            color: sheet.matchNib ? sheet.mutedInk : "#ff453a"
            font.family: Theme.uiFont; font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Apple Account label (x=104, y=97) + outer-rim field (103, 114, 191, 26)
        Text {
            x: 104; y: 97; width: 189; height: 16
            text: "Apple Account"
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        Rectangle {
            x: 103; y: 114; width: 191; height: 26; radius: 7
            color: sheet.fieldFill; border.width: 1; border.color: sheet.fieldRim
            TextInput {
                id: acctInput
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                text: sheet.accountText; onTextChanged: sheet.accountText = text
                color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
                verticalAlignment: TextInput.AlignVCenter; clip: true
            }
        }

        // Password label (x=313, y=97) + outer-rim field (312, 114, 191, 26)
        Text {
            x: 313; y: 97; width: 189; height: 16
            text: "Password"
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        Rectangle {
            x: 312; y: 114; width: 191; height: 26; radius: 7
            color: sheet.fieldFill; border.width: 1; border.color: sheet.fieldRim
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                echoMode: TextInput.Password
                text: sheet.passwordText; onTextChanged: sheet.passwordText = text
                color: sheet.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
                verticalAlignment: TextInput.AlignVCenter; clip: true
                Keys.onReturnPressed: sheet.submit()
            }
        }

        // Checkbox (x=104, y=150, 16×16)
        Item {
            x: 104; y: 150; width: 398; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4.5; color: sheet.chkFill
                Canvas {
                    anchors.fill: parent; visible: sheet.rememberPassword
                    property color ink: sheet.chkMark
                    onInkChanged: requestPaint(); onVisibleChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d"); c.clearRect(0, 0, width, height);
                        c.strokeStyle = ink; c.lineWidth = 1.7; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.3); c.lineTo(6.8, 11.2); c.lineTo(12.0, 4.8); c.stroke();
                    }
                }
            }
            Text {
                visible: !sheet.matchNib
                x: 22; y: 0; height: 16; text: sheet.checkboxLabel
                color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.rememberPassword = !sheet.rememberPassword }
        }

        // Help (?) button (20, 186, 24×24)
        Rectangle {
            x: 20; y: 186; width: 24; height: 24; radius: 12
            color: helpA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; text: "?"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 14 }
            MouseArea { id: helpA; anchors.fill: parent; onClicked: {} }
        }

        // Other button (104, 186, 58.5×24)
        Rectangle {
            x: 104; y: 186; width: 58.5; height: 24; radius: 6
            color: otherA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; text: "Other"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea { id: otherA; anchors.fill: parent; onClicked: {} }
        }

        // Create Apple Account button (162.5, 186, 156.5×24)
        Rectangle {
            x: 162.5; y: 186; width: 156.5; height: 24; radius: 6
            color: createA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; text: "Create Apple Account"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea { id: createA; anchors.fill: parent; onClicked: { if (sheet.onCreateAccount) sheet.onCreateAccount(); } }
        }

        // Cancel button (350, 186, 70×24)
        Rectangle {
            x: 350; y: 186; width: 70; height: 24; radius: 6
            color: cancelA.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text { anchors.centerIn: parent; text: "Cancel"; color: sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea { id: cancelA; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (432, 186, 70×24)
        Rectangle {
            x: 432; y: 186; width: 70; height: 24; radius: 6
            color: okA.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)
            Text { anchors.centerIn: parent; text: "OK"; color: sheet.activeControls ? "#ffffff" : sheet.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea { id: okA; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    Keys.onEscapePressed: dismiss()
}
