import QtQuick
import Ambrosia

// Script Editor Formatting Preferences pane, pixel-matched to macOS 26
// Script Editor.app SEFormattingPreferences.nib (457×530 pt).
Rectangle {
    id: root

    implicitWidth: 457
    implicitHeight: 530
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string language: ""
    property bool canRevert: false
    property bool canApply: false

    signal useDefaultsClicked()
    signal revertClicked()
    signal applyClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color disFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disInk: Theme.dark ? "#767676" : "#9c9c9c"
    readonly property color tableBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color headerLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color headerSep: Theme.dark ? "#424242" : "#e5e5e5"

    Text { x: 20; y: 24; width: 65; height: 16; text: "Language:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 91.5; y: 20; width: 57.5; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: root.language; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = Theme.dark ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    // Syntax style table (20,64 417×402)
    Rectangle {
        x: 20; y: 64; width: 417; height: 402
        color: root.tableBg; border.width: 1; border.color: root.tableBorder; clip: true

        Rectangle {
            x: 1; y: 1; width: 415; height: 27; color: root.tableBg
            Text { x: 10; y: 0; height: 27; text: "Category"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 182; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 188; y: 0; height: 27; text: "Font"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 324; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 330; y: 0; width: 22; height: 27; text: "Size"; elide: Text.ElideRight; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 357; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 363; y: 0; height: 27; text: "Color"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        }
        Rectangle { x: 1; y: 28; width: 415; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 415; height: 0.5; color: "#2e2e2e"; visible: Theme.dark }
    }

    Rectangle {
        x: 20; y: 486; width: 101.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Use Defaults"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.useDefaultsClicked() }
    }

    Rectangle {
        x: 298; y: 486; width: 63.5; height: 24; radius: 6; color: root.canRevert ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; text: "Revert"; color: root.canRevert ? root.ctrlInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; enabled: root.canRevert; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.revertClicked() }
    }

    Rectangle {
        x: 373.5; y: 486; width: 63.5; height: 24; radius: 6; color: root.canApply ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; text: "Apply"; color: root.canApply ? root.ctrlInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; enabled: root.canApply; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.applyClicked() }
    }
}
