// macOS 26 VoiceOver Quickstart "Select a Date and Time" training pane (DateTime-view-726x480).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 726
    implicitHeight: 480

    property bool isDark: Theme.dark
    property string heading: "Select a Date and Time"
    property string dateText: "2/13/1982"
    property string timeText: "5:00:00 PM"
    signal dateChanged(string value)
    signal timeChanged(string value)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 20; y: 20; width: 686; height: 60
        color: "#cbd8ff"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -7.5
            text: root.heading
            font.family: Theme.uiFont
            font.pixelSize: 38
            color: root.isDark ? "#ffffff" : "#000000"
            renderType: Text.QtRendering
        }
    }

    Canvas {
        id: topBar
        x: 18; y: 86; width: 690; height: 8.5
        property bool darkMode: root.isDark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width, h = height, r = 5.0
            ctx.fillStyle = root.isDark ? "#272727" : "#ececec"
            ctx.beginPath()
            ctx.moveTo(2.0, h)
            ctx.lineTo(2.0, r + 2.0)
            ctx.quadraticCurveTo(2.0, 2.5, r + 2.0, 2.5)
            ctx.lineTo(w - r - 2.0, 2.5)
            ctx.quadraticCurveTo(w - 2.0, 2.5, w - 2.0, r + 2.0)
            ctx.lineTo(w - 2.0, h)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.isDark ? "#666666" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(1.0, h)
            ctx.lineTo(1.0, r + 1.0)
            ctx.quadraticCurveTo(1.0, 1.0, r + 1.0, 1.0)
            ctx.lineTo(w - r - 1.0, 1.0)
            ctx.quadraticCurveTo(w - 1.0, 1.0, w - 1.0, r + 1.0)
            ctx.lineTo(w - 1.0, h)
            ctx.stroke()
        }
    }

    Rectangle {
        x: 40; y: 108; width: 646; height: 246
        color: "#ddfee9"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"
    }

    component RegularStepper: Rectangle {
        signal stepUp()
        signal stepDown()
        width: 20
        height: 24
        radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Rectangle {
            x: 3.5; y: 11.5; width: parent.width - 7; height: 1
            color: root.isDark ? "#505050" : "#c3c3c3"
        }

        Canvas {
            id: stpCanvas
            anchors.fill: parent
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#bcbcbc" : "#727272"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.2, 7.6); ctx.lineTo(10.0, 3.8); ctx.lineTo(13.8, 7.6)
                ctx.moveTo(6.2, 16.4); ctx.lineTo(10.0, 20.2); ctx.lineTo(13.8, 16.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: function(m) {
                if (m.y < parent.height / 2) parent.stepUp()
                else parent.stepDown()
            }
        }
    }

    Text {
        x: 200; y: 386; width: 141.5
        horizontalAlignment: Text.AlignRight
        text: "Enter a date"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 349.5; y: 381; width: 85; height: 26; radius: 6
        color: root.isDark ? "#171717" : "#fefefe"
        border.width: 1
        border.color: root.isDark ? "#292929" : "#e3e3e3"

        Rectangle {
            visible: !root.isDark
            anchors.fill: parent
            anchors.margins: 3
            radius: 3
            color: "#ffffff"
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignHCenter
            text: root.dateText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#272727"
            renderType: Text.QtRendering
            onTextEdited: { root.dateText = text; root.dateChanged(text) }
        }
    }

    RegularStepper {
        x: 437.5; y: 382
        onStepUp: root.dateChanged(root.dateText)
        onStepDown: root.dateChanged(root.dateText)
    }

    Text {
        x: 200; y: 420; width: 141.5
        horizontalAlignment: Text.AlignRight
        text: "Enter a time"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 349.5; y: 415; width: 85; height: 26; radius: 6
        color: root.isDark ? "#171717" : "#fefefe"
        border.width: 1
        border.color: root.isDark ? "#292929" : "#e3e3e3"

        Rectangle {
            visible: !root.isDark
            anchors.fill: parent
            anchors.margins: 3
            radius: 3
            color: "#ffffff"
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 4; anchors.rightMargin: 4
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignRight
            text: root.timeText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#272727"
            renderType: Text.QtRendering
            onTextEdited: { root.timeText = text; root.timeChanged(text) }
        }
    }

    RegularStepper {
        x: 437.5; y: 416
        onStepUp: root.timeChanged(root.timeText)
        onStepDown: root.timeChanged(root.timeText)
    }

    Canvas {
        id: botBar
        x: 18; y: 453.5; width: 690; height: 8.5
        property bool darkMode: root.isDark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width, h = height, r = 5.0
            ctx.fillStyle = root.isDark ? "#272727" : "#ececec"
            ctx.beginPath()
            ctx.moveTo(2.0, 0)
            ctx.lineTo(2.0, h - r - 2.0)
            ctx.quadraticCurveTo(2.0, h - 2.5, r + 2.0, h - 2.5)
            ctx.lineTo(w - r - 2.0, h - 2.5)
            ctx.quadraticCurveTo(w - 2.0, h - 2.5, w - 2.0, h - r - 2.0)
            ctx.lineTo(w - 2.0, 0)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.isDark ? "#666666" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(1.0, 0)
            ctx.lineTo(1.0, h - r - 1.0)
            ctx.quadraticCurveTo(1.0, h - 1.0, r + 1.0, h - 1.0)
            ctx.lineTo(w - r - 1.0, h - 1.0)
            ctx.quadraticCurveTo(w - 1.0, h - 1.0, w - 1.0, h - r - 1.0)
            ctx.lineTo(w - 1.0, 0)
            ctx.stroke()
        }
    }
}
