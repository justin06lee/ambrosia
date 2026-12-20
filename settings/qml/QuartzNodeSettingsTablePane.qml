// Quartz Node Settings Table Pane (macOS 27.3 GFSettingsView-view-300x100)
// 300x100 pt Setting | Value bordered alternating-row inspector table.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 100
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var rows: []

    readonly property color borderColor: dark ? "#3a3a3a" : "#e9e9e9"
    readonly property color evenBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color oddBg: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color hdrSepColor: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrTrackColor: dark ? "#242424" : "#e9e9e9"
    readonly property color hdrNotchCapColor: dark ? "#424242" : "#d4d4d4"
    readonly property color hdrNotchColor: dark ? "#494949" : "#cecece"
    readonly property color colEvenColor: dark ? "#404040" : "#e9e9e9"
    readonly property color colOddColor: dark ? "#4b4b4b" : "#dedfdf"
    readonly property color hdrTextColor: dark ? "#e5e5e5" : "#262626"

    readonly property var dividerXs: [58, 111, 124, 137, 150, 167]

    // Outer 1pt border frame
    Rectangle {
        anchors.fill: parent
        color: root.borderColor
    }

    // Inner table area (x=1..299, y=1..99)
    Item {
        x: 1; y: 1; width: 298; height: 98
        clip: true

        // Header fill (y=0..27 -> global 1..28)
        Rectangle {
            x: 0; y: 0; width: parent.width; height: 27
            color: root.evenBg
        }

        // Header bottom separator (global y=28, h=1)
        Rectangle {
            x: 0; y: 27; width: parent.width; height: 1
            color: root.hdrSepColor
        }

        // Subtle 0.5pt dark shadow directly beneath header separator (global y=29..29.5)
        Rectangle {
            visible: root.dark
            x: 0; y: 28; width: parent.width; height: 0.5
            color: "#323232"
        }

        // Alternating body row bands
        // Row 0: global y=29.5..45 (or 29..45 in Light)
        Rectangle {
            x: 0
            y: root.dark ? 28.5 : 28
            width: parent.width
            height: root.dark ? 15.5 : 16
            color: root.evenBg
        }
        // Row 1: global y=45..61
        Rectangle {
            x: 0; y: 44; width: parent.width; height: 16
            color: root.oddBg
        }
        // Row 2: global y=61..77
        Rectangle {
            x: 0; y: 60; width: parent.width; height: 16
            color: root.evenBg
        }
        // Row 3: global y=77..93
        Rectangle {
            x: 0; y: 76; width: parent.width; height: 16
            color: root.oddBg
        }
        // Row 4: global y=93..99
        Rectangle {
            x: 0; y: 92; width: parent.width; height: 6
            color: root.evenBg
        }

        // Vertical column dividers across header & body rows
        Repeater {
            model: root.dividerXs
            Item {
                required property int modelData
                x: modelData - 1; y: 0; width: 1; height: 98

                // Header track (global y=1..28)
                Rectangle {
                    x: 0; y: 0; width: 1; height: 27
                    color: root.hdrTrackColor
                }
                // Header notch top cap (global y=7..7.5)
                Rectangle {
                    x: 0; y: 6; width: 1; height: 0.5
                    color: root.hdrNotchCapColor
                }
                // Header notch core (global y=7.5..22.5)
                Rectangle {
                    x: 0; y: 6.5; width: 1; height: 15
                    color: root.hdrNotchColor
                }
                // Header notch bottom cap (global y=22.5..23)
                Rectangle {
                    x: 0; y: 21.5; width: 1; height: 0.5
                    color: root.hdrNotchCapColor
                }
                // Junction at header separator (global y=28..29)
                Rectangle {
                    x: 0; y: 27; width: 1; height: 1
                    color: root.dark ? "#414141" : "#cecece"
                }
                // Dark shadow junction (global y=29..29.5)
                Rectangle {
                    visible: root.dark
                    x: 0; y: 28; width: 1; height: 0.5
                    color: "#4f4f4f"
                }
                // Body Row 0 divider
                Rectangle {
                    x: 0
                    y: root.dark ? 28.5 : 28
                    width: 1
                    height: root.dark ? 15.5 : 16
                    color: root.colEvenColor
                }
                // Body Row 1 divider
                Rectangle {
                    x: 0; y: 44; width: 1; height: 16
                    color: root.colOddColor
                }
                // Body Row 2 divider
                Rectangle {
                    x: 0; y: 60; width: 1; height: 16
                    color: root.colEvenColor
                }
                // Body Row 3 divider
                Rectangle {
                    x: 0; y: 76; width: 1; height: 16
                    color: root.colOddColor
                }
                // Body Row 4 divider
                Rectangle {
                    x: 0; y: 92; width: 1; height: 6
                    color: root.colEvenColor
                }
            }
        }

        // Column header titles
        Text {
            x: 10
            y: 8
            text: "Setting"
            color: root.hdrTextColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }

        Text {
            x: 62.5
            y: 8
            text: "Value"
            color: root.hdrTextColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
    }
}
