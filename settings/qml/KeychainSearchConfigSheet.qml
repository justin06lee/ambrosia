// macOS 27.3 Golden Gate Keychain Access search configuration sheet (configKeychain-win-480x360).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 360

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var scopes: ["User", "System"]
    property int scopeIndex: 0
    signal helpClicked()
    signal addClicked()
    signal removeClicked()
    signal cancelClicked()
    signal okClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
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
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // Scope popup
    Rectangle {
        x: 65
        y: 16
        width: 162
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.scopes[root.scopeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: popupChev
            x: parent.width - 18
            y: 4
            width: 14
            height: 16
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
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
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"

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
                    color: root.dark ? "#424242" : "#e5e5e5"
                }
            }

            Text {
                x: 53
                y: 6.5
                text: "Shared"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 12 })
                color: root.dark ? "#fbfbfb" : "#050505"
                renderType: Text.NativeRendering
            }

            Text {
                x: 108
                y: 6.5
                text: "Name"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 12 })
                color: root.dark ? "#fbfbfb" : "#050505"
                renderType: Text.NativeRendering
            }

            Text {
                x: 271
                y: 6.5
                text: "Location"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 12 })
                color: root.dark ? "#fbfbfb" : "#050505"
                renderType: Text.NativeRendering
            }
        }

        Rectangle {
            x: 1
            y: 28
            width: 478
            height: 1
            color: root.dark ? "#383838" : "#e5e5e5"
        }

        Rectangle {
            x: 1
            y: 29
            width: 478
            height: 0.5
            color: root.dark ? "#2e2e2e" : "#e5e5e5"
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
               ? (root.dark ? "#3e3e3e" : "#d4d4d4")
               : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }

    // Add / Remove segmented smallSquare buttons (exact 36-band macOS 27.3 gradient)
    Rectangle {
        x: 51
        y: 320
        width: 47
        height: 20
        color: root.dark ? "#3b3939" : "#e3e3e3"
        border.width: 1
        border.color: root.dark ? "#5b5959" : "#afafaf"

        Repeater {
            model: root.dark
                ? ["#3b3939","#3b3939","#3b3939","#3c3a3a","#3c3a3a","#3c3a3a","#3c3a3a","#3d3b3b","#3d3b3b","#3d3b3b","#3e3c3c","#3e3c3c","#3e3c3c","#3f3d3d","#3f3d3d","#3f3d3d","#3f3e3e","#3f3e3e","#3f3e3e","#403f3f","#403f3f","#403f3f","#413f3f","#413f3f","#413f3f","#424040","#424040","#424040","#434141","#434141","#434141","#444242","#444242","#444242","#444242","#454343"]
                : ["#e3e3e3","#e4e4e4","#e5e5e5","#e5e5e5","#e6e6e6","#e7e7e7","#e8e8e8","#e9e9e9","#e9e9e9","#eaeaea","#ebebeb","#ececec","#ececec","#ededed","#eeeeee","#eeeeee","#efefef","#f0f0f0","#f0f0f0","#f1f1f1","#f1f1f1","#f2f2f2","#f2f2f2","#f2f2f2","#f3f3f3","#f3f3f3","#f4f4f4","#f4f4f4","#f5f5f5","#f5f5f5","#f5f5f5","#f6f6f6","#f6f6f6","#f6f6f6","#f7f7f7","#f7f7f7"]
            Rectangle {
                required property int index
                required property string modelData
                x: 1; y: 1 + index * 0.5; width: 45; height: 0.5
                color: modelData
            }
        }

        // Middle divider
        Rectangle {
            x: 23
            y: 1
            width: 1
            height: 18
            color: root.dark ? "#848383" : "#afafaf"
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
                color: root.dark ? "#e0e0e0" : "#242424"
            }

            Rectangle {
                x: 10.5
                y: 4
                width: 1
                height: 10
                color: root.dark ? "#e0e0e0" : "#242424"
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
                color: root.dark ? "#e0e0e0" : "#242424"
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
               ? (root.dark ? "#3e3e3e" : "#d4d4d4")
               : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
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
               ? (root.dark ? "#3e3e3e" : "#d4d4d4")
               : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked()
        }
    }
}
