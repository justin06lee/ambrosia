import QtQuick
import Ambrosia

// Import Notes file-dialog accessory, pixel-matched to macOS 27.3 Notes'
// ICMImportNotesAccessoryView.nib (730×40 pt).
Rectangle {
    id: accessory

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool preserveFolders: true

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color accentBlue: Theme.accentName === "blue" ? (dark ? "#0d7eff" : "#0078fb") : Theme.accent.bg
    readonly property color checkOnFill: activeControls
        ? accentBlue
        : (dark ? "#434141" : "#dbdbdb")
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkGlyph: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"

    implicitWidth: 730
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight
    color: ground

    Item {
        x: 12
        y: 12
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
                property bool isDark: accessory.dark
                property bool act: accessory.activeControls
                onIsDarkChanged: requestPaint()
                onActChanged: requestPaint()
                onVisibleChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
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
