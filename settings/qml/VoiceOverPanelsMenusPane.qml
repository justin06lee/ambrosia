// macOS 27.3 VoiceOver Utility Visuals Panels and Menus tab pane (Visuals-PanelsAndMenusTab.nib, 546×370).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 546
    implicitHeight: 370

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool showCaptionPanel: true
    property var braillePanelOptions: ["Off", "On", "Automatic"]
    property int braillePanelIndex: 0
    property real fontScale: 0.143
    signal settingsEdited()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    // Show caption panel
    Item {
        x: 203; y: 91.5; width: 150; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.showCaptionPanel
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#393838" : "#e6e6e6")

            Canvas {
                id: capChk
                anchors.fill: parent
                visible: root.showCaptionPanel
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Show caption panel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e3e3e3" : "#343434"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.showCaptionPanel = !root.showCaptionPanel
                root.settingsEdited()
            }
        }
    }

    // Show Braille Panel popup
    Text {
        x: 20; y: 157.5; width: 251.5
        horizontalAlignment: Text.AlignRight
        text: "Show Braille Panel:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 280; y: 153.5; width: 109; height: 24; radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Text {
            x: 12; width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.braillePanelOptions[root.braillePanelIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e4e4e4" : "#303030"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: brChev
            x: parent.width - 19; y: 4; width: 13; height: 16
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
                ctx.moveTo(3.5, 6.0); ctx.lineTo(6.5, 3.0); ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0); ctx.lineTo(6.5, 13.0); ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.braillePanelIndex = (root.braillePanelIndex + 1) % root.braillePanelOptions.length
                root.settingsEdited()
            }
        }
    }

    // Font Size for Panels and Menus slider
    Text {
        x: 20; y: 221.5; width: 237.5
        horizontalAlignment: Text.AlignRight
        text: "Font Size for Panels and Menus:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Item {
        id: fontSlider
        x: 266; y: 220.5; width: 216; height: 19

        Rectangle {
            x: 0; y: 5; width: parent.width; height: 6; radius: 3
            color: root.dark ? "#3d3d3d" : "#ebebeb"

            Rectangle {
                x: 0; y: 0
                width: Math.max(6, Math.min(parent.width, (parent.width - 20) * root.fontScale + 10))
                height: 6; radius: 3
                color: root.dark ? "#5d5d5d" : "#d0d0d0"
            }
        }

        Repeater {
            model: 15
            Rectangle {
                required property int index
                x: 9.2 + index * (196.0 / 14.0)
                y: 13.5
                width: 1.5; height: 1.5; radius: 0.75
                color: root.dark ? "#5a5959" : "#bdbdbd"
            }
        }

        Rectangle {
            x: (parent.width - 20) * root.fontScale
            y: 0; width: 20; height: 16; radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#e6e6e6"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updatePos(mx) {
                root.fontScale = Math.max(0, Math.min(1, (mx - 10) / (fontSlider.width - 20)))
                root.settingsEdited()
            }
            onPressed: function(e) { updatePos(e.x) }
            onPositionChanged: function(e) { if (pressed) updatePos(e.x) }
        }
    }

    Text {
        x: 266; y: 245
        text: "Small"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 431; y: 245; width: 51
        horizontalAlignment: Text.AlignRight
        text: "Large"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
}
