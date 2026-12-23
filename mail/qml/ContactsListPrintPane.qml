import QtQuick
import Ambrosia

// Contacts List Printing options pane, pixel-matched to macOS 27.3
// Contacts.app's ABListPrinting.nib (381×336 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string paperSize: "Do not localize"
    property var paperSizes: ["US Letter", "A4", "Legal"]
    property int orientation: 0 // 0=Portrait, 1=Landscape
    property string fontSize: "Regular"
    property var fontSizes: ["Regular", "Large"]

    implicitWidth: 381
    implicitHeight: 336
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color labelInk: dark ? "#fbfbfb" : "#242424"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color listFill: matchNib ? "#ffffff" : (dark ? "#1e1e1e" : "#ffffff")
    readonly property color listBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tileSelFill: dark ? "#878686" : "#cdcdcd"
    readonly property color tileSelBdr: dark ? "#878686" : "#afafaf"
    readonly property color tileOffFill: dark ? "#3f3e3e" : "#eeeeee"
    readonly property color tileOffBdr: dark ? "#5b5959" : "#afafaf"

    // "Paper Size:" (65.5, 7, 75.5×16)
    Text {
        x: 65.5; y: 7; width: 75.5; height: 16
        text: "Paper Size:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Paper Size popup (149, 3, 224×24, r=7)
    Rectangle {
        x: 149; y: 3; width: 224; height: 24; radius: 7
        color: psMa.pressed ? root.ctrlPressed : root.ctrlFill
        Text {
            x: 12; y: 0; width: parent.width - 34; height: parent.height
            text: root.paperSize
            color: root.ctrlInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }
        Canvas {
            x: parent.width - 20; y: 6; width: 12; height: 12
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.strokeStyle = ink; c.lineWidth = 1.35; c.lineCap = "round"; c.lineJoin = "round";
                c.beginPath();
                c.moveTo(3.2, 4.5); c.lineTo(6.0, 1.8); c.lineTo(8.8, 4.5);
                c.moveTo(3.2, 7.5); c.lineTo(6.0, 10.2); c.lineTo(8.8, 7.5);
                c.stroke();
            }
        }
        MouseArea {
            id: psMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: {
                const i = root.paperSizes.indexOf(root.paperSize);
                root.paperSize = root.paperSizes[(i + 1) % root.paperSizes.length];
            }
        }
    }

    // "Orientation:" (65.5, 45, 75.5×16)
    Text {
        x: 65.5; y: 45; width: 75.5; height: 16
        text: "Orientation:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Orientation matrix tiles (149, 35, 33×36 & 218, 35, 33×36)
    Repeater {
        model: [149, 218]
        Rectangle {
            id: tile
            readonly property bool sel: root.orientation === index
            x: modelData; y: 35; width: 33; height: 36
            color: (tile.sel && root.dark) ? "#878686" : "transparent"
            border.width: 1
            border.color: tile.sel ? root.tileSelBdr : root.tileOffBdr

            Canvas {
                anchors.fill: parent
                anchors.margins: 1
                visible: !(tile.sel && root.dark)
                property bool dark: root.dark
                property bool sel: tile.sel
                onDarkChanged: requestPaint()
                onSelChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    const g = c.createLinearGradient(0, 0, 0, height);
                    if (sel) {
                        g.addColorStop(0, "#c6c6c6");
                        g.addColorStop(1, "#d9d9d9");
                    } else if (dark) {
                        g.addColorStop(0, "#3b3939");
                        g.addColorStop(1, "#444242");
                    } else {
                        g.addColorStop(0, "#e6e6e6");
                        g.addColorStop(1, "#f6f6f6");
                    }
                    c.fillStyle = g;
                    c.fillRect(0, 0, width, height);
                }
            }

            MouseArea {
                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onClicked: root.orientation = index
            }
        }
    }

    // "Attributes:" (65.5, 84, 75.5×16)
    Text {
        x: 65.5; y: 84; width: 75.5; height: 16
        text: "Attributes:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Attributes checklist well (149, 82, 224×189)
    Rectangle {
        x: 149; y: 82; width: 224; height: 189
        color: root.listFill
        border.width: 1
        border.color: root.listBorder
    }

    // "Font Size:" (65.5, 284, 75.5×16)
    Text {
        x: 65.5; y: 284; width: 75.5; height: 16
        text: "Font Size:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Font Size popup (149, 280, 224×24, r=7)
    Rectangle {
        x: 149; y: 280; width: 224; height: 24; radius: 7
        color: fsMa.pressed ? root.ctrlPressed : root.ctrlFill
        Text {
            x: 12; y: 0; width: parent.width - 34; height: parent.height
            text: root.fontSize
            color: root.ctrlInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }
        Canvas {
            x: parent.width - 20; y: 6; width: 12; height: 12
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.strokeStyle = ink; c.lineWidth = 1.35; c.lineCap = "round"; c.lineJoin = "round";
                c.beginPath();
                c.moveTo(3.2, 4.5); c.lineTo(6.0, 1.8); c.lineTo(8.8, 4.5);
                c.moveTo(3.2, 7.5); c.lineTo(6.0, 10.2); c.lineTo(8.8, 7.5);
                c.stroke();
            }
        }
        MouseArea {
            id: fsMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: {
                const i = root.fontSizes.indexOf(root.fontSize);
                root.fontSize = root.fontSizes[(i + 1) % root.fontSizes.length];
            }
        }
    }
}
