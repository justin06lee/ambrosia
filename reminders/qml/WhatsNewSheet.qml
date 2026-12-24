import QtQuick
import Ambrosia

// Reminders "What's New in Reminders" splash sheet, pixel-matched to macOS 27.3's
// TTRMWhatsNewViewController.storyboardc (768×712 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string heading: "What’s New in Reminders"
    property string buttonLabel: "Continue"
    property var features: [
        { title: "first titleLabel", body: "first bodyLabel" },
        { title: "second titleLabel", body: "second bodyLabel" },
        { title: "third titleLabel", body: "third bodyLabel" },
        { title: "fourth titleLabel", body: "fourth bodyLabel" }
    ]

    signal continued()

    implicitWidth: 768
    implicitHeight: 712
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color inkSecondary: dark ? "#dadada" : "#515151"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 0
        y: 104.5
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: root.heading
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 48
        font.weight: Font.Bold
        font.letterSpacing: Theme.trackingFor(48)
        font.variableAxes: ({ opsz: 48 })
        renderType: Text.NativeRendering
    }

    Repeater {
        model: root.features
        Item {
            x: 186.5
            y: 196.5 + index * 92
            width: 395
            height: 60

            Canvas {
                x: 22
                y: 21
                width: 17
                height: 17
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.fillStyle = root.dark ? "#0091ff" : "#0088ff";
                    ctx.beginPath();
                    ctx.moveTo(8.5, 0.5);
                    ctx.lineTo(16.5, 8.5);
                    ctx.lineTo(8.5, 16.5);
                    ctx.lineTo(0.5, 8.5);
                    ctx.closePath();
                    ctx.fill();
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint(); }
                }
            }

            Text {
                x: 90
                y: 10
                width: 305
                text: modelData.title
                color: root.inkPrimary
                font.family: Theme.uiFont
                font.pixelSize: 16
                font.weight: Font.Bold
                font.variableAxes: ({ opsz: 16 })
                renderType: Text.NativeRendering
            }

            Text {
                x: 90
                y: 34
                width: 305
                text: modelData.body
                color: root.inkSecondary
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
        }
    }

    Rectangle {
        x: 284
        y: 579.5
        width: 200
        height: 28
        radius: 14
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.buttonLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.continued()
        }
    }
}
