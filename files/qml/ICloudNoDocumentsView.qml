import QtQuick
import Ambrosia

// iCloud Drive empty-folder view, pixel-matched to macOS 26 Finder's
// ICloudNoDocumentsView.nib (431×297 pt).
Rectangle {
    id: view

    property bool matchNib: false
    property string appTitle: "^0"
    signal learnMoreClicked()

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color bodyInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color linkInk: Theme.dark ? "#3b9eff" : "#0068da"

    width: 431
    height: 297
    color: ground

    // Folder icon (centered, 96×96 at y=62.5)
    Canvas {
        x: Math.round((parent.width - 96) / 2) - 12
        y: 62.5
        width: 96
        height: 96
        property bool dark: Theme.dark
        onDarkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.clearRect(0, 0, width, height);
            // Back tab
            c.fillStyle = "#48b6ee";
            c.beginPath();
            c.roundedRect(6, 14, 34, 16, 4);
            c.fill();
            c.beginPath();
            c.roundedRect(6, 20, 84, 58, 6);
            c.fill();
            // Front body gradient
            const g = c.createLinearGradient(0, 26, 0, 82);
            g.addColorStop(0, "#68caf8");
            g.addColorStop(1, "#3baae6");
            c.fillStyle = g;
            c.beginPath();
            c.roundedRect(6, 26, 84, 56, 6);
            c.fill();
        }
    }

    // 28pt heading "iCloud for ..." (y=164.5, h=33)
    Text {
        x: 9
        y: 164.5
        width: 389
        height: 33
        text: "iCloud for " + view.appTitle
        color: view.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 28
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // 15pt body text (y=204.5, w=389, h=38)
    Text {
        x: 9
        y: 204.5
        width: 389
        text: "You can move your existing documents to iCloud by dragging them here from the Finder or other apps."
        color: view.bodyInk
        font.family: Theme.uiFont
        font.pixelSize: 15
        lineHeight: 19
        lineHeightMode: Text.FixedHeight
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
    }

    // 13pt blue link "Learn More About iCloud" (y=259.5, h=16)
    Text {
        x: 126
        y: 259.5
        width: 155
        height: 16
        text: "Learn More About iCloud"
        color: view.linkInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: view.learnMoreClicked()
        }
    }
}
