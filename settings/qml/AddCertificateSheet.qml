import QtQuick
import Ambrosia

// Keychain Add Certificate sheet, pixel-matched to macOS 26
// Keychain Access.app AddCertificatePanel.nib (535×289 pt).
Rectangle {
    id: root

    implicitWidth: 535
    implicitHeight: 289
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string message: ""
    property string keychainName: "Default"

    signal viewCertificatesClicked()
    signal cancelClicked()
    signal addClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

    Text {
        x: 97; y: 20; width: 418; height: 174
        text: root.message
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    Text { x: 275.5; y: 206; width: 60.5; height: 16; text: "Keychain:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 342; y: 202; width: 173; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; y: 0; width: parent.width - 30; height: 24; text: root.keychainName; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = ink; ctx.lineWidth = 1.45; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5); ctx.stroke()
            }
        }
    }

    Rectangle {
        x: 20; y: 245; width: 127; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "View Certificates"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.viewCertificatesClicked() }
    }

    Rectangle {
        x: 343; y: 245; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 435; y: 245; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Add"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addClicked() }
    }
}
