// macOS 26 VoiceOver Quickstart "Use Steppers" training pane (Adjusters-view-755x480).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 755
    implicitHeight: 480

    property bool isDark: Theme.dark
    property string heading: "Use Steppers"
    property string ageText: ""
    property string childrenText: ""
    property int ageValue: 0
    property int childrenValue: 0

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 20; y: 20; width: 715; height: 61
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
        x: 18; y: 88.5; width: 719; height: 8.5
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
        x: 40; y: 110.5; width: 675; height: 229.5
        color: "#ddfee9"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"
    }

    component VoStepper: Rectangle {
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
            id: stpChev
            anchors.fill: parent
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#bcbcbc" : "#5e5e5e"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.5, 7.5); ctx.lineTo(10.0, 4.0); ctx.lineTo(13.5, 7.5)
                ctx.moveTo(6.5, 16.5); ctx.lineTo(10.0, 20.0); ctx.lineTo(13.5, 16.5)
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
        x: 240; y: 370; width: 141
        horizontalAlignment: Text.AlignRight
        text: "Age:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 395; y: 365; width: 67; height: 26; radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.ageText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
            onTextEdited: root.ageText = text
        }
    }

    VoStepper {
        x: 469; y: 366.5
        onStepUp: { root.ageValue += 1; root.ageText = String(root.ageValue) }
        onStepDown: { root.ageValue = Math.max(0, root.ageValue - 1); root.ageText = String(root.ageValue) }
    }

    Text {
        x: 240; y: 398; width: 143
        horizontalAlignment: Text.AlignRight
        text: "Number of Children"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 395; y: 395; width: 67; height: 26; radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.childrenText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
            onTextEdited: root.childrenText = text
        }
    }

    VoStepper {
        x: 469; y: 396.5
        onStepUp: { root.childrenValue += 1; root.childrenText = String(root.childrenValue) }
        onStepDown: { root.childrenValue = Math.max(0, root.childrenValue - 1); root.childrenText = String(root.childrenValue) }
    }

    Canvas {
        id: botBar
        x: 18; y: 453.5; width: 719; height: 8.5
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
