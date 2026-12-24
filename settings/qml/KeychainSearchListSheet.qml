import QtQuick
import Ambrosia

// Keychain Search List configuration sheet, pixel-matched to macOS 27.3 Golden Gate
// Keychain Access.app configKeychain.nib (480×360 pt).
Rectangle {
    id: root

    implicitWidth: 480
    implicitHeight: 360
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property string scopeLabel: "User"

    signal helpClicked()
    signal addClicked()
    signal removeClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color hdrLine: dark ? "#383838" : "#e5e5e5"
    readonly property color colSep: dark ? "#424242" : "#e5e5e5"
    readonly property color pmBorder: dark ? "#5b5959" : "#afafaf"

    Text { x: 18; y: 20; width: 39; height: 16; text: "Show:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Rectangle {
        x: 65; y: 16; width: 162; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 11; y: 0; width: parent.width - 30; height: 24; text: root.scopeLabel; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        Canvas {
            id: listChev
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset(); ctx.strokeStyle = ink; ctx.lineWidth = 1.45; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5); ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { listChev.requestPaint() } }
        }
    }

    Rectangle {
        x: 0; y: 58; width: 480; height: 238
        color: root.tableFill
        border.width: 1
        border.color: root.tableBorder

        Rectangle { x: 48; y: 7; width: 1; height: 15.5; color: root.colSep }
        Text { x: 54; y: 7.5; height: 14; text: "Shared"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        Rectangle { x: 103; y: 7; width: 1; height: 15.5; color: root.colSep }
        Text { x: 109; y: 7.5; height: 14; text: "Name"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        Rectangle { x: 266; y: 7; width: 1; height: 15.5; color: root.colSep }
        Text { x: 272; y: 7.5; height: 14; text: "Location"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
        Rectangle { x: 1; y: 28; width: parent.width - 2; height: 1; color: root.hdrLine }
        Rectangle { x: 1; y: 29; width: parent.width - 2; height: 0.5; color: root.dark ? "#2e2e2e" : "#e5e5e5" }
    }

    Rectangle {
        x: 16.5; y: 317.5; width: 24; height: 24; radius: 12; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    // Add / Remove segmented smallSquare buttons (exact 36-band macOS 27.3 gradient)
    Rectangle {
        x: 51; y: 320; width: 47; height: 20
        color: root.dark ? "#3b3939" : "#e3e3e3"
        border.width: 1; border.color: root.pmBorder

        Repeater {
            model: root.dark
                ? ["#3b3939","#3b3939","#3b3939","#3c3a3a","#3c3a3a","#3c3a3a","#3c3a3a","#3d3b3b","#3d3b3b","#3d3b3b","#3e3c3c","#3e3c3c","#3e3c3c","#3f3d3d","#3f3d3d","#3f3d3d","#3f3e3e","#3f3e3e","#3f3e3e","#403f3f","#403f3f","#403f3f","#413f3f","#413f3f","#413f3f","#424040","#424040","#424040","#434141","#434141","#434141","#444242","#444242","#444242","#444242","#454343"]
                : ["#e3e3e3","#e4e4e4","#e5e5e5","#e5e5e5","#e6e6e6","#e7e7e7","#e8e8e8","#e9e9e9","#e9e9e9","#eaeaea","#ebebeb","#ececec","#ececec","#ededed","#eeeeee","#eeeeee","#efefef","#f0f0f0","#f0f0f0","#f1f1f1","#f1f1f1","#f2f2f2","#f2f2f2","#f2f2f2","#f3f3f3","#f3f3f3","#f4f4f4","#f4f4f4","#f5f5f5","#f5f5f5","#f5f5f5","#f6f6f6","#f6f6f6","#f6f6f6","#f7f7f7","#f7f7f7"]
            Rectangle {
                required property int index
                required property string modelData
                x: 1; y: 1 + index * 0.5; width: 45; height: 0.5
                color: modelData
            }
        }
        Rectangle { x: 23; y: 1; width: 1; height: 18; color: root.dark ? "#848383" : "#afafaf" }
        Item {
            x: 1; y: 1; width: 22; height: 18
            Rectangle { x: 6; y: 8.5; width: 10; height: 1; color: root.ctrlInk }
            Rectangle { x: 10.5; y: 4; width: 1; height: 10; color: root.ctrlInk }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addClicked() }
        }
        Item {
            x: 24; y: 1; width: 22; height: 18
            Rectangle { x: 6; y: 8.5; width: 10; height: 1; color: root.ctrlInk }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.removeClicked() }
        }
    }

    Rectangle {
        x: 304; y: 316; width: 72; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 388; y: 316; width: 72; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
