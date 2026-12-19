// macOS 26 VoiceOver Utility Commanders Keyboard tab pane (Commanders-KeyboardTab-Keyboard_t0i0-546x376).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 546
    implicitHeight: 376

    property bool isDark: Theme.dark
    property bool enabledCommander: false
    property var modifierOptions: ["Right Option Key", "Left Option Key", "Both Option Keys"]
    property int modifierIndex: 0
    property var bindings: []
    property int selectedIndex: -1
    signal addClicked()
    signal removeClicked()
    signal settingsEdited()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    // Enable Keyboard Commander checkbox
    Item {
        x: 20; y: 15; width: 215; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.enabledCommander
                ? (root.isDark ? "#484848" : "#e2e2e2")
                : (root.isDark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: enChk
                anchors.fill: parent
                visible: root.enabledCommander
                property bool darkMode: root.isDark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.isDark ? "#efefef" : "#222222"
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
            text: "Enable Keyboard Commander"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e3e3e3" : "#262626"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.enabledCommander = !root.enabledCommander
                root.settingsEdited()
            }
        }
    }

    // Use: popup
    Text {
        x: 310; y: 15.5; width: 56.5
        horizontalAlignment: Text.AlignRight
        text: "Use:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 373.5; y: 11; width: 152.5; height: 24; radius: 6
        color: root.isDark ? "#363636" : "#efefef"

        Text {
            x: 12; width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.modifierOptions[root.modifierIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e3e3e3" : "#262626"
            renderType: Text.QtRendering
        }

        Canvas {
            id: modChev
            x: parent.width - 19; y: 4; width: 13; height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e0e0e0" : "#262626"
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
                root.modifierIndex = (root.modifierIndex + 1) % root.modifierOptions.length
                root.settingsEdited()
            }
        }
    }

    // Striped 2-column table
    Rectangle {
        id: tableBox
        x: 20; y: 43; width: 506; height: 258
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3e3e3e" : "#eaeaea"

        // Header
        Item {
            x: 1; y: 1; width: parent.width - 2; height: 27

            Text {
                x: 10.5; anchors.verticalCenter: parent.verticalCenter
                text: "Keyboard Key"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.isDark ? "#e3e3e3" : "#262626"
                renderType: Text.QtRendering
            }

            Rectangle {
                x: 112; y: 5; width: 1; height: 17
                color: root.isDark ? "#474747" : "#e2e2e2"
            }

            Text {
                x: 118.5; anchors.verticalCenter: parent.verticalCenter
                text: "Command"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.isDark ? "#e3e3e3" : "#262626"
                renderType: Text.QtRendering
            }
        }

        Rectangle {
            x: 1; y: 28; width: parent.width - 2; height: 1
            color: root.isDark ? "#393939" : "#e5e5e5"
        }

        Rectangle {
            x: 1; y: 29; width: parent.width - 2; height: 0.5
            color: root.isDark ? "#343434" : "#eaeaea"
        }

        Item {
            x: 1; y: 29; width: parent.width - 2; height: parent.height - 30
            clip: true

            Column {
                anchors.left: parent.left
                anchors.right: parent.right
                Repeater {
                    model: 12
                    Rectangle {
                        required property int index
                        width: parent.width
                        height: 20
                        color: root.selectedIndex === index
                            ? Theme.accent
                            : (index % 2 === 1
                                ? (root.isDark ? "#2d2d2d" : "#f4f5f5")
                                : (root.isDark ? "#1e1e1e" : "#ffffff"))

                        Rectangle {
                            visible: index === 0
                            x: 0; y: 0; width: parent.width; height: 0.5
                            color: root.isDark ? "#343434" : "#eaeaea"
                        }

                        Rectangle {
                            x: 112; y: 0; width: 1; height: parent.height
                            color: index % 2 === 1
                                ? (root.isDark ? "#4e4e4e" : "#dfe0e0")
                                : (root.isDark ? "#424242" : "#eaeaea")
                        }

                        Text {
                            visible: index < root.bindings.length
                            x: 10.5; width: 98; anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: index < root.bindings.length ? (root.bindings[index].key || "") : ""
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: root.selectedIndex === index ? "#ffffff" : (root.isDark ? "#e3e3e3" : "#262626")
                            renderType: Text.QtRendering
                        }

                        Text {
                            visible: index < root.bindings.length
                            x: 118.5; width: parent.width - 126; anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: index < root.bindings.length ? (root.bindings[index].command || "") : ""
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: root.selectedIndex === index ? "#ffffff" : (root.isDark ? "#e3e3e3" : "#262626")
                            renderType: Text.QtRendering
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: if (index < root.bindings.length) root.selectedIndex = index
                        }
                    }
                }
            }
        }
    }

    // Bottom + | - segmented control
    Rectangle {
        x: 20; y: 309; width: 48; height: 24; radius: 6
        color: root.isDark ? "#363636" : "#efefef"

        Rectangle {
            x: 23.5; y: 5; width: 1; height: 14
            color: root.isDark ? "#595959" : "#d0d0d0"
        }

        Canvas {
            id: pmCanvas
            anchors.fill: parent
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e3e3e3" : "#262626"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(7.5, 12.0); ctx.lineTo(16.5, 12.0)
                ctx.moveTo(12.0, 7.5); ctx.lineTo(12.0, 16.5)
                ctx.moveTo(31.5, 12.0); ctx.lineTo(40.5, 12.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: function(e) {
                if (e.x < 24) root.addClicked()
                else root.removeClicked()
            }
        }
    }
}
