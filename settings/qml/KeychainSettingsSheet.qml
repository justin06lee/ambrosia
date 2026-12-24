import QtQuick
import Ambrosia

// Keychain Settings Sheet (SecurityInterface.framework/KeychainSettingsPanel.nib, 458x201).
// Pixel-matched against macOS 27.3 Golden Gate SecurityInterface.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 458
    implicitHeight: 201
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string titleText: ""
    property bool lockAfterInactivity: false
    property string inactivityMinutes: ""
    property bool lockWhenSleeping: false
    property bool syncEnabled: false
    property string syncLabel: "<set programatically>"
    property string extraActionLabel: " "

    signal extraActionClicked()
    signal cancelClicked()
    signal saveClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dk ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"
    readonly property color chkOff: dk ? "#393838" : "#e6e6e6"
    readonly property color chkOn: "#017aff"
    readonly property color chkTick: "#ffffff"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color ctrlDisabled: dk ? "#2d2b2b" : "#f5f5f5"
    readonly property color stepperRule: dk ? "#484646" : "#d5d5d5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 64x64 sky-blue folder emblem (20, 20)
    Canvas {
        x: 20
        y: 20
        width: 64
        height: 64
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);

            var backGrad = ctx.createLinearGradient(0, 8, 0, 28);
            backGrad.addColorStop(0, "#6cc8f6");
            backGrad.addColorStop(1, "#4aaee6");
            ctx.fillStyle = backGrad;
            ctx.beginPath();
            ctx.moveTo(5.5, 14);
            ctx.quadraticCurveTo(5.5, 8.5, 11, 8.5);
            ctx.lineTo(22, 8.5);
            ctx.quadraticCurveTo(25.5, 8.5, 28, 12);
            ctx.lineTo(30, 14);
            ctx.lineTo(55.5, 14);
            ctx.quadraticCurveTo(59.5, 14, 59.5, 18);
            ctx.lineTo(59.5, 29);
            ctx.lineTo(5.5, 29);
            ctx.closePath();
            ctx.fill();

            var bodyGrad = ctx.createLinearGradient(0, 17.5, 0, 55.5);
            bodyGrad.addColorStop(0, "#7dd4ff");
            bodyGrad.addColorStop(0.55, "#59bef2");
            bodyGrad.addColorStop(1, "#44a6df");
            ctx.fillStyle = bodyGrad;
            ctx.beginPath();
            ctx.roundedRect(4.5, 17.5, 55, 38, 5.5, 5.5);
            ctx.fill();

            ctx.strokeStyle = "rgba(255, 255, 255, 0.36)";
            ctx.lineWidth = 0.9;
            ctx.beginPath();
            ctx.moveTo(10, 18);
            ctx.lineTo(54, 18);
            ctx.stroke();
        }
    }

    // Optional header title (100, 20)
    Text {
        visible: root.titleText.length > 0
        x: 102
        y: 20
        width: 338
        height: 16
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Lock after [field] [stepper] minutes of inactivity
    Item {
        x: 102
        y: 59
        width: 85
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.lockAfterInactivity ? root.chkOn : root.chkOff

            Canvas {
                anchors.fill: parent
                visible: root.lockAfterInactivity
                property color ink: root.chkTick
                onInkChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.8;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.2);
                    ctx.lineTo(12.2, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22
            y: 0
            width: 63
            height: 16
            text: "Lock after"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.lockAfterInactivity = !root.lockAfterInactivity
        }
    }

    // Numeric minutes field (190, 54, 45x26, r=6)
    Rectangle {
        x: 190
        y: 54
        width: 45
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 5
            width: parent.width - 12
            height: 16
            text: root.inactivityMinutes
            onTextEdited: root.inactivityMinutes = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            renderType: Text.NativeRendering
        }
    }

    // Stepper control (240, 55, 20x24, r=6; bottom half disabled at min value)
    Item {
        x: 240
        y: 55
        width: 20
        height: 24

        Canvas {
            anchors.fill: parent
            property color topCol: root.ctrlFill
            property color botCol: root.ctrlDisabled
            property color ruleCol: root.stepperRule
            property color ink: root.dk ? "#b2b1b1" : "#797979"
            onTopColChanged: requestPaint()
            onBotColChanged: requestPaint()
            onRuleColChanged: requestPaint()
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);

                // Top half (enabled)
                ctx.save();
                ctx.beginPath();
                ctx.rect(0, 0, width, 12);
                ctx.clip();
                ctx.fillStyle = topCol;
                ctx.beginPath();
                ctx.roundedRect(0, 0, width, height, 6, 6);
                ctx.fill();
                ctx.restore();

                // Bottom half (disabled at min)
                ctx.save();
                ctx.beginPath();
                ctx.rect(0, 12, width, 12);
                ctx.clip();
                ctx.fillStyle = botCol;
                ctx.beginPath();
                ctx.roundedRect(0, 0, width, height, 6, 6);
                ctx.fill();
                ctx.restore();

                // Mid separator
                ctx.fillStyle = ruleCol;
                ctx.fillRect(2, 11.5, 16, 1);

                // Up & down chevrons
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(6.5, 8.2);
                ctx.lineTo(10.0, 4.7);
                ctx.lineTo(13.5, 8.2);
                ctx.moveTo(6.5, 15.8);
                ctx.lineTo(10.0, 19.3);
                ctx.lineTo(13.5, 15.8);
                ctx.stroke();
            }
        }
    }

    Text {
        x: 268
        y: 59
        width: 150
        height: 16
        text: "minutes of inactivity"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Lock when sleeping
    Item {
        x: 102
        y: 88
        width: 160
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.lockWhenSleeping ? root.chkOn : root.chkOff

            Canvas {
                anchors.fill: parent
                visible: root.lockWhenSleeping
                property color ink: root.chkTick
                onInkChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.8;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.2);
                    ctx.lineTo(12.2, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22
            y: 0
            width: 138
            height: 16
            text: "Lock when sleeping"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.lockWhenSleeping = !root.lockWhenSleeping
        }
    }

    // Dynamic sync checkbox (102, 123.5 -> 16x16 box centered on y=125 h=13 -> y=123.5)
    Item {
        x: 102
        y: 123.5
        width: 220
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.syncEnabled ? root.chkOn : root.chkOff

            Canvas {
                anchors.fill: parent
                visible: root.syncEnabled
                property color ink: root.chkTick
                onInkChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.8;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.2);
                    ctx.lineTo(12.2, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22
            y: 0
            width: 198
            height: 16
            text: root.syncLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.syncEnabled = !root.syncEnabled
        }
    }

    // Left action button (102, 158, 130x24)
    Rectangle {
        x: 102
        y: 158
        width: 130
        height: 24
        radius: 6
        color: extraMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: root.extraActionLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: extraMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.extraActionClicked()
        }
    }

    // Cancel (294, 158, 66x24)
    Rectangle {
        x: 294
        y: 158
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // Save (372, 158, 66x24)
    Rectangle {
        x: 372
        y: 158
        width: 66
        height: 24
        radius: 6
        color: saveMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: saveMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.saveClicked()
        }
    }
}
