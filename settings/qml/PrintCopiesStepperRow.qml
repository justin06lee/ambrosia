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
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 12
        y: 7
        text: "Copies"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 377
        y: 2
        width: 62
        height: 26
        radius: 6.5
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 7
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            text: String(root.copies)
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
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
                                ? (darkMode ? "#3b3a3a" : "#efefef")
                                : (darkMode ? "#302f2f" : "#f7f7f7")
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
                                ? (darkMode ? "#3b3a3a" : "#efefef")
                                : (darkMode ? "#302f2f" : "#f7f7f7")
                ctx.fill()
                ctx.restore()

                // Middle horizontal divider
                ctx.fillStyle = darkMode ? "#5b5b5b" : "#d5d5d5"
                ctx.fillRect(0, 11.5, width, 0.5)
                ctx.fillStyle = darkMode ? "#525151" : "#dddddd"
                ctx.fillRect(0, 12.0, width, 0.5)

                // Up chevron
                ctx.strokeStyle = canInc
                                  ? (darkMode ? "#cccccc" : "#3a3a3a")
                                  : (darkMode ? "#6e6e6e" : "#9c9c9c")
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
                                  ? (darkMode ? "#cccccc" : "#3a3a3a")
                                  : (darkMode ? "#9a9a9a" : "#767676")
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
