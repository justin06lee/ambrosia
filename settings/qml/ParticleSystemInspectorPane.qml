import QtQuick
import Ambrosia

// Quartz Composer Particle System inspector (QCParticleSystemUI-view-300x413, 300x413pt).
// Measured against macOS 27.3 Golden Gate QuartzComposer QCParticleSystemUI in Dark and Light modes.
Item {
    id: root
    implicitWidth: 300
    implicitHeight: 413
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool interpolateSizeAndColor: false
    property string startUpDelay: ""

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color checkText: dark ? "#e0e0e0" : "#242424"
    readonly property color checkUnchecked: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color checkChecked: dark ? "#4a4848" : "#d3d3d3"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Top grouped card
    Rectangle {
        x: 17
        y: 18
        width: 266
        height: 147
        radius: 10
        color: root.cardFill

        Rectangle {
            x: 13
            y: 10
            width: 14
            height: 14
            radius: 4
            color: root.interpolateSizeAndColor ? root.checkChecked : root.checkUnchecked

            Canvas {
                id: partCheck
                anchors.fill: parent
                visible: root.interpolateSizeAndColor
                property color glyphColor: root.checkGlyph
                onGlyphColorChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = glyphColor;
                    ctx.lineWidth = 1.7;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(3.4, 7.2);
                    ctx.lineTo(5.9, 9.8);
                    ctx.lineTo(10.8, 4.2);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 31
            y: 10
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Interpolate size and color."
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.checkText
        }

        MouseArea {
            x: 13; y: 8; width: 175; height: 18
            onClicked: root.interpolateSizeAndColor = !root.interpolateSizeAndColor
        }

        Text {
            x: 15
            y: 31
            text: "In this mode, each particle is given a target\nsize and a target color. The initial size is\nrandom between the Min Size and Max size\ninputs and the initial Color is set on the\nColor input. Each particle interpolates\nbetween the initial state and target state\nusing the provided curve."
            font.family: Theme.uiFont
            font.pixelSize: 11
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.primaryText
        }
    }

    Text {
        x: 19
        y: 176
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Start Up Delay:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }

    Rectangle {
        x: 107
        y: 172
        width: 42
        height: 21
        radius: 5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.startUpDelay
            onTextChanged: root.startUpDelay = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
            clip: true
        }
    }

    // Bottom info card
    Rectangle {
        x: 17
        y: 204
        width: 266
        height: 188
        radius: 10
        color: root.cardFill

        Text {
            x: 14
            y: 15
            text: "The start up delay defines the duration in\nseconds during which all the particles are\ninitially created when the system starts.\n\nSet the delay to 0 to create an explosive\nstart or to a bigger value to create a\nsmoother start.\n\nSetting this delay to a value smaller than\nparticles lifetime will make the particles flow\nappear discontinuous."
            font.family: Theme.uiFont
            font.pixelSize: 11
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.primaryText
        }
    }
}
