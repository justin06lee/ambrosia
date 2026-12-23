import QtQuick
import Ambrosia

// Automator Open Document Type accessory (AMDocumentOpenAccessoryView.nib, 283x64).
// Pixel-matched against macOS 27.3 Golden Gate Automator.app in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 283
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string selectedType: ""
    property var documentTypes: [""]

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"
    readonly property color chevInk: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 90; y: 24; width: 35.5
        horizontalAlignment: Text.AlignRight
        text: "Type:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelText
    }

    Rectangle {
        x: 133.5; y: 20; width: 57.5; height: 24; radius: 6
        color: root.popFill
        Text {
            x: 10; width: parent.width - 26; anchors.verticalCenter: parent.verticalCenter
            text: root.selectedType
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.popText
            elide: Text.ElideRight
        }
        Canvas {
            id: tpChev
            x: parent.width - 19; y: 5; width: 12; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.chevInk.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8); ctx.stroke();
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (root.documentTypes.length > 0) {
                    var idx = root.documentTypes.indexOf(root.selectedType);
                    root.selectedType = root.documentTypes[(idx + 1) % root.documentTypes.length];
                }
            }
        }
    }
}
