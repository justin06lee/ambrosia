// macOS 27.3 VoiceOver Utility Verbosity Braille table tab pane (Verbosity-BrailleTab.nib, 552×370).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 552
    implicitHeight: 370

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var verbosityOptions: ["Low", "Medium", "High"]
    property int verbosityIndex: 0
    property bool expanded: true
    property var controls: []
    property int selectedIndex: -1
    signal settingsEdited()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 60; y: 25; width: 222.5
        horizontalAlignment: Text.AlignRight
        text: "Default Braille Verbosity:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 291; y: 21; width: 96; height: 24; radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Text {
            x: 12; width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.verbosityOptions[root.verbosityIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e4e4e4" : "#303030"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: vbChev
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
                root.verbosityIndex = (root.verbosityIndex + 1) % root.verbosityOptions.length
                root.settingsEdited()
            }
        }
    }

    // Disclosure button
    Rectangle {
        x: 395; y: 21; width: 24; height: 24; radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Canvas {
            id: discBtn
            anchors.fill: parent
            property bool darkMode: root.dark
            property bool open: root.expanded
            onDarkModeChanged: requestPaint()
            onOpenChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (open) {
                    ctx.moveTo(7.2, 14.5); ctx.lineTo(12.0, 9.5); ctx.lineTo(16.8, 14.5)
                } else {
                    ctx.moveTo(7.2, 9.5); ctx.lineTo(12.0, 14.5); ctx.lineTo(16.8, 9.5)
                }
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expanded = !root.expanded
        }
    }

    // Striped 3-column table
    Rectangle {
        x: 20; y: 60; width: 512; height: 265
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3e3e3e" : "#eaeaea"

        Item {
            x: 1; y: 1; width: parent.width - 2; height: 27

            Text {
                x: 10.5; anchors.verticalCenter: parent.verticalCenter
                text: "Control"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                font.variableAxes: ({ opsz: 11 })
                color: root.dark ? "#e4e4e4" : "#303030"
                renderType: Text.NativeRendering
            }
            Rectangle { x: 145; y: 3; width: 1; height: 21; color: root.dark ? "#494949" : "#e1e1e1" }

            Text {
                x: 151; anchors.verticalCenter: parent.verticalCenter
                text: "Verbosity"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                font.variableAxes: ({ opsz: 11 })
                color: root.dark ? "#e4e4e4" : "#303030"
                renderType: Text.NativeRendering
            }
            Rectangle { x: 226; y: 3; width: 1; height: 21; color: root.dark ? "#494949" : "#e1e1e1" }

            Text {
                x: 232.5; anchors.verticalCenter: parent.verticalCenter
                text: "Description"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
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
                        height: 19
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

                        Rectangle { x: 145; y: 0; width: 1; height: parent.height; color: index % 2 === 1 ? (root.dark ? "#4a4a4a" : "#dedfdf") : (root.dark ? "#404040" : "#e8e8e8") }
                        Rectangle { x: 226; y: 0; width: 1; height: parent.height; color: index % 2 === 1 ? (root.dark ? "#4a4a4a" : "#dedfdf") : (root.dark ? "#404040" : "#e8e8e8") }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: if (index < root.controls.length) root.selectedIndex = index
                        }
                    }
                }
            }
        }
    }
}
