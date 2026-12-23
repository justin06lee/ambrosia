import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 ConfigurationProfilesUI.framework ADxE_ICloudPromotion.nib (480x371).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "<DO_NOT_LOCALIZE Title>"
    property string messageText: "<DO_NOT_LOCALIZE Message>"
    property var cards: [
        { title: "<DO_NOT_LOCALIZE_Title>", message: "<DO_NOT_LOCALIZE_Message>" },
        { title: "<DO_NOT_LOCALIZE_Title>", message: "<DO_NOT_LOCALIZE_Message>" },
        { title: "<DO_NOT_LOCALIZE_Title>", message: "<DO_NOT_LOCALIZE_Message>" }
    ]

    implicitWidth: 480
    implicitHeight: 371

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color topCloudStroke: dark ? "#0091ff" : "#0088ff"
    readonly property color cardCloudFill: dark ? "#3cd3fe" : "#02c0e8"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Original Ambrosia header outline cloud emblem (212, 15.5, 56x40)
    Canvas {
        id: topCloud
        x: 212; y: 15.5; width: 56; height: 40
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.strokeStyle = root.topCloudStroke;
            ctx.lineWidth = 2.6;
            ctx.lineJoin = "round";
            ctx.lineCap = "round";
            ctx.beginPath();
            ctx.moveTo(14.5, 35.5);
            ctx.lineTo(41.5, 35.5);
            ctx.bezierCurveTo(49.0, 35.5, 52.0, 29.8, 50.8, 24.4);
            ctx.bezierCurveTo(49.8, 19.8, 45.8, 17.4, 42.4, 17.5);
            ctx.bezierCurveTo(42.2, 9.6, 36.2, 4.5, 29.2, 4.5);
            ctx.bezierCurveTo(22.6, 4.5, 17.4, 9.2, 16.4, 15.6);
            ctx.bezierCurveTo(10.0, 15.8, 5.2, 20.5, 5.2, 26.2);
            ctx.bezierCurveTo(5.2, 31.6, 9.4, 35.5, 14.5, 35.5);
            ctx.closePath();
            ctx.stroke();
        }
        Connections { target: root; function onDarkChanged() { topCloud.requestPaint(); } }
    }

    Text {
        x: 20; y: 60; width: 440; height: 21
        text: root.titleText
        font.family: Theme.uiFont; font.pixelSize: 17
        color: root.ink
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20; y: 88.5; width: 440; height: 16
        text: root.messageText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ink
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // 3 stacked rounded feature cards
    Repeater {
        model: root.cards
        delegate: Rectangle {
            required property int index
            required property var modelData
            x: 20; y: 112.5 + index * 82; width: 440; height: 74; radius: 10
            color: root.cardFill

            // Original Ambrosia filled cloud emblem
            Canvas {
                id: cardCloud
                x: 20; y: 17; width: 48; height: 38
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.fillStyle = root.cardCloudFill;
                    ctx.beginPath();
                    ctx.moveTo(11.5, 34.5);
                    ctx.lineTo(36.5, 34.5);
                    ctx.bezierCurveTo(43.2, 34.5, 46.2, 29.2, 45.0, 24.0);
                    ctx.bezierCurveTo(44.0, 19.6, 40.4, 17.5, 37.2, 17.6);
                    ctx.bezierCurveTo(37.0, 10.2, 31.4, 5.2, 25.0, 5.2);
                    ctx.bezierCurveTo(19.0, 5.2, 14.2, 9.6, 13.3, 15.6);
                    ctx.bezierCurveTo(7.4, 15.8, 3.0, 20.2, 3.0, 25.6);
                    ctx.bezierCurveTo(3.0, 30.8, 6.8, 34.5, 11.5, 34.5);
                    ctx.closePath();
                    ctx.fill();
                }
                Connections { target: root; function onDarkChanged() { cardCloud.requestPaint(); } }
            }

            Text {
                x: 88; y: 20; width: 332; height: 16
                text: modelData.title
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
                color: root.ink
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            Text {
                x: 88; y: 40; width: 332; height: 14
                text: modelData.message
                font.family: Theme.uiFont; font.pixelSize: 11
                color: root.ink
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
        }
    }
}
