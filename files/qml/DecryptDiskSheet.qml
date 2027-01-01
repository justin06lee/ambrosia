import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Turn Off Encryption / Unlock Disk password sheet, pixel-matched to macOS 27.3
// Finder's DecryptionPasswordSheet.nib (430×157 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var finder: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property url iconSource: "qrc:/qt/qml/Files/art/folder.svg"
    property alias cardItem: card

    property string diskName: "^0"
    property string password: ""
    property var onDecrypt: null

    readonly property bool canSubmit: password !== ""
    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color disFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color primaryFill: canSubmit ? (activeControls ? "#007aff" : ctrlFill) : disFill
    readonly property color primaryInk: canSubmit ? (activeControls ? "#ffffff" : btnInk) : disInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(name, cb) {
        diskName = name || qsTr("Volume");
        password = "";
        onDecrypt = cb || null;
        visible = true;
        pwInput.forceActiveFocus();
    }

    function dismiss() {
        password = "";
        visible = false;
        onDecrypt = null;
    }

    function submit() {
        if (password === "")
            return;
        const cb = onDecrypt;
        const pw = password;
        password = "";
        visible = false;
        onDecrypt = null;
        if (cb) cb(pw);
    }

    anchors.fill: parent
    visible: false
    z: 45
    onVisibleChanged: if (!visible) { password = ""; pwInput.text = ""; onDecrypt = null; }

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
        width: 430
        height: 157
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3f3d3d" : "#e5e5e5")
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Volume / folder icon (36, 36, 32×32 pt inside 20,20,64×64 slot).
        Image {
            anchors.left: parent.left
            anchors.leftMargin: 36
            y: 36
            width: 32
            height: 32
            source: sheet.iconSource
            sourceSize: Qt.size(64, 64)
            smooth: true
        }

        // Heading (103, 20.5, 309×16 pt, 13pt Bold).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 103
            y: 20.5
            width: 309
            height: 16
            text: qsTr("A password is required to turn off encryption.")
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: sheet.headingInk
            verticalAlignment: Text.AlignVCenter
        }

        // Subtitle (103, 44, 309×14 pt, 11pt Regular).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 103
            y: 44
            width: 309
            height: 14
            text: qsTr("Please enter the password for “%1”.").arg(sheet.diskName)
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            color: sheet.labelInk
            verticalAlignment: Text.AlignVCenter
        }

        // Password: label (103, 77.5, 64×16 pt).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 103
            y: 77.5
            width: 64
            height: 16
            text: qsTr("Password:")
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: sheet.labelInk
            verticalAlignment: Text.AlignVCenter
        }

        // Password field (frame 172, 73, 238×24 -> outer rim 171, 72, 240×26, r=7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 171
            y: 72
            width: 240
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
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; decPwMenu.open(); }
                }
                Platform.Menu {
                    id: decPwMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Paste"); enabled: pwInput.canPaste; onTriggered: pwInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: pwInput.text.length > 0; onTriggered: pwInput.selectAll() }
                }
            }
        }

        // Circular Help button (?, 20, 113, 24×24 pt).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 113
            width: 24
            height: 24
            radius: 12
            color: helpArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "?"
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 15
                font.weight: 500
                font.variableAxes: ({ opsz: 15 })
                renderType: Text.NativeRendering
                color: sheet.btnInk
            }

            MouseArea {
                id: helpArea
                anchors.fill: parent
            }
        }

        // Cancel button (189, 113, 66×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 189
            y: 113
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

        // Turn Off Encryption primary button (267, 113, 143×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 267
            y: 113
            width: 143
            height: 24
            radius: 7
            color: decArea.pressed && sheet.canSubmit ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -0.5
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Turn Off Encryption")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.primaryInk
            }

            MouseArea {
                id: decArea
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
