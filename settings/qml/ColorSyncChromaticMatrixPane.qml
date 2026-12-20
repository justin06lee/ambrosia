// ColorSyncChromaticMatrixPane.qml — ColorSync chromatic adaptation 3x3 matrix tag view
// Nib: ColorSync Utility.app/ChadTag-view-556x196 (556x196)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 556
    implicitHeight: 196
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var matrixValues: [
        "0.000000", "0.000000", "0.000000",
        "0.000000", "0.000000", "0.000000",
        "0.000000", "0.000000", "0.000000"
    ]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color labelText: dark ? "#e5e5e5" : "#262626"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Left vector (Xpcs, Ypcs, Zpcs)
    Repeater {
        model: [
            { txt: "Xpcs", y: 58 },
            { txt: "Ypcs", y: 88 },
            { txt: "Zpcs", y: 118 }
        ]
        delegate: Text {
            required property var modelData
            x: 50.5; y: modelData.y; width: 38; height: 16
            horizontalAlignment: Text.AlignHCenter
            text: modelData.txt
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
    }

    // Equals sign
    Text {
        x: 104.5; y: 90; width: 22; height: 16
        horizontalAlignment: Text.AlignHCenter
        text: "="
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }

    // 3x3 chromatic adaptation matrix
    Repeater {
        model: 9
        delegate: Text {
            required property int index
            readonly property int row: Math.floor(index / 3)
            readonly property int col: index % 3
            x: col === 0 ? 156 : (col === 1 ? 255 : 354)
            y: row === 0 ? 58 : (row === 1 ? 88 : 118)
            width: 98; height: 16
            horizontalAlignment: Text.AlignHCenter
            text: root.matrixValues[index]
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
    }

    // Right vector (Xsrc, Ysrc, Zsrc)
    Repeater {
        model: [
            { txt: "Xsrc", y: 58 },
            { txt: "Ysrc", y: 88 },
            { txt: "Zsrc", y: 118 }
        ]
        delegate: Text {
            required property var modelData
            x: 467.5; y: modelData.y; width: 38; height: 16
            horizontalAlignment: Text.AlignHCenter
            text: modelData.txt
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
    }
}
