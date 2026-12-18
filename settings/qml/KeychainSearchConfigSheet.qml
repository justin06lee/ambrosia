// macOS 26 Keychain Access search configuration sheet (configKeychain-win-480x360).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 360

    property bool isDark: Theme.dark
    property var scopes: ["User", "System"]
    property int scopeIndex: 0
    signal helpClicked()
    signal addClicked()
    signal removeClicked()
    signal cancelClicked()
    signal okClicked()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 20.5
        width: 56
        text: "Show:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Scope popup
    Rectangle {
        x: 65
        y: 16
        width: 162
        height: 24
        radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.scopes[root.scopeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.isDark ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        Canvas {
            id: popupChev
            x: parent.width - 18
            y: 4
            width: 14
            height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#c8c8c8" : "#262626"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0)
                ctx.lineTo(6.5, 3.0)
                ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0)
                ctx.lineTo(6.5, 13.0)
                ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.scopeIndex = (root.scopeIndex + 1) % root.scopes.length
        }
    }

    // Keychains table
    Rectangle {
        x: 0
        y: 58
        width: 480
        height: 238
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"

        // Header
        Item {
            x: 1
            y: 1
            width: 478
            height: 27

            Repeater {
                model: [48, 103, 266]
                Rectangle {
                    required property int modelData
                    x: modelData - 1
                    y: 6
                    width: 1
                    height: 15.5
                    color: root.isDark ? "#424242" : "#e5e5e5"
                }
            }

            Text {
                x: 53
                y: 6.5
                text: "Shared"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Normal
                color: root.isDark ? "#fafafa" : "#060606"
                renderType: Text.QtRendering
            }

            Text {
                x: 108
                y: 6.5
                text: "Name"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Normal
                color: root.isDark ? "#fafafa" : "#060606"
                renderType: Text.QtRendering
            }

            Text {
                x: 271
                y: 6.5
                text: "Location"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Normal
                color: root.isDark ? "#fafafa" : "#060606"
                renderType: Text.QtRendering
            }
        }

        Rectangle {
            x: 1
            y: 28
            width: 478
            height: 1
            color: root.isDark ? "#383838" : "#e5e5e5"
        }

        Rectangle {
            visible: root.isDark
            x: 1
            y: 29
            width: 478
            height: 0.5
            color: "#2e2e2e"
        }
    }

    // Help (?) circle button
    Rectangle {
        x: 16.5
        y: 317.5
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed
               ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
               : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Normal
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }

    // Add / Remove segmented control
    Rectangle {
        x: 51
        y: 320
        width: 47
        height: 20
        color: root.isDark ? "#393939" : "#eeeeee"
        border.width: 1
        border.color: root.isDark ? "#565656" : "#afafaf"

        Canvas {
            id: pmGrad
            x: 1
            y: 1
            width: 45
            height: 18
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                var g = ctx.createLinearGradient(0, 0, 0, height)
                if (root.isDark) {
                    g.addColorStop(0.0, "#363636")
                    g.addColorStop(1.0, "#3f3f3f")
                } else {
                    g.addColorStop(0.0, "#e3e3e3")
                    g.addColorStop(0.5, "#eeeeee")
                    g.addColorStop(1.0, "#f7f7f7")
                }
                ctx.fillStyle = g
                ctx.fillRect(0, 0, width, height)
            }
        }

        // Middle divider
        Rectangle {
            x: 23
            y: 1
            width: 1
            height: 18
            color: root.isDark ? "#808080" : "#afafaf"
        }

        // Plus glyph
        Item {
            x: 1
            y: 1
            width: 22
            height: 18

            Rectangle {
                x: 6
                y: 8.5
                width: 10
                height: 1
                color: root.isDark ? "#dfdfdf" : "#232323"
            }

            Rectangle {
                x: 10.5
                y: 4
                width: 1
                height: 10
                color: root.isDark ? "#dfdfdf" : "#232323"
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.addClicked()
            }
        }

        // Minus glyph
        Item {
            x: 24
            y: 1
            width: 22
            height: 18

            Rectangle {
                x: 6
                y: 8.5
                width: 10
                height: 1
                color: root.isDark ? "#dfdfdf" : "#232323"
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.removeClicked()
            }
        }
    }

    // Cancel & OK buttons
    Rectangle {
        x: 304
        y: 316
        width: 72
        height: 24
        radius: 6
        color: cMa.pressed
               ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
               : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: cMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 388
        y: 316
        width: 72
        height: 24
        radius: 6
        color: okMa.pressed
               ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
               : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked()
        }
    }
}
