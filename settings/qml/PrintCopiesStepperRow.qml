// macOS 27.3 Print Panel Copies stepper row (PMCopies-view-478x30).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property int copies: 1
    property int minCopies: 1
    property int maxCopies: 9999
    signal copiesChangedByUser(int value)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 12
        y: 7
        text: "Copies"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 377
        y: 2
        width: 62
        height: 26
        radius: 6.5
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 7
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            text: String(root.copies)
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.dark ? "#fbfbfb" : "#050505"
            onEditingFinished: {
                var n = parseInt(text, 10)
                if (!isNaN(n)) {
                    root.copies = Math.max(root.minCopies, Math.min(root.maxCopies, n))
                    root.copiesChangedByUser(root.copies)
                }
            }
        }
    }

    // macOS 27.3 vertical stepper (bottom half dims when at minimum)
    Item {
        x: 446
        y: 3
        width: 20
        height: 24

        Canvas {
            id: stepperCanvas
            anchors.fill: parent
            property bool darkMode: root.dark
            property bool canDec: root.copies > root.minCopies
            property bool canInc: root.copies < root.maxCopies
            onDarkModeChanged: requestPaint()
            onCanDecChanged: requestPaint()
            onCanIncChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var r = 6
                // Top half fill
                ctx.save()
                ctx.beginPath()
                ctx.rect(0, 0, width, 11.5)
                ctx.clip()
                ctx.beginPath()
                ctx.roundedRect(0, 0, width, height, r, r)
                ctx.fillStyle = canInc
                                ? (darkMode ? "#303030" : "#e3e3e3")
                                : (darkMode ? "#262626" : "#ececec")
                ctx.fill()
                ctx.restore()

                // Bottom half fill
                ctx.save()
                ctx.beginPath()
                ctx.rect(0, 12.5, width, 11.5)
                ctx.clip()
                ctx.beginPath()
                ctx.roundedRect(0, 0, width, height, r, r)
                ctx.fillStyle = canDec
                                ? (darkMode ? "#303030" : "#e3e3e3")
                                : (darkMode ? "#262626" : "#ececec")
                ctx.fill()
                ctx.restore()

                // Middle horizontal divider
                ctx.fillStyle = darkMode ? "#514f4f" : "#cbcbcb"
                ctx.fillRect(0, 11.5, width, 0.5)
                ctx.fillStyle = darkMode ? "#484646" : "#d5d5d5"
                ctx.fillRect(0, 12.0, width, 0.5)

                // Up chevron
                ctx.strokeStyle = canInc
                                  ? (darkMode ? "#b5b5b5" : "#5c5c5c")
                                  : (darkMode ? "#929191" : "#727272")
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.5, 8.2)
                ctx.lineTo(10.0, 4.7)
                ctx.lineTo(13.5, 8.2)
                ctx.stroke()

                // Down chevron
                ctx.strokeStyle = canDec
                                  ? (darkMode ? "#b5b5b5" : "#5c5c5c")
                                  : (darkMode ? "#929191" : "#727272")
                ctx.beginPath()
                ctx.moveTo(6.5, 15.8)
                ctx.lineTo(10.0, 19.3)
                ctx.lineTo(13.5, 15.8)
                ctx.stroke()
            }
        }

        MouseArea {
            x: 0; y: 0; width: 20; height: 12
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.copies < root.maxCopies) {
                    root.copies++
                    root.copiesChangedByUser(root.copies)
                }
            }
        }

        MouseArea {
            x: 0; y: 12; width: 20; height: 12
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.copies > root.minCopies) {
                    root.copies--
                    root.copiesChangedByUser(root.copies)
                }
            }
        }
    }
}
