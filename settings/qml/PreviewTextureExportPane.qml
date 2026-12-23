import QtQuick
import Ambrosia

// Preview 3D Texture Export Options accessory (PVHydraExporterOptionsView-view-330x40, 330x40).
// Pixel-matched against macOS 27.3 Preview.app (PVHydraExporterOptionsView.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 330
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int textureModeIndex: 0

    readonly property var textureOptions: [
        "Uncompressed (Greater Visual Clarity)",
        "Compressed (Smaller File Size)"
    ]

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 8; y: 12
        text: "Textures:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 71.5; y: 8; width: 250; height: 24; radius: 6
        color: root.popFill
        Text {
            x: 12; width: parent.width - 34; anchors.verticalCenter: parent.verticalCenter
            text: root.textureOptions[root.textureModeIndex]
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.popText
            elide: Text.ElideRight
        }
        Canvas {
            id: texChev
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
            onClicked: root.textureModeIndex = (root.textureModeIndex + 1) % root.textureOptions.length
        }
    }
}
