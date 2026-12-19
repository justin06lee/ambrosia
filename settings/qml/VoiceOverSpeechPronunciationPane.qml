// macOS 26 VoiceOver Utility Speech Pronunciation table tab pane (Speech-PronunciationTab-Pronunciation_t0i0-552x370).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 552
    implicitHeight: 370

    property bool isDark: Theme.dark
    property var rules: []
    property int selectedIndex: -1
    signal addClicked()
    signal removeClicked()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    // Striped 4-column table
    Rectangle {
        x: 20; y: 20; width: 512; height: 298
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3e3e3e" : "#eaeaea"

        Item {
            x: 1; y: 1; width: parent.width - 2; height: 27

            Text {
                x: 10; anchors.verticalCenter: parent.verticalCenter
                text: "Text"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                color: root.isDark ? "#e3e3e3" : "#262626"
                renderType: Text.QtRendering
            }
            Rectangle { x: 126; y: 5; width: 1; height: 17; color: root.isDark ? "#474747" : "#d0d0d0" }

            Text {
                x: 132; anchors.verticalCenter: parent.verticalCenter
                text: "Substitution"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                color: root.isDark ? "#e3e3e3" : "#262626"
                renderType: Text.QtRendering
            }
            Rectangle { x: 285; y: 5; width: 1; height: 17; color: root.isDark ? "#474747" : "#d0d0d0" }

            Text {
                x: 291; anchors.verticalCenter: parent.verticalCenter
                text: "Application"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                color: root.isDark ? "#e3e3e3" : "#262626"
                renderType: Text.QtRendering
            }
            Rectangle { x: 419; y: 5; width: 1; height: 17; color: root.isDark ? "#474747" : "#d0d0d0" }

            Text {
                x: 425.5; anchors.verticalCenter: parent.verticalCenter
                text: "Ignore Case"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                color: root.isDark ? "#e3e3e3" : "#262626"
                renderType: Text.QtRendering
            }
        }

        Rectangle {
            x: 1; y: 28; width: parent.width - 2; height: 1
            color: root.isDark ? "#393939" : "#e5e5e5"
        }

        Item {
            x: 1; y: 29; width: parent.width - 2; height: parent.height - 30
            clip: true

            Column {
                anchors.left: parent.left
                anchors.right: parent.right
                Repeater {
                    model: 15
                    Rectangle {
                        required property int index
                        width: parent.width
                        height: 19
                        color: root.selectedIndex === index
                            ? Theme.accent
                            : (index % 2 === 1
                                ? (root.isDark ? "#2d2d2d" : "#f4f5f5")
                                : (root.isDark ? "#1e1e1e" : "#ffffff"))

                        Rectangle {
                            visible: index === 0 && root.isDark
                            x: 0; y: 0; width: parent.width; height: 0.5
                            color: "#343434"
                        }

                        Rectangle { x: 126; y: 0; width: 1; height: parent.height; color: index % 2 === 1 ? (root.isDark ? "#4e4e4e" : "#dfe0e0") : (root.isDark ? "#424242" : "#eaeaea") }
                        Rectangle { x: 285; y: 0; width: 1; height: parent.height; color: index % 2 === 1 ? (root.isDark ? "#4e4e4e" : "#dfe0e0") : (root.isDark ? "#424242" : "#eaeaea") }
                        Rectangle { x: 419; y: 0; width: 1; height: parent.height; color: index % 2 === 1 ? (root.isDark ? "#4e4e4e" : "#dfe0e0") : (root.isDark ? "#424242" : "#eaeaea") }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: if (index < root.rules.length) root.selectedIndex = index
                        }
                    }
                }
            }
        }
    }

    // Bottom + | - segmented control
    Rectangle {
        x: 20; y: 326; width: 48; height: 24; radius: 6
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
