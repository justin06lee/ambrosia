// macOS 27.3 Golden Gate Mail Smart Mailbox "Message has flag" criterion row (SmartMailboxCriterionView.nib 538x28).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 538
    implicitHeight: 28

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var fields: ["Message has flag", "Message is unread", "Message is flagged"]
    property int fieldIndex: 0
    property var flags: ["Red", "Orange", "Yellow", "Green", "Blue", "Purple", "Gray"]
    property int flagIndex: 0
    signal ruleChanged()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    component ChevCanvas: Canvas {
        id: chev
        y: 3
        width: 12
        height: 14
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.dark ? "#dfdfdf" : "#232323"
            ctx.lineWidth = 1.25
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(3.0, 5.2); ctx.lineTo(5.5, 2.7); ctx.lineTo(8.0, 5.2)
            ctx.moveTo(3.0, 8.8); ctx.lineTo(5.5, 11.3); ctx.lineTo(8.0, 8.8)
            ctx.stroke()
        }
    }

    Rectangle {
        x: 10; y: 4; width: 131; height: 20; radius: 5
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            x: 10; width: parent.width - 26
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.fields[root.fieldIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#dfdfdf" : "#232323"
            font.letterSpacing: Theme.trackingFor(11)
        }

        ChevCanvas { x: parent.width - 17.5 }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.fieldIndex = (root.fieldIndex + 1) % root.fields.length; root.ruleChanged() }
        }
    }

    Rectangle {
        x: 147; y: 4; width: 89.5; height: 20; radius: 5
        color: root.dark ? "#303030" : "#e3e3e3"

        Canvas {
            id: flagGlyph
            x: 10; y: 4.5; width: 10; height: 11
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = "#000000"
                ctx.fillRect(0.2, 0.5, 1.0, 10.0)
                ctx.beginPath()
                ctx.moveTo(1.2, 0.7)
                ctx.bezierCurveTo(3.5, 0.2, 6.2, 1.5, 8.6, 0.9)
                ctx.lineTo(8.6, 6.4)
                ctx.bezierCurveTo(6.2, 7.0, 3.5, 5.7, 1.2, 6.2)
                ctx.closePath()
                ctx.fill()
            }
        }

        Text {
            x: 22; width: parent.width - 38
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.flags[root.flagIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#dfdfdf" : "#232323"
            font.letterSpacing: Theme.trackingFor(11)
        }

        ChevCanvas { x: parent.width - 17.5 }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.flagIndex = (root.flagIndex + 1) % root.flags.length; root.ruleChanged() }
        }
    }
}
