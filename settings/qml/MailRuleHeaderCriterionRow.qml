// macOS 27.3 Golden Gate Mail Rule Header Criterion row — pixel-matched to
// Mail.app RuleCriterionView.nib (445x28) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 445
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string headerField: "Edit header list\u2026"
    property string operatorText: "is equal to"
    property string matchValue: ""

    signal headerClicked()
    signal operatorClicked()

    onDarkChanged: {
        chev1.requestPaint()
        chev2.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    // Header field popup (x=10, y=4, w=145.5, h=20)
    Rectangle {
        x: 10
        y: 4
        width: 145.5
        height: 20
        radius: 5
        color: hdrMa.pressed
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.headerField
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#dfdfdf" : "#232323"
            font.letterSpacing: Theme.trackingFor(11)
        }

        Canvas {
            id: chev1
            x: parent.width - 17
            y: 3
            width: 12
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#dfdfdf" : "#232323"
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
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.operatorText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#dfdfdf" : "#232323"
            font.letterSpacing: Theme.trackingFor(11)
        }

        Canvas {
            id: chev2
            x: parent.width - 17
            y: 3
            width: 12
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#dfdfdf" : "#232323"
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
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.matchValue
            onTextChanged: root.matchValue = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#fbfbfb" : "#050505"
            font.letterSpacing: Theme.trackingFor(11)
            clip: true
        }
    }
}
