import QtQuick
import Ambrosia

// Photos "What's New in Photos" splash sheet, pixel-matched to macOS 27.3's
// IPXWhatsNewViewController.nib (650×516 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string heading: "What’s New in Photos"
    property string buttonLabel: "Get Started"
    property var features: [
        { title: "Bullet 1", body: "Bullet 1" },
        { title: "Bullet 2", body: "Bullet 2" },
        { title: "Bullet 3", body: "Bullet 3" },
        { title: "Bullet 4", body: "Bullet 4" },
        { title: "Bullet 5", body: "Bullet 5" }
    ]

    signal getStarted()

    implicitWidth: 650
    implicitHeight: 516
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color inkSecondary: dark ? "#d8d8d8" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    Text {
        x: 0
        y: 63
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: root.heading
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 34
        font.weight: Font.Bold
        renderType: Text.NativeRendering
    }

    Repeater {
        model: root.features
        Item {
            x: 157
            y: 151 + index * 60
            width: 336
            height: 40

            Rectangle {
                x: 16
                y: 13
                width: 13
                height: 13
                radius: 6.5
                color: "transparent"
                border.width: 1
                border.color: Theme.accent.bg
            }

            Text {
                x: 56
                y: 0
                width: 280
                text: modelData.title
                color: root.inkPrimary
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Bold
                renderType: Text.NativeRendering
            }

            Text {
                x: 56
                y: 16
                width: 280
                text: modelData.body
                color: root.inkSecondary
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
            }
        }
    }

    Rectangle {
        x: 236
        y: 461
        width: 178
        height: 28
        radius: 14
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.buttonLabel
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.getStarted()
        }
    }
}
