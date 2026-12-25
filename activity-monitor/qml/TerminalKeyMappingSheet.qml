import QtQuick
import Ambrosia

// Terminal Keyboard Mapping editor sheet, pixel-matched to macOS 27.3
// Terminal.app TTAppPreferences.nib (310×270 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string selectedKey: "keys"
    property string selectedModifier: "modifiers"
    property string selectedAction: "Send Text:"
    property string sendText: ""
    signal accepted()
    signal cancelled()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    implicitWidth: 310
    implicitHeight: 270

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    component SmallPopUp: Rectangle {
        property string currentText: ""
        property var items: []
        signal selected(string value)
        height: 20
        radius: 6
        color: ma.pressed ? root.btnPressed : root.btnFill

        Text {
            x: 10; y: 0; width: parent.width - 26; height: parent.height
            text: parent.currentText
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        Canvas {
            x: parent.width - 17; y: 4; width: 10; height: 12
            property color inkCol: root.ctlInk
            onInkColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = inkCol
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.2); ctx.lineTo(5.0, 1.8); ctx.lineTo(7.5, 4.2)
                ctx.moveTo(2.5, 7.8); ctx.lineTo(5.0, 10.2); ctx.lineTo(7.5, 7.8)
                ctx.stroke()
            }
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (parent.items.length > 0) {
                    var idx = parent.items.indexOf(parent.currentText)
                    var next = parent.items[(idx + 1) % parent.items.length]
                    parent.currentText = next
                    parent.selected(next)
                }
            }
        }
    }

    Text { x: 43.5; y: 22; width: 26.5; height: 14; text: "Key:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    SmallPopUp {
        x: 76; y: 16; width: 214
        currentText: root.selectedKey
        items: ["keys", "F1", "F2", "F3", "Home", "End", "Page Up", "Page Down"]
        onSelected: function(v) { root.selectedKey = v }
    }

    Text { x: 19; y: 49; width: 51; height: 14; text: "Modifier:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    SmallPopUp {
        x: 76; y: 45; width: 214
        currentText: root.selectedModifier
        items: ["modifiers", "None", "Shift", "Control", "Option"]
        onSelected: function(v) { root.selectedModifier = v }
    }

    Text { x: 29; y: 77; width: 41; height: 14; text: "Action:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    SmallPopUp {
        x: 76; y: 74; width: 214
        currentText: root.selectedAction
        items: ["Send Text:", "Scroll to Top", "Scroll to Bottom", "Scroll Page Up", "Scroll Page Down"]
        onSelected: function(v) { root.selectedAction = v }
    }

    // Send Text field (76,102 214×24 -> visual 75,101 216×26)
    Rectangle {
        x: 75; y: 101; width: 216; height: 26; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            text: root.sendText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onTextEdited: root.sendText = text
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    // Mini Delete One Character button (178.5,134 111.5×16 r=4)
    Rectangle {
        x: 178.5; y: 134; width: 111.5; height: 16; radius: 4
        color: delMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: "Delete One Character"; color: root.ctlInk; font.family: Theme.uiFont; font.pixelSize: 9; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 9 }) }
        MouseArea {
            id: delMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: if (root.sendText.length > 0) root.sendText = root.sendText.slice(0, -1)
        }
    }

    Text {
        x: 74; y: 158; width: 218; height: 64
        text: "Control characters appear as a backslash followed by three octal digits. A backslash will appear as double backslashes."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Rectangle {
        x: 170; y: 230; width: 56; height: 20; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctlInk; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
        MouseArea { id: cancelMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 234; y: 230; width: 56; height: 20; radius: 6
        color: okMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctlInk; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
        MouseArea { id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted() }
    }
}
