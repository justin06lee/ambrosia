import QtQuick
import Ambrosia

// System Certificate Trust sheet, pixel-matched to macOS 27.3
// SecurityInterface.framework CertTrustPanel.nib (587×440 pt).
Rectangle {
    id: root

    implicitWidth: 587
    implicitHeight: 440
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool alwaysTrust: false

    signal helpClicked()
    signal toggleCertificateClicked()
    signal cancelClicked()
    signal continueClicked()

    readonly property color labelInk: dark ? "#dedddd" : "#272727"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    // Always trust small checkbox (16,128 550×14)
    Item {
        x: 16; y: 128; width: 220; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.alwaysTrust ? root.chkOn : root.chkOff
            Canvas {
                visible: root.alwaysTrust; anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = root.chkGlyph; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.4, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.0); ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            text: "Always trust these certificates"; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.alwaysTrust = !root.alwaysTrust }
    }

    // Certificate chain list (16,150 550×98)
    Rectangle {
        x: 16; y: 150; width: 550; height: 98
        color: root.tableBg; border.width: 1; border.color: root.tableBorder
    }

    // Certificate details view (16,257 550×131)
    Rectangle {
        x: 16; y: 257; width: 550; height: 131
        color: root.tableBg; border.width: 1; border.color: root.tableBorder
    }

    // Footer buttons
    Rectangle {
        x: 18; y: 401; width: 24; height: 24; radius: 12; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
    Rectangle {
        x: 94; y: 401; width: 119; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Hide Certificate"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.toggleCertificateClicked() }
    }
    Rectangle {
        x: 409.5; y: 401; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 487.5; y: 401; width: 78.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Continue"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueClicked() }
    }
}
