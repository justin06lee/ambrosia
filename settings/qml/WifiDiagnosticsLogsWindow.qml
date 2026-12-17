import QtQuick
import Ambrosia

// Wireless Diagnostics Background Logging window, pixel-matched to macOS 26
// Wireless Diagnostics.app WDLogs.nib (445×210 pt).
Rectangle {
    id: root

    implicitWidth: 445
    implicitHeight: 210
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool wifiLogging: true
    property bool eapolLogging: true

    signal refreshClicked()
    signal collectLogsClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color bodyInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color boxFill: Theme.dark ? "#252525" : "#eeeeee"
    readonly property color cbOn: Theme.dark ? "#434343" : "#cdcdcd"
    readonly property color cbOff: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbMark: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"

    Text {
        x: 18; y: 20; width: 394; height: 32
        text: "Enable or disable background logging for the following system components. You may need to reboot for changes to take effect."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        wrapMode: Text.WordWrap
    }

    // Wi-Fi logging card (20,72 405×36)
    Rectangle {
        x: 20; y: 72; width: 405; height: 36; radius: 10; color: root.boxFill
        Item {
            x: 34; y: 10; width: 90; height: 16
            Rectangle {
                x: 0; y: 0; width: 16; height: 16; radius: 4.5
                color: root.wifiLogging ? root.cbOn : root.cbOff
                Canvas {
                    anchors.fill: parent; visible: root.wifiLogging
                    onPaint: {
                        var ctx = getContext("2d"); ctx.reset()
                        ctx.strokeStyle = root.cbMark; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                        ctx.beginPath(); ctx.moveTo(4.2, 8.2); ctx.lineTo(6.8, 11.0); ctx.lineTo(11.8, 4.8); ctx.stroke()
                    }
                }
            }
            Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: "Wi-Fi"; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.wifiLogging = !root.wifiLogging }
        }
    }

    // EAPOL logging card (20,110 405×36)
    Rectangle {
        x: 20; y: 110; width: 405; height: 36; radius: 10; color: root.boxFill
        Item {
            x: 34; y: 10; width: 90; height: 16
            Rectangle {
                x: 0; y: 0; width: 16; height: 16; radius: 4.5
                color: root.eapolLogging ? root.cbOn : root.cbOff
                Canvas {
                    anchors.fill: parent; visible: root.eapolLogging
                    onPaint: {
                        var ctx = getContext("2d"); ctx.reset()
                        ctx.strokeStyle = root.cbMark; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                        ctx.beginPath(); ctx.moveTo(4.2, 8.2); ctx.lineTo(6.8, 11.0); ctx.lineTo(11.8, 4.8); ctx.stroke()
                    }
                }
            }
            Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: "EAPOL"; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.eapolLogging = !root.eapolLogging }
        }
    }

    Rectangle {
        x: 20; y: 166; width: 71; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Refresh"; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.refreshClicked() }
    }
    Rectangle {
        x: 325.5; y: 166; width: 99.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Collect Logs"; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.collectLogsClicked() }
    }
}
