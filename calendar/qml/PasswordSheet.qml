import QtQuick
import QtQuick.Effects
import Ambrosia

// Calendar password / keychain prompt sheet, pixel-matched to macOS 27.3
// Calendar's PasswordPanel.nib (431×247 pt modal sheet).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string descriptionText: "Enter the password for your calendar account."
    property string reasonText: "Calendar needs your password to keep events synchronized."
    property bool rememberKeychain: false
    property var onDone: null

    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#3b3a3a" : "#efefef")
        : (Theme.dark ? "#2f2f2f" : "#f7f7f7")
    readonly property color ctrlPressed: Theme.dark ? "#4a4949" : "#dfdfdf"
    readonly property color checkUnchecked: Theme.dark ? "#403f3f" : "#ebebeb"
    readonly property color checkChecked: activeControls
        ? (Theme.dark ? "#0d7eff" : "#0078fb")
        : (Theme.dark ? "#3e3e3e" : "#dbdbdb")
    readonly property color checkTick: activeControls
        ? "#ffffff"
        : (Theme.dark ? "#e5e5e5" : "#303030")
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color reasonInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: Theme.dark ? "#e5e5e5" : "#303030"

    function ask(desc, reason, cb) {
        descriptionText = desc || "Enter the password for your calendar account.";
        reasonText = reason || "Calendar needs your password to keep events synchronized.";
        rememberKeychain = false;
        pwInput.text = "";
        onDone = cb || null;
        visible = true;
        Qt.callLater(() => pwInput.forceActiveFocus());
    }

    function dismiss() {
        visible = false;
        onDone = null;
    }

    function submit() {
        const cb = onDone;
        const pw = pwInput.text;
        const save = rememberKeychain;
        dismiss();
        if (cb) cb(pw, save);
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 431
        height: 247
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // Description heading (x=20, y=20)
        Text {
            x: 20; y: 20; width: 391
            wrapMode: Text.WordWrap
            text: sheet.descriptionText
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700
            lineHeight: 1.08
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Reason body (x=20, y=77)
        Text {
            x: 20; y: 77; width: 391
            wrapMode: Text.WordWrap
            text: sheet.reasonText
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            lineHeight: 1.15
            color: sheet.reasonInk
            renderType: Text.NativeRendering
        }

        // Secure password field (x=19, y=139, w=393, h=26, r=7.5)
        Rectangle {
            x: 19; y: 139; width: 393; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: pwInput.activeFocus ? "#017aff" : sheet.fieldRim
            TextInput {
                id: pwInput
                anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                verticalAlignment: Text.AlignVCenter
                echoMode: TextInput.Password
                font.family: Theme.uiFont; font.pixelSize: 13
                color: sheet.headingInk
                selectionColor: "#017aff"; selectedTextColor: "#ffffff"
                clip: true
                Keys.onEscapePressed: sheet.dismiss()
                Keys.onReturnPressed: sheet.submit()
                Keys.onEnterPressed: sheet.submit()
            }
        }

        // Remember this password in my keychain (x=20, y=172)
        Item {
            x: 20; y: 172; width: 316; height: 16
            Rectangle {
                x: 0; y: 0; width: 16; height: 16; radius: 4.5
                color: sheet.rememberKeychain ? sheet.checkChecked : sheet.checkUnchecked
                Canvas {
                    visible: sheet.rememberKeychain
                    anchors.fill: parent
                    property color tickColor: sheet.checkTick
                    onTickColorChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = tickColor;
                        ctx.lineWidth = 1.8;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.2, 8.2);
                        ctx.lineTo(6.9, 11.0);
                        ctx.lineTo(11.9, 5.2);
                        ctx.stroke();
                    }
                }
            }
            Text {
                x: 22; y: 0; height: 16
                verticalAlignment: Text.AlignVCenter
                text: "Remember this password in my keychain"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                color: sheet.labelInk
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: sheet.rememberKeychain = !sheet.rememberKeychain }
        }

        // Bottom buttons: Cancel & OK
        Rectangle {
            x: 255; y: 203; width: 72; height: 24; radius: 6.5
            color: cancelMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        Rectangle {
            x: 339; y: 203; width: 72; height: 24; radius: 6.5
            color: okMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                text: "OK"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }
}
