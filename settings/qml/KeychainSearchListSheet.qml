import QtQuick
import Ambrosia

// Keychain Search List configuration sheet, pixel-matched to macOS 26
// Keychain Access.app configKeychain.nib (480×360 pt).
Rectangle {
    id: root

    implicitWidth: 480
    implicitHeight: 360
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string scopeLabel: "User"

    signal helpClicked()
    signal addClicked()
    signal removeClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color tableFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color hdrLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color colSep: Theme.dark ? "#424242" : "#e5e5e5"
    readonly property color pmFill: Theme.dark ? "#383838" : "#ebebeb"
    readonly property color pmBorder: Theme.dark ? "#565656" : "#afafaf"

    Text { x: 18; y: 20; width: 39; height: 16; text: "Show:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 65; y: 16; width: 162; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; y: 0; width: parent.width - 30; height: 24; text: root.scopeLabel; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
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
        x: 0; y: 58; width: 480; height: 238
        color: root.tableFill
        border.width: 1
        border.color: root.tableBorder

        Rectangle { x: 48; y: 6; width: 1; height: 16; color: root.colSep }
        Text { x: 54; y: 8; height: 14; text: "Shared"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
        Rectangle { x: 103; y: 6; width: 1; height: 16; color: root.colSep }
        Text { x: 109; y: 8; height: 14; text: "Name"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
        Rectangle { x: 266; y: 6; width: 1; height: 16; color: root.colSep }
        Text { x: 272; y: 8; height: 14; text: "Location"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
        Rectangle { x: 1; y: 28; width: parent.width - 2; height: 1; color: root.hdrLine }
        Rectangle { visible: Theme.dark; x: 1; y: 29; width: parent.width - 2; height: 0.5; color: "#2e2e2e" }
    }

    Rectangle {
        x: 18; y: 319; width: 21; height: 21; radius: 10.5; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 51; y: 320; width: 24; height: 20
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.dark ? "#363636" : "#e3e3e3" }
            GradientStop { position: 1.0; color: Theme.dark ? "#404040" : "#f7f7f7" }
        }
        border.width: 1; border.color: root.pmBorder
        Canvas {
            anchors.fill: parent
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = ink; ctx.lineWidth = 1.4
                ctx.beginPath(); ctx.moveTo(12, 5.5); ctx.lineTo(12, 14.5); ctx.moveTo(7.5, 10); ctx.lineTo(16.5, 10); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addClicked() }
    }
    Rectangle {
        x: 74; y: 320; width: 24; height: 20
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.dark ? "#363636" : "#e3e3e3" }
            GradientStop { position: 1.0; color: Theme.dark ? "#404040" : "#f7f7f7" }
        }
        border.width: 1; border.color: root.pmBorder
        Canvas {
            anchors.fill: parent
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = ink; ctx.lineWidth = 1.4
                ctx.beginPath(); ctx.moveTo(7.5, 10); ctx.lineTo(16.5, 10); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.removeClicked() }
    }

    Rectangle {
        x: 304; y: 316; width: 72; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 388; y: 316; width: 72; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
