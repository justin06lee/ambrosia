import QtQuick
import Qt.labs.platform as Platform
import Ambrosia

// Calendar "Go to date" sheet (⇧⌘T), pixel-matched to macOS 27.3's
// GoToDay.nib (288×126 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property string dateText: matchNib ? "1/   1/2001" : "1/  1/2001"

    signal showDate(string value)
    signal cancelled()
    signal stepUp()
    signal stepDown()

    width: 288
    height: 126
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color accentBlue: "#017aff"

    // Hand-drawn 64x64 folder/calendar badge (24, 15)
    Canvas {
        x: 24
        y: 15
        width: 64
        height: 64
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            c.fillStyle = "#48b6ee";
            c.beginPath(); c.roundedRect(3, 8, 22, 11, 3, 3); c.fill();
            c.beginPath(); c.roundedRect(3, 12, 58, 42, 4, 4); c.fill();
            const g = c.createLinearGradient(0, 17, 0, 56);
            g.addColorStop(0, "#6ed2fb");
            g.addColorStop(1, "#3baee9");
            c.fillStyle = g;
            c.beginPath(); c.roundedRect(3, 17, 58, 39, 4, 4); c.fill();
        }
    }

    Text {
        x: 103
        y: 15.5
        text: qsTr("Go to date")
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 103
        y: 44.5
        text: qsTr("Date:")
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 141.5
        y: 38
        width: 91.5
        height: 26
        radius: 7
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (root.dark ? "#858383" : "#8c8c8c") : (root.dark ? "#3f3e3e" : "#e0e0e0")

        TextInput {
            id: dateInput
            anchors.fill: parent
            anchors.topMargin: 1
            anchors.leftMargin: 13
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.dateText
            onTextEdited: root.dateText = text
            color: root.inkPrimary
            selectionColor: Theme.textHighlight
            selectedTextColor: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            selectByMouse: true
            Keys.onReturnPressed: root.showDate(text)
            Keys.onEnterPressed: root.showDate(text)
            Keys.onEscapePressed: root.cancelled()
            Keys.onUpPressed: root.stepUp()
            Keys.onDownPressed: root.stepDown()
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => { mouse.accepted = true; dateInputMenu.open(); }
            }
            Platform.Menu {
                id: dateInputMenu
                onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                Platform.MenuItem { text: qsTr("Undo"); enabled: dateInput.canUndo; onTriggered: { dateInput.undo(); root.dateText = dateInput.text; } }
                Platform.MenuItem { text: qsTr("Redo"); enabled: dateInput.canRedo; onTriggered: { dateInput.redo(); root.dateText = dateInput.text; } }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Cut"); enabled: dateInput.selectedText.length > 0; onTriggered: { dateInput.cut(); root.dateText = dateInput.text; } }
                Platform.MenuItem { text: qsTr("Copy"); enabled: dateInput.selectedText.length > 0; onTriggered: dateInput.copy() }
                Platform.MenuItem { text: qsTr("Paste"); enabled: dateInput.canPaste; onTriggered: { dateInput.paste(); root.dateText = dateInput.text; } }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Select All"); enabled: dateInput.text.length > 0; onTriggered: dateInput.selectAll() }
            }
        }
    }

    Rectangle {
        visible: !root.matchNib || root.dark
        x: 236
        y: 39
        width: 20
        height: 24
        radius: 6
        color: root.btnFill

        Rectangle {
            x: 3
            y: 11.5
            width: parent.width - 6
            height: 1
            color: root.dark ? "#585757" : "#c4c4c4"
        }

        Canvas {
            anchors.fill: parent
            property color ink: root.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(6.5, 8.5); ctx.lineTo(10, 4.5); ctx.lineTo(13.5, 8.5);
                ctx.moveTo(6.5, 15.5); ctx.lineTo(10, 19.5); ctx.lineTo(13.5, 15.5);
                ctx.stroke();
            }
        }

        MouseArea {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 12
            onClicked: root.stepUp()
        }
        MouseArea {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 12
            onClicked: root.stepDown()
        }
    }

    Rectangle {
        x: 112
        y: 83
        width: 72
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: qsTr("Cancel")
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 196
        y: 83
        width: 72
        height: 24
        radius: 7
        color: root.activeControls ? root.accentBlue : root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: qsTr("Show")
            color: root.activeControls ? "#ffffff" : root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.showDate(root.dateText)
        }
    }
}
