import QtQuick
import Ambrosia

// Media Open URL Location sheet, pixel-matched to macOS 27.3
// QuickTime Player.app MGOpenURLPanel.nib (500×101 pt).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 101
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool matchNib: false
    property string locationUrl: ""
    property string placeholder: "https://"
    property bool canOpen: locationUrl.length > 0

    signal cancelClicked()
    signal openClicked(string url)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color placeholderInk: dark ? "#adadad" : "#898989"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color pillBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color pillGlyph: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disInk: dark ? "#6d6d6d" : "#c3c3c3"

    Text {
        x: 16; y: 24.5; width: 99.5; height: 16
        text: "Movie Location:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    // NSComboBox (123.5,20 356.5×24) with 1pt outer bezel & inner chevron pill
    Rectangle {
        x: 122.5; y: 19; width: 358.5; height: 26; radius: 7; color: root.fieldBorder
        Rectangle {
            x: 1; y: 1; width: 356.5; height: 24; radius: 6; color: root.fieldBg
            Text {
                x: 6; y: 0; width: parent.width - 36; height: parent.height
                verticalAlignment: Text.AlignVCenter
                visible: !root.matchNib && root.locationUrl.length === 0
                text: root.placeholder; color: root.placeholderInk
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            TextInput {
                x: 6; y: 0; width: parent.width - 36; height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: root.locationUrl; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                onTextEdited: root.locationUrl = text
            }
            Rectangle {
                x: 330; y: 3; width: 23; height: 18; radius: 4; color: root.pillBg
                Canvas {
                    anchors.centerIn: parent; width: 12; height: 12
                    property color ink: root.pillGlyph
                    onInkChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                        ctx.strokeStyle = ink; ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
                        ctx.beginPath(); ctx.moveTo(2.5, 4.2); ctx.lineTo(6, 7.8); ctx.lineTo(9.5, 4.2); ctx.stroke()
                    }
                }
            }
        }
    }

    Rectangle {
        x: 336; y: 57; width: 66; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 414; y: 57; width: 66; height: 24; radius: 7
        color: root.canOpen ? root.btnFill : root.disFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Open"; color: root.canOpen ? root.btnInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { enabled: root.canOpen; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.openClicked(root.locationUrl) }
    }
}
