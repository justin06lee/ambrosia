// macOS 26 Print Panel Copies stepper row (PMCopies-view-478x30).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30

    property bool isDark: Theme.dark
    property int copies: 1
    property int minCopies: 1
    property int maxCopies: 9999
    signal copiesChangedByUser(int value)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 12
        y: 7.5
        text: "Copies"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 377
        y: 2
        width: 62
        height: 26
        radius: 6.5
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 7
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            text: String(root.copies)
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"
            onEditingFinished: {
                var n = parseInt(text, 10)
                if (!isNaN(n)) {
                    root.copies = Math.max(root.minCopies, Math.min(root.maxCopies, n))
                    root.copiesChangedByUser(root.copies)
                }
            }
        }
    }

    // macOS 26 vertical stepper (bottom half dims when at minimum)
    Item {
        x: 446
        y: 3
        width: 20
        height: 24

        Canvas {
            id: stepperCanvas
            anchors.fill: parent
            property bool darkMode: root.isDark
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
                ctx.rect(0, 0, width, height / 2)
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
                ctx.rect(0, height / 2, width, height / 2)
                ctx.clip()
                ctx.beginPath()
                ctx.roundedRect(0, 0, width, height, r, r)
                ctx.fillStyle = canDec
                                ? (darkMode ? "#303030" : "#e3e3e3")
                                : (darkMode ? "#262626" : "#ececec")
                ctx.fill()
                ctx.restore()

                // Middle horizontal divider
                ctx.fillStyle = darkMode ? "#505050" : "#c3c3c3"
                ctx.fillRect(3, 11.5, width - 6, 1)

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
