import QtQuick
import Ambrosia

// Wireless Diagnostics Wi-Fi Scanner window, pixel-matched to macOS 27.3 Golden Gate
// Wireless Diagnostics.app WDWiFiScan.nib (1000×292 pt).
Rectangle {
    id: root

    implicitWidth: 1000
    implicitHeight: 292
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    signal scanNowClicked()

    readonly property color tblBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color hdrInk: dark ? "#fafafa" : "#5c5c5c"
    readonly property color hdrLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrSepFull: dark ? "#232323" : "#fcfcfc"
    readonly property color hdrSepTick: dark ? "#494949" : "#e1e1e1"
    readonly property color stripeBg: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color gridEven: dark ? "#404040" : "#e8e8e8"
    readonly property color gridOdd: dark ? "#4a4a4a" : "#dedfdf"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    // Left summary table (20,20 251×209)
    Rectangle {
        x: 20; y: 20; width: 251; height: 209; color: root.boxBorder
        Item {
            x: 1; y: 1; width: 249; height: 207; clip: true
            Rectangle { anchors.fill: parent; color: root.tblBg }
            Repeater {
                model: 4
                Rectangle { x: 0; y: 26 + index * 52; width: parent.width; height: 26; color: root.stripeBg }
            }
        }
    }

    // Right scan results table (280,20 700×209)
    Rectangle {
        x: 280; y: 20; width: 700; height: 209; color: root.boxBorder
        Item {
            x: 1; y: 1; width: 698; height: 207; clip: true
            Rectangle { anchors.fill: parent; color: root.tblBg }

            // Header labels & ticks
            Repeater {
                model: [
                    { x: 10, label: "Network Name" },
                    { x: 274, label: "BSSID" },
                    { x: 397, label: "Security" },
                    { x: 560, label: "Protocol" },
                    { x: 663, label: "RSSI" }
                ]
                Text {
                    x: modelData.x; y: 6; height: 16
                    text: modelData.label; color: root.hdrInk
                    font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                    verticalAlignment: Text.AlignVCenter
                }
            }
            Repeater {
                model: [267, 390, 553, 656]
                Item {
                    Rectangle { x: modelData; y: 0; width: 1; height: 27; color: root.hdrSepFull }
                    Rectangle { x: modelData; y: 5.5; width: 1; height: 16; color: root.hdrSepTick }
                    Rectangle { x: modelData; y: 28; width: 1; height: 179; color: root.gridEven }
                }
            }
            Rectangle { x: 0; y: 27; width: parent.width; height: 1; color: root.hdrLine }
            Rectangle { x: 0; y: 28; width: parent.width; height: 0.5; color: root.dark ? "#323232" : "#e8e8e8" }

            // Alternating stripes with composited vertical gridlines
            Repeater {
                model: 3
                Rectangle {
                    x: 0; y: 54 + index * 52; width: parent.width; height: 26; color: root.stripeBg
                    Repeater {
                        model: [267, 390, 553, 656]
                        Rectangle { x: modelData; y: 0; width: 1; height: 26; color: root.gridOdd }
                    }
                }
            }
        }
    }

    // Scan Now button (895,248 85×24)
    Rectangle {
        x: 895; y: 248; width: 85; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Scan Now"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.scanNowClicked() }
    }
}
