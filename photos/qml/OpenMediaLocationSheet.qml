import QtQuick
import Ambrosia

// Media Open URL Location sheet, pixel-matched to macOS 26
// QuickTime Player.app MGOpenURLPanel.nib (500×101 pt).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 101
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string locationUrl: ""
    property bool canOpen: locationUrl.length > 0

    signal cancelClicked()
    signal openClicked(string url)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color fieldBg: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color pillBg: Theme.dark ? "#2b2b2b" : "#e8e8e8"
    readonly property color pillGlyph: Theme.dark ? "#e2e2e2" : "#1f1f1f"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color disFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disInk: Theme.dark ? "#5f5f5f" : "#a3a3a3"

    Text {
        x: 18; y: 24; width: 99.5; height: 16
        text: "Movie Location:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    // NSComboBox (123.5,20 356.5×24) with 1pt outer bezel & inner chevron pill
    Rectangle {
        x: 122.5; y: 19; width: 358.5; height: 26; radius: 7; color: root.fieldBorder
        Rectangle {
            x: 1; y: 1; width: 356.5; height: 24; radius: 6; color: root.fieldBg
            TextInput {
                x: 6; y: 0; width: parent.width - 36; height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: root.locationUrl; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 13
                onTextEdited: root.locationUrl = text
            }
            Rectangle {
                x: 330; y: 3; width: 23; height: 18; radius: 4; color: root.pillBg
                Canvas {
                    anchors.centerIn: parent; width: 12; height: 12
                    onPaint: {
                        var ctx = getContext("2d"); ctx.reset()
                        ctx.strokeStyle = root.pillGlyph; ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
                        ctx.beginPath(); ctx.moveTo(2.5, 4.2); ctx.lineTo(6, 7.8); ctx.lineTo(9.5, 4.2); ctx.stroke()
                    }
                }
            }
        }
    }

    Rectangle {
        x: 336; y: 57; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 414; y: 57; width: 66; height: 24; radius: 6
        color: root.canOpen ? root.btnFill : root.disFill
        Text { anchors.centerIn: parent; text: "Open"; color: root.canOpen ? root.btnInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { enabled: root.canOpen; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.openClicked(root.locationUrl) }
    }
}
