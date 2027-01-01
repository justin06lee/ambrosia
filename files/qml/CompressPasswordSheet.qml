import QtQuick
import QtQuick.Effects
import Ambrosia

// Compress with Password modal sheet, pixel-matched to macOS 27.3 Finder's
// CompressionPasswordSheet.nib (397×178 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string password: ""
    property string verifyPassword: ""
    property var onConfirm: null

    readonly property bool canSubmit: password !== "" && password === verifyPassword
    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color disFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color primaryFill: canSubmit ? (activeControls ? "#007aff" : ctrlFill) : disFill
    readonly property color primaryInk: canSubmit ? (activeControls ? "#ffffff" : btnInk) : disInk
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(cb) {
        password = "";
        verifyPassword = "";
        onConfirm = cb || null;
        visible = true;
        pwInput.forceActiveFocus();
    }

    function dismiss() {
        password = "";
        verifyPassword = "";
        pwInput.text = "";
        verifyInput.text = "";
        visible = false;
        onConfirm = null;
    }

    function submit() {
        if (password === "" || password !== verifyPassword)
            return;
        const cb = onConfirm;
        const pw = password;
        password = "";
        verifyPassword = "";
        pwInput.text = "";
        verifyInput.text = "";
        visible = false;
        onConfirm = null;
        if (cb) cb(pw);
    }

    anchors.fill: parent
    visible: false
    z: 50
    onVisibleChanged: if (!visible) { password = ""; verifyPassword = ""; pwInput.text = ""; verifyInput.text = ""; onConfirm = null; }

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
        visible: !sheet.matchNib
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: (mouse) => mouse.accepted = true
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 397
        height: 178
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3f3d3d" : "#e5e5e5"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Heading ("Choose a password for the archive.", 20, 20.5, 357×16 pt, 13pt Regular).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20.5
            width: 357
            height: 16
            text: qsTr("Choose a password for the archive.")
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: sheet.labelInk
            verticalAlignment: Text.AlignVCenter
        }

        // Password: label (78.5, 60.5, right edge 140.5).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 60.5
            width: 120.5
            height: 16
            text: qsTr("Password:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: sheet.labelInk
        }

        // Password field (frame 148.5, 56, 228.5×24 -> outer rim 147.5, 55, 230.5×26, r=7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 147.5
            y: 55
            width: 230.5
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: pwInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: pwInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                text: sheet.password
                onTextEdited: sheet.password = text
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } verifyInput.forceActiveFocus(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
            }
        }

        // Verify password: label (40, 94.5, right edge 140.5).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 94.5
            width: 120.5
            height: 16
            text: qsTr("Verify password:")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: sheet.labelInk
        }

        // Verify password field (frame 148.5, 90, 228.5×24 -> outer rim 147.5, 89, 230.5×26, r=7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 147.5
            y: 89
            width: 230.5
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: verifyInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: verifyInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                text: sheet.verifyPassword
                onTextEdited: sheet.verifyPassword = text
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: sheet.labelInk
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
            }
        }

        // Cancel button (213.5, 134, 66×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 213.5
            y: 134
            width: 66
            height: 24
            radius: 7
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.btnInk
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Compress primary button (291.5, 134, 85.5×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 291.5
            y: 134
            width: 85.5
            height: 24
            radius: 7
            color: compArea.pressed && sheet.canSubmit ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Compress")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.primaryInk
            }

            MouseArea {
                id: compArea
                anchors.fill: parent
                enabled: sheet.canSubmit
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
