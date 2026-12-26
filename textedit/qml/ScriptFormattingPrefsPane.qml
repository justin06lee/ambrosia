import QtQuick
import Ambrosia

// Script Editor Formatting Preferences pane, pixel-matched to macOS 27.3
// Script Editor.app SEFormattingPreferences.nib (457×530 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 457
    implicitHeight: 530
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string language: ""
    property bool canRevert: false
    property bool canApply: false

    signal useDefaultsClicked()
    signal revertClicked()
    signal applyClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerLine: dark ? "#383838" : "#e5e5e5"
    readonly property color headerSubLine: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color headerSep: dark ? "#424242" : "#e5e5e5"

    Text { x: 20; y: 24; width: 65; height: 16; text: "Language:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
    Rectangle {
        x: 91.5; y: 20; width: 57.5; height: 24; radius: 7; color: root.ctrlFill
        Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: root.language; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            property color ink: root.labelInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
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
            Text { x: 10; y: 0; height: 27; text: "Category"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
            Rectangle { x: 165; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 171; y: 0; height: 27; text: "Font"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
            Rectangle { x: 307; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 313; y: 0; width: 21; height: 27; text: "Size"; elide: Text.ElideRight; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
            Rectangle { x: 340; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 346; y: 0; height: 27; text: "Color"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
            Rectangle { x: 397; y: 6; width: 1; height: 15; color: root.headerSep }
        }
        Rectangle { x: 1; y: 28; width: 415; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 415; height: 0.5; color: root.headerSubLine }
    }

    Rectangle {
        x: 20; y: 486; width: 101.5; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Use Defaults"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.useDefaultsClicked() }
    }

    Rectangle {
        x: 298; y: 486; width: 63.5; height: 24; radius: 7; color: root.canRevert ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Revert"; color: root.canRevert ? root.ctrlInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { anchors.fill: parent; enabled: root.canRevert; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.revertClicked() }
    }

    Rectangle {
        x: 373.5; y: 486; width: 63.5; height: 24; radius: 7; color: root.canApply ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Apply"; color: root.canApply ? root.ctrlInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { anchors.fill: parent; enabled: root.canApply; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.applyClicked() }
    }
}
