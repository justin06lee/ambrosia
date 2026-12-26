import QtQuick
import Ambrosia

// Mail Assistant wizard window frame (800x600 pt, measured offscreen from
// macOS 27.3 Mail.app AssistantWindow.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property string backLabel: "Go Back"
    property string cancelLabel: "Cancel"
    property string continueLabel: "Continue"
    property bool showBack: true
    property string heading: ""
    property string bodyText: ""

    signal backRequested()
    signal cancelled()
    signal continued()

    implicitWidth: 800
    implicitHeight: 600

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e5e5e5" : "#262626"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#444343" : "#dcdcdc"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // Rounded folder icon (x=160, y=64, 76x76)
        Canvas {
            x: 160; y: 64
            width: 76; height: 76
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                // Folder back tab
                ctx.fillStyle = "#48b6ee";
                ctx.beginPath();
                ctx.roundedRect(3, 10, 70, 56, 6, 6);
                ctx.fill();
                // Front folder body
                var g = ctx.createLinearGradient(0, 18, 0, 66);
                g.addColorStop(0.0, "#63cbff");
                g.addColorStop(1.0, "#41b2ee");
                ctx.fillStyle = g;
                ctx.beginPath();
                ctx.roundedRect(3, 18, 70, 48, 6, 6);
                ctx.fill();
            }
        }

        // Step content slot (x=168, y=176, 464x344)
        Item {
            x: 168; y: 176
            width: 464; height: 344
            Text {
                visible: root.heading.length > 0
                text: root.heading
                textFormat: Text.PlainText
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 15
                font.weight: Font.Bold
                font.variableAxes: ({ opsz: 15 })
                renderType: Text.NativeRendering
            }
            Text {
                visible: root.bodyText.length > 0
                y: 26
                width: parent.width
                wrapMode: Text.WordWrap
                text: root.bodyText
                textFormat: Text.PlainText
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
        }

        // Go Back pill (20, 552, 128x28, r=14)
        Rectangle {
            visible: root.showBack
            x: 20; y: 552
            width: 128; height: 28
            radius: 14
            color: backMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: root.backLabel
                textFormat: Text.PlainText
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: backMa
                anchors.fill: parent
                onClicked: root.backRequested()
            }
        }

        // Cancel pill (512, 552, 128x28, r=14)
        Rectangle {
            x: 512; y: 552
            width: 128; height: 28
            radius: 14
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: root.cancelLabel
                textFormat: Text.PlainText
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: cancelMa
                anchors.fill: parent
                onClicked: root.cancelled()
            }
        }

        // Continue pill (652, 552, 128x28, r=14)
        Rectangle {
            x: 652; y: 552
            width: 128; height: 28
            radius: 14
            color: contMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: root.continueLabel
                textFormat: Text.PlainText
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: contMa
                anchors.fill: parent
                onClicked: root.continued()
            }
        }
    }
}
