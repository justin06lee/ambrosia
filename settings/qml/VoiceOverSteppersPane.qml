// macOS 27.3 VoiceOver Quickstart "Use Steppers" training pane (Adjusters.nib, 755×480).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 755
    implicitHeight: 480

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string heading: "Use Steppers"
    property string ageText: ""
    property string childrenText: ""
    property int ageValue: 0
    property int childrenValue: 0

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 20; y: 20; width: 715; height: 63.5
        color: "#cbd8ff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -7.5
            text: root.heading
            font.family: Theme.uiFont
            font.pixelSize: 38
            font.variableAxes: ({ opsz: 38 })
            color: root.dark ? "#ffffff" : "#000000"
            renderType: Text.NativeRendering
        }
    }

    Canvas {
        id: topBar
        x: 18; y: 89.0; width: 719; height: 9.0
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var w = width, h = height, r = 5.0
            var grad = ctx.createLinearGradient(0, 2.5, 0, h)
            if (root.dark) {
                grad.addColorStop(0.0, "#1e1e1e")
                grad.addColorStop(0.18, "#242424")
                grad.addColorStop(0.45, "#262626")
                grad.addColorStop(1.0, "#272727")
            } else {
                grad.addColorStop(0.0, "#cccccc")
                grad.addColorStop(0.15, "#dedede")
                grad.addColorStop(0.42, "#e7e7e7")
                grad.addColorStop(0.75, "#ebebeb")
                grad.addColorStop(1.0, "#ececec")
            }
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.moveTo(2.0, h)
            ctx.lineTo(2.0, r + 2.5)
            ctx.quadraticCurveTo(2.0, 2.5, r + 2.0, 2.5)
            ctx.lineTo(w - r - 2.0, 2.5)
            ctx.quadraticCurveTo(w - 2.0, 2.5, w - 2.0, r + 2.5)
            ctx.lineTo(w - 2.0, h)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.dark ? "#666666" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(1.0, h)
            ctx.lineTo(1.0, r + 1.5)
            ctx.quadraticCurveTo(1.0, 1.5, r + 1.0, 1.5)
            ctx.lineTo(w - r - 1.0, 1.5)
            ctx.quadraticCurveTo(w - 1.0, 1.5, w - 1.0, r + 1.5)
            ctx.lineTo(w - 1.0, h)
            ctx.stroke()

            if (!root.dark) {
                ctx.fillStyle = "#e8e8e8"
                ctx.fillRect(r + 1.0, 0.0, w - 2 * r - 2.0, 0.5)
            }
        }
    }

    Rectangle {
        x: 40; y: 111.5; width: 675; height: 228.5
        color: "#ddfee9"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"
    }

    component VoStepper: Rectangle {
        signal stepUp()
        signal stepDown()
        width: 20
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Rectangle {
            x: 3.5; y: 11.5; width: parent.width - 7; height: 1
            color: root.dark ? "#514f4f" : "#cbcbcb"
        }

        Canvas {
            id: stpChev
            anchors.fill: parent
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#a4a3a3" : "#767676"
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
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 395; y: 365; width: 67; height: 26; radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.ageText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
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
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 395; y: 395; width: 67; height: 26; radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.childrenText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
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
        x: 18; y: 453.5; width: 719; height: 9.0
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var w = width, h = height, r = 5.0
            var grad = ctx.createLinearGradient(0, 0, 0, h - 2.5)
            if (root.dark) {
                grad.addColorStop(0.0, "#272727")
                grad.addColorStop(0.72, "#262626")
                grad.addColorStop(0.90, "#242424")
                grad.addColorStop(1.0, "#1e1e1e")
            } else {
                grad.addColorStop(0.0, "#ececec")
                grad.addColorStop(0.70, "#ececec")
                grad.addColorStop(0.85, "#eaeaea")
                grad.addColorStop(1.0, "#dadada")
            }
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.moveTo(2.0, 0)
            ctx.lineTo(2.0, h - r - 2.5)
            ctx.quadraticCurveTo(2.0, h - 2.5, r + 2.0, h - 2.5)
            ctx.lineTo(w - r - 2.0, h - 2.5)
            ctx.quadraticCurveTo(w - 2.0, h - 2.5, w - 2.0, h - r - 2.5)
            ctx.lineTo(w - 2.0, 0)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.dark ? "#666666" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(1.0, 0)
            ctx.lineTo(1.0, h - r - 1.5)
            ctx.quadraticCurveTo(1.0, h - 1.5, r + 1.0, h - 1.5)
            ctx.lineTo(w - r - 1.0, h - 1.5)
            ctx.quadraticCurveTo(w - 1.0, h - 1.5, w - 1.0, h - r - 1.5)
            ctx.lineTo(w - 1.0, 0)
            ctx.stroke()

            if (!root.dark) {
                ctx.fillStyle = "#e8e8e8"
                ctx.fillRect(r + 1.0, h - 0.5, w - 2 * r - 2.0, 0.5)
            }
        }
    }
}
