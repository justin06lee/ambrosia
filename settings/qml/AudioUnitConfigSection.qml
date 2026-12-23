import QtQuick
import Ambrosia

// AVB Audio Unit configuration section (AACManagementAudioUnitInfoViewController-view-793x90).
// Measured against macOS 27.3 AVB Audio Configuration AACManagementAudioUnitInfoViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 793
    implicitHeight: 90
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool expanded: true
    property string unitName: ""
    property int sampleRateIndex: 0
    readonly property var sampleRates: ["No Value", "44.1 kHz", "48 kHz", "96 kHz"]
    property string clockDomain: ""
    property bool loadingName: true
    property bool loadingRate: true

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color disabledLabel: dark ? "#d2d2d2" : "#404040"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color popupFill: dark ? "#353333" : "#ebebeb"
    readonly property color popupText: dark ? "#e0e0e0" : "#242424"
    readonly property color chevColor: dark ? "#7d7d7d" : "#969696"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component MiniSpinner: Canvas {
        id: spCan
        width: 16
        height: 16
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            var cx = 8, cy = 8;
            for (var i = 0; i < 8; i++) {
                var ang = i * Math.PI / 4 - Math.PI / 2;
                var alpha = 0.25 + 0.55 * (i / 7.0);
                ctx.strokeStyle = isDark
                    ? "rgba(180,180,180," + alpha.toFixed(2) + ")"
                    : "rgba(90,90,90," + alpha.toFixed(2) + ")";
                ctx.lineWidth = 1.6;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.moveTo(cx + Math.cos(ang) * 3.4, cy + Math.sin(ang) * 3.4);
                ctx.lineTo(cx + Math.cos(ang) * 6.8, cy + Math.sin(ang) * 6.8);
                ctx.stroke();
            }
        }
    }

    // Disclosure header
    Item {
        x: 0
        y: 0
        width: 130
        height: 14

        Canvas {
            id: auChev
            x: 0
            y: 0
            width: 13
            height: 13
            property color strokeColor: root.chevColor
            property bool isOpen: !root.expanded
            onStrokeColorChanged: requestPaint()
            onIsOpenChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = strokeColor;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                if (!isOpen) {
                    ctx.moveTo(5.0, 2.5);
                    ctx.lineTo(8.5, 6.0);
                    ctx.lineTo(5.0, 9.5);
                } else {
                    ctx.moveTo(3.0, 4.5);
                    ctx.lineTo(6.5, 8.0);
                    ctx.lineTo(10.0, 4.5);
                }
                ctx.stroke();
            }
        }

        Text {
            x: 19
            y: 0
            height: 13
            verticalAlignment: Text.AlignVCenter
            text: "Audio Unit:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Bold
            color: root.disabledLabel
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    Item {
        visible: root.expanded
        anchors.fill: parent

        Text {
            x: 19
            y: 24
            width: 242
            height: 14
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: "Audio Unit Name:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.disabledLabel
        }

        Rectangle {
            x: 266
            y: 19
            width: 502
            height: 24
            radius: 6
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: root.unitName
                onTextChanged: root.unitName = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.primaryText
                clip: true
            }
        }

        MiniSpinner {
            x: 775
            y: 19
            visible: root.loadingName
        }

        Text {
            x: 19
            y: 53
            width: 242
            height: 14
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: "Sampling Rate:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.disabledLabel
        }

        Rectangle {
            x: 267
            y: 50
            width: 500
            height: 20
            radius: 5
            color: root.popupFill

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: root.sampleRates[root.sampleRateIndex]
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.popupText
            }

            Canvas {
                id: srChev
                x: parent.width - 15
                anchors.verticalCenter: parent.verticalCenter
                width: 8
                height: 12
                property color strokeColor: root.popupText
                onStrokeColorChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = strokeColor;
                    ctx.lineWidth = 1.25;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(1.5, 4.5);
                    ctx.lineTo(4.0, 2.0);
                    ctx.lineTo(6.5, 4.5);
                    ctx.moveTo(1.5, 7.5);
                    ctx.lineTo(4.0, 10.0);
                    ctx.lineTo(6.5, 7.5);
                    ctx.stroke();
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.sampleRateIndex = (root.sampleRateIndex + 1) % root.sampleRates.length
            }
        }

        MiniSpinner {
            x: 775
            y: 48
            visible: root.loadingRate
        }

        Text {
            x: 19
            y: 76
            width: 242
            height: 14
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: "Clock Domain:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.disabledLabel
        }

        Text {
            x: 267
            y: 76
            width: 500
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: root.clockDomain
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
            elide: Text.ElideRight
        }
    }
}
