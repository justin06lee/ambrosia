import QtQuick
import Ambrosia

// Wireless Diagnostics Wi-Fi Scanner window, pixel-matched to macOS 26
// Wireless Diagnostics.app WDWiFiScan.nib (1000×292 pt).
Rectangle {
    id: root

    implicitWidth: 1000
    implicitHeight: 292
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal scanNowClicked()

    readonly property color tblBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color hdrInk: Theme.dark ? "#ffffff" : "#5c5c5c"
    readonly property color hdrLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color hdrSepFull: Theme.dark ? "#222222" : "#e5e5e5"
    readonly property color hdrSepTick: Theme.dark ? "#464646" : "#cbcbcb"
    readonly property color stripeBg: Theme.dark ? "#292929" : "#f4f5f5"
    readonly property color gridEven: Theme.dark ? "#393939" : "#e5e5e5"
    readonly property color gridOdd: Theme.dark ? "#434343" : "#dbdcdc"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"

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
            Rectangle { visible: Theme.dark; x: 0; y: 28; width: parent.width; height: 0.5; color: "#2e2e2e" }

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
