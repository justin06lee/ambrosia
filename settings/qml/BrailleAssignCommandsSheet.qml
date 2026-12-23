// macOS 27.3 VoiceOver Utility ▸ Braille ▸ Assign Commands sheet.
// Pixel-matched against macOS 27.3 Braille-DisplaysTab-win-536x407 (536×407 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 536
    implicitHeight: 407
    width: implicitWidth
    height: implicitHeight

    property var assignments: []
    property int selectedIndex: -1

    signal addRequested()
    signal removeRequested(int index)
    signal resetCommandsRequested()
    signal doneRequested()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color hdrInk: dark ? "#ffffff" : "#272727"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"
    readonly property color hdrLine: dark ? "#383838" : "#e5e5e5"
    readonly property color hdrVLine: dark ? "#464646" : "#e1e1e1"
    readonly property color bodyVLine: dark ? "#434343" : "#dbdcdc"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color pillSep: dark ? "#646363" : "#b4b4b4"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 19
        y: 20
        width: 472
        wrapMode: Text.WordWrap
        text: "Select or add a row and press Command-B. You’ll have five seconds to press the braille keys you want to assign to a VoiceOver command."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        lineHeight: 1.15
    }

    // Striped 2-column command table (x:20 y:60 w:496 h:299)
    Rectangle {
        x: 20
        y: 60
        width: 496
        height: 299
        color: root.rowEven
        border.color: root.tblBorder
        border.width: 1

        // Header bottom divider + Dark 0.5pt shadow
        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.hdrLine
        }

        // Header column divider (rel x = 241, abs 261)
        Rectangle {
            x: 241
            y: 7.5
            width: 1
            height: 14.5
            color: root.hdrVLine
        }

        Text {
            x: 11.5
            y: 8.5
            text: "Braille Display Keys"
            color: root.hdrInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        Text {
            x: 247.5
            y: 8.5
            text: "Command"
            color: root.hdrInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }

        // Body with 20pt alternating stripes + vertical column grid line
        Item {
            x: 1
            y: 29
            width: parent.width - 2
            height: parent.height - 30
            clip: true

            Repeater {
                model: 14
                Rectangle {
                    required property int index
                    x: 0
                    y: index * 20
                    width: parent.width
                    height: 20
                    color: index % 2 === 1 ? root.rowOdd : root.rowEven
                    Rectangle {
                        x: 240
                        y: 0
                        width: 1
                        height: parent.height
                        color: index % 2 === 1
                            ? (root.dark ? "#434343" : "#dbdcdc")
                            : (root.dark ? "#393939" : "#e5e5e5")
                    }
                }
            }

            Rectangle {
                x: 0
                y: 0
                width: parent.width
                height: 0.5
                color: root.dark ? "#2e2e2e" : "#e5e5e5"
            }

            ListView {
                anchors.fill: parent
                model: root.assignments
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 20
                    color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                    Text {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.keys || ""
                        color: index === root.selectedIndex ? "#ffffff" : root.textColor
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                    }
                    Text {
                        x: 246
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.command || ""
                        color: index === root.selectedIndex ? "#ffffff" : root.textColor
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }
    }

    // Segmented + | - pill (x:20 y:367 w:48 h:24)
    Rectangle {
        x: 20
        y: 367
        width: 48
        height: 24
        radius: 6
        color: root.ctrlFill

        Rectangle {
            x: 24
            y: 5
            width: 1
            height: 14
            color: root.pillSep
        }

        Canvas {
            id: segCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = root.btnInk
                // Plus centered at x=12.25, y=11.75 (abs x=27..37.5 y=373.5..384)
                ctx.fillRect(7.0, 11.0, 10.5, 1.5)
                ctx.fillRect(11.5, 6.5, 1.5, 10.5)
                // Minus centered at x=36.25, y=11.75
                ctx.fillRect(31.0, 11.0, 10.5, 1.5)
            }
            Connections {
                target: root
                function onDarkChanged() { segCanvas.requestPaint() }
            }
        }

        MouseArea {
            x: 0; y: 0; width: 24; height: 24
            onClicked: root.addRequested()
        }
        MouseArea {
            x: 24; y: 0; width: 24; height: 24
            onClicked: root.removeRequested(root.selectedIndex)
        }
    }

    // Reset Commands (x:76 y:367 w:130.5 h:24)
    Rectangle {
        x: 76
        y: 367
        width: 130.5
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Reset Commands"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.resetCommandsRequested()
        }
    }

    // Done (x:460 y:367 w:56 h:24)
    Rectangle {
        x: 460
        y: 367
        width: 56
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Done"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.doneRequested()
        }
    }
}
