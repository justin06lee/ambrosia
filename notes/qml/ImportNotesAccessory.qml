import QtQuick
import Ambrosia

// Import Notes file-dialog accessory, pixel-matched to macOS 27.3 Notes'
// ICMImportNotesAccessoryView.nib (730×38 pt).
Rectangle {
    id: accessory

    property bool activeControls: true
    property bool matchNib: false
    property bool preserveFolders: true

    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color accentBlue: Theme.dark ? "#0d7eff" : "#0078fb"
    readonly property color checkOnFill: activeControls
        ? accentBlue
        : (Theme.dark ? "#3e3e3e" : "#cbcbcb")
    readonly property color checkOffFill: Theme.dark ? "#403f3f" : "#ebebeb"
    readonly property color checkGlyph: activeControls
        ? "#ffffff"
        : (Theme.dark ? "#dfdfdf" : "#212121")
    readonly property color labelInk: Theme.dark ? "#e5e5e5" : "#303030"

    width: 730
    height: 38
    color: ground

    Item {
        x: 12
        y: 11
        width: 240
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: accessory.preserveFolders ? accessory.checkOnFill : accessory.checkOffFill

            Canvas {
                anchors.fill: parent
                visible: accessory.preserveFolders
                property bool dark: Theme.dark
                property bool act: accessory.activeControls
                onDarkChanged: requestPaint()
                onActChanged: requestPaint()
                onVisibleChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = accessory.checkGlyph;
                    c.lineWidth = 1.7;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(4.0, 8.3);
                    c.lineTo(6.8, 11.2);
                    c.lineTo(12.0, 4.8);
                    c.stroke();
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: "Preserve folder structure on import"
            color: accessory.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: accessory.preserveFolders = !accessory.preserveFolders
        }
    }
}
