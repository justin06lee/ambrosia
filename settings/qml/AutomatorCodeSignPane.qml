import QtQuick
import Ambrosia

// Automator Export Code Sign accessory (AMDocumentExportAccessoryView-view-300x61, 300x64).
// Pixel-matched against macOS 27 Automator.app (AMDocumentExportAccessoryView.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string selectedIdentity: ""
    property var identities: [""]

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 18; y: 24; width: 68.5
        horizontalAlignment: Text.AlignRight
        text: "Code Sign:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 94.5; y: 20; width: 185.5; height: 24; radius: 6
        color: root.popFill
        Text {
            x: 12; width: parent.width - 30; anchors.verticalCenter: parent.verticalCenter
            text: root.selectedIdentity
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.popText
            elide: Text.ElideRight
        }
        Canvas {
            id: csChev
            x: parent.width - 19; y: 5; width: 12; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popText.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8); ctx.stroke();
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (root.identities.length > 0) {
                    var idx = root.identities.indexOf(root.selectedIdentity);
                    root.selectedIdentity = root.identities[(idx + 1) % root.identities.length];
                }
            }
        }
    }
}
