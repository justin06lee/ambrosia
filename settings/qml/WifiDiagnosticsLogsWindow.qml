import QtQuick
import Ambrosia

// Wireless Diagnostics Background Logging window, pixel-matched to macOS 27.3 Golden Gate
// Wireless Diagnostics.app WDLogs.nib (445×210 pt).
Rectangle {
    id: root

    implicitWidth: 445
    implicitHeight: 210
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool wifiLogging: true
    property bool eapolLogging: true

    signal refreshClicked()
    signal collectLogsClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color bodyInk: dark ? "#e0e0e0" : "#242424"
    readonly property color boxFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cbOn: dark ? "#484646" : "#d5d5d5"
    readonly property color cbOff: dark ? "#3e3c3c" : "#e1e1e1"
    readonly property color cbMark: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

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
                    id: wifiChkCanvas
                    anchors.fill: parent; visible: root.wifiLogging
                    property color ink: root.cbMark
                    onInkChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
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
                    id: eapolChkCanvas
                    anchors.fill: parent; visible: root.eapolLogging
                    property color ink: root.cbMark
                    onInkChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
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
