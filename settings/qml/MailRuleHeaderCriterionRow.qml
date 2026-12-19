// macOS 26 Mail Rule Header Criterion row — pixel-matched to
// Mail RuleCriterionView-view-445x28-2 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 445
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string headerField: "Edit header list..."
    property string operatorText: "is equal to"
    property string matchValue: ""

    signal headerClicked()
    signal operatorClicked()

    onDkChanged: {
        chev1.requestPaint()
        chev2.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    // Header field popup (x=10, y=4, w=145.5, h=20)
    Rectangle {
        x: 10
        y: 4
        width: 145.5
        height: 20
        radius: 5
        color: hdrMa.pressed
            ? (root.dk ? "#3c3c3c" : "#d4d4d4")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.headerField
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        Canvas {
            id: chev1
            x: parent.width - 17
            y: 3
            width: 12
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#dedede" : "#222222"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2)
                ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: hdrMa
            anchors.fill: parent
            onClicked: root.headerClicked()
        }
    }

    // Operator popup (x=161.5, y=4, w=127.5, h=20)
    Rectangle {
        x: 161.5
        y: 4
        width: 127.5
        height: 20
        radius: 5
        color: opMa.pressed
            ? (root.dk ? "#3c3c3c" : "#d4d4d4")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.operatorText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        Canvas {
            id: chev2
            x: parent.width - 17
            y: 3
            width: 12
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#dedede" : "#222222"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2)
                ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: opMa
            anchors.fill: parent
            onClicked: root.operatorClicked()
        }
    }

    // Value text field (x=294, y=2, w=142, h=24)
    Rectangle {
        x: 294
        y: 2
        width: 142
        height: 24
        radius: 6
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.matchValue
            onTextChanged: root.matchValue = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
            clip: true
        }
    }
}
