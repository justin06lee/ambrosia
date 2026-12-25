import QtQuick
import Ambrosia

// Mail Rule Action row, pixel-matched to macOS 27.3
// Mail.app RulesPreferences.nib (507×28 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string actionName: "Copy Message"
    property string targetMailbox: "Inbox"
    property var actions: ["Move Message", "Copy Message", "Set Color of Message", "Play Sound", "Mark as Read", "Delete Message"]
    property var mailboxes: ["Inbox", "Archive", "Work", "Trash"]
    signal removeRequested()
    signal addRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popPressed: dark ? "#444242" : "#dadada"

    implicitWidth: 507
    implicitHeight: 28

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
        color: ma.pressed ? root.popPressed : root.popFill

        Text {
            x: 10; y: 0; width: parent.width - 26; height: parent.height
            text: parent.currentText
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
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

    SmallPopUp {
        x: 10; y: 4; width: 117
        currentText: root.actionName
        items: root.actions
        onSelected: function(v) { root.actionName = v }
    }

    Text {
        x: 133; y: 7; width: 64; height: 14
        text: "to mailbox:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    SmallPopUp {
        x: 200.5; y: 4; width: 131.5
        currentText: root.matchNib ? "<Do not localize>" : root.targetMailbox
        items: root.mailboxes
        onSelected: function(v) { root.targetMailbox = v }
    }

    // Circular minus button (451,6 16×16)
    Rectangle {
        x: 451; y: 6; width: 16; height: 16; radius: 8
        color: minusMa.pressed ? root.popPressed : root.popFill
        Rectangle { x: 4; y: 7.5; width: 8; height: 1; color: root.ctlInk }
        MouseArea { id: minusMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.removeRequested() }
    }

    // Circular plus button (479,6 16×16)
    Rectangle {
        x: 479; y: 6; width: 16; height: 16; radius: 8
        color: plusMa.pressed ? root.popPressed : root.popFill
        Rectangle { x: 4; y: 7.5; width: 8; height: 1; color: root.ctlInk }
        Rectangle { x: 7.5; y: 4; width: 1; height: 8; color: root.ctlInk }
        MouseArea { id: plusMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addRequested() }
    }
}
