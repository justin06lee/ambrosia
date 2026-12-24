import QtQuick
import Ambrosia

// Core Image Filter Browser pane, pixel-matched to macOS 27.3
// ImageKit.framework FilterBrowserIKUISizeRegular.nib (526×402 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 526
    implicitHeight: 402
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string searchText: ""
    property bool previewEnabled: true

    signal addClicked()
    signal removeClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color browserBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color sqBorder: dark ? "#5b5959" : "#b4b4b4"
    readonly property color sqTop: dark ? "#454343" : "#fafafa"
    readonly property color sqBot: dark ? "#3f3d3d" : "#f5f5f5"
    readonly property color sqGlyph: dark ? "#e5e5e5" : "#262626"
    readonly property color cbFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color cbOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color cbMark: dark ? "#e5e5e5" : "#262626"
    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color phInk: dark ? "#adadad" : "#898989"

    // Capsule Search field (20,15 335×24) with 1pt outer bezel
    Rectangle {
        x: 19; y: 14; width: 337; height: 26; radius: 13
        color: root.fieldBorder
        Rectangle {
            x: 1; y: 1; width: 335; height: 24; radius: 12
            color: root.fieldBg
            // Magnifying glass
            Canvas {
                x: 6; y: 4.5; width: 15; height: 15
                property color ink: root.phInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"
                    ctx.beginPath(); ctx.arc(6.5, 6.5, 4.5, 0, Math.PI * 2); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(9.8, 9.8); ctx.lineTo(13.2, 13.2); ctx.stroke()
                }
            }
            Text {
                x: 24; anchors.verticalCenter: parent.verticalCenter
                text: root.searchText.length > 0 ? root.searchText : "Search"
                color: root.searchText.length > 0 ? root.labelInk : root.phInk
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            }
        }
    }

    // Filter category/item browser area (20,47 335×294)
    Rectangle {
        x: 20; y: 47; width: 335; height: 294
        color: root.browserBg
    }

    // Small-square + / - buttons (20,364 22×18 and 42,364 22×18)
    Rectangle {
        x: 20; y: 364; width: 22; height: 18
        border.width: 1; border.color: root.sqBorder
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.sqTop }
            GradientStop { position: 0.17; color: root.sqTop }
            GradientStop { position: 0.83; color: root.sqBot }
            GradientStop { position: 1.0; color: root.sqBot }
        }
        Rectangle { anchors.centerIn: parent; width: 9; height: 1.5; color: root.sqGlyph }
        Rectangle { anchors.centerIn: parent; width: 1.5; height: 9; color: root.sqGlyph }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addClicked() }
    }
    Rectangle {
        x: 42; y: 364; width: 22; height: 18
        border.width: 1; border.color: root.sqBorder
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.sqTop }
            GradientStop { position: 0.17; color: root.sqTop }
            GradientStop { position: 0.83; color: root.sqBot }
            GradientStop { position: 1.0; color: root.sqBot }
        }
        Rectangle { anchors.centerIn: parent; width: 9; height: 1.5; color: root.sqGlyph }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.removeClicked() }
    }

    // Preview checkbox (72,365 70×16)
    Item {
        x: 72; y: 365; width: 70; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.previewEnabled ? root.cbFill : root.cbOffFill
            Canvas {
                anchors.fill: parent; visible: root.previewEnabled
                property color ink: root.cbMark
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.2, 8.2); ctx.lineTo(6.8, 11.0); ctx.lineTo(11.8, 4.8); ctx.stroke()
                }
            }
        }
        Text {
            x: 22; anchors.verticalCenter: parent.verticalCenter
            text: "Preview"; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.previewEnabled = !root.previewEnabled }
    }

    // Cancel (362,361 66×24) & OK (440,361 66×24)
    Rectangle {
        x: 362; y: 361; width: 66; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 440; y: 361; width: 66; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
