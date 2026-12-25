// macOS 27.3 VoiceOver Utility Commanders NumPad tab pane (Commanders-NumPadTab.nib, 554×380).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 554
    implicitHeight: 380

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool enabledCommander: false
    property var modifierOptions: ["No Modifier", "Command", "Control", "Option", "Shift"]
    property int modifierIndex: 0
    property var bindings: []
    property int selectedIndex: -1
    signal settingsEdited()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    // Enable NumPad Commander
    Item {
        x: 20; y: 20; width: 210; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.enabledCommander
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: enChk
                anchors.fill: parent
                visible: root.enabledCommander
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
            text: "Enable NumPad Commander"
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
                root.enabledCommander = !root.enabledCommander
                root.settingsEdited()
            }
        }
    }

    // Modifier popup
    Rectangle {
        x: 403.5; y: 16; width: 130.5; height: 24; radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Text {
            x: 12; width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.modifierOptions[root.modifierIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e4e4e4" : "#303030"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: modChev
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
                root.modifierIndex = (root.modifierIndex + 1) % root.modifierOptions.length
                root.settingsEdited()
            }
        }
    }

    // Striped 2-column table
    Rectangle {
        x: 20; y: 48; width: 514; height: 280
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3e3e3e" : "#eaeaea"

        Item {
            x: 1; y: 1; width: parent.width - 2; height: 27

            Text {
                x: 10.5; anchors.verticalCenter: parent.verticalCenter
                text: "NumPad Key"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                font.variableAxes: ({ opsz: 11 })
                color: root.dark ? "#e4e4e4" : "#303030"
                renderType: Text.NativeRendering
            }

            Rectangle {
                x: 97; y: 3; width: 1; height: 21
                color: root.dark ? "#494949" : "#e1e1e1"
            }

            Text {
                x: 103.5; anchors.verticalCenter: parent.verticalCenter
                text: "Command"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                font.variableAxes: ({ opsz: 11 })
                color: root.dark ? "#e4e4e4" : "#303030"
                renderType: Text.NativeRendering
            }
        }

        Rectangle {
            x: 1; y: 28; width: parent.width - 2; height: 1
            color: root.dark ? "#393939" : "#e5e5e5"
        }

        Item {
            x: 1; y: 29; width: parent.width - 2; height: parent.height - 30
            clip: true

            Column {
                anchors.left: parent.left
                anchors.right: parent.right
                Repeater {
                    model: 13
                    Rectangle {
                        required property int index
                        width: parent.width
                        height: 20
                        color: root.selectedIndex === index
                            ? Theme.accent.bg
                            : (index % 2 === 1
                                ? (root.dark ? "#2d2d2d" : "#f4f5f5")
                                : (root.dark ? "#1e1e1e" : "#ffffff"))

                        Rectangle {
                            visible: index === 0
                            x: 0; y: 0; width: parent.width; height: 0.5
                            color: root.dark ? "#323232" : "#e8e8e8"
                        }

                        Rectangle {
                            x: 97; y: 0; width: 1; height: parent.height
                            color: index % 2 === 1
                                ? (root.dark ? "#4a4a4a" : "#dedfdf")
                                : (root.dark ? "#404040" : "#e8e8e8")
                        }

                        Text {
                            visible: index < root.bindings.length
                            x: 10.5; width: 84; anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: index < root.bindings.length ? (root.bindings[index].key || "") : ""
                            font.family: Theme.uiFont; font.pixelSize: 12
                            font.variableAxes: ({ opsz: 12 })
                            color: root.selectedIndex === index ? "#ffffff" : (root.dark ? "#e4e4e4" : "#303030")
                            renderType: Text.NativeRendering
                        }

                        Text {
                            visible: index < root.bindings.length
                            x: 103.5; width: parent.width - 112; anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: index < root.bindings.length ? (root.bindings[index].command || "") : ""
                            font.family: Theme.uiFont; font.pixelSize: 12
                            font.variableAxes: ({ opsz: 12 })
                            color: root.selectedIndex === index ? "#ffffff" : (root.dark ? "#e4e4e4" : "#303030")
                            renderType: Text.NativeRendering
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
}
