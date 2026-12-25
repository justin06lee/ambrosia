import QtQuick
import Ambrosia

// Certificate Assistant Identity & Name Pane (CAIdentityNamePane.nib, 418x339).
// Pixel-matched against macOS 27.3 Golden Gate Certificate Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 418
    implicitHeight: 339
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string introText: "<DNL: set programmatically>"
    property string identityName: ""
    property var identityTypes: ["Self-Signed Root CA", "Leaf", "Intermediate CA"]
    property int identityTypeIndex: 0
    property var certificateTypes: ["S/MIME (Email)", "SSL Server", "Code Signing", "VPN Server", "VPN Client"]
    property int certificateTypeIndex: 0
    property bool overrideDefaults: false
    property bool makeDefaultCa: true
    property string emailFrom: ""

    signal learnMoreClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color textPlaceholder: dk ? "#9e9e9e" : "#777777"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"
    readonly property color comboPillFill: dk ? "#2c2c2c" : "#e9e9e9"
    readonly property color chkOff: dk ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dk ? "#434141" : "#dbdbdb"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 16
        y: 11
        width: 385
        height: 16
        text: root.introText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Name:
    Text {
        x: 14
        y: 89
        width: 104
        height: 16
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 125
        y: 84
        width: 258
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: nameInput
            x: 7
            y: 5.5
            width: parent.width - 16
            height: 16
            text: root.identityName
            onTextEdited: root.identityName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            renderType: Text.NativeRendering
        }

        Text {
            x: 7
            y: 5.5
            width: parent.width - 16
            height: 16
            visible: nameInput.text.length === 0
            text: "Required"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPlaceholder
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }
    }

    // Identity Type:
    Text {
        x: 14
        y: 122
        width: 104
        height: 16
        text: "Identity Type:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 125
        y: 118
        width: 256
        height: 24
        radius: 6
        color: idTypeMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 12
            y: 0
            width: parent.width - 34
            height: parent.height
            text: root.identityTypes[root.identityTypeIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 20
            y: 5
            width: 12
            height: 14
            property color ink: root.textControl
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3.0, 5.2);
                ctx.lineTo(6.0, 2.2);
                ctx.lineTo(9.0, 5.2);
                ctx.moveTo(3.0, 8.8);
                ctx.lineTo(6.0, 11.8);
                ctx.lineTo(9.0, 8.8);
                ctx.stroke();
            }
        }

        MouseArea {
            id: idTypeMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.identityTypeIndex = (root.identityTypeIndex + 1) % root.identityTypes.length
        }
    }

    // Certificate Type:
    Text {
        x: 15
        y: 154
        width: 103
        height: 16
        text: "Certificate Type:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 125
        y: 150
        width: 256
        height: 24
        radius: 6
        color: certTypeMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 12
            y: 0
            width: parent.width - 34
            height: parent.height
            text: root.certificateTypes[root.certificateTypeIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 20
            y: 5
            width: 12
            height: 14
            property color ink: root.textControl
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3.0, 5.2);
                ctx.lineTo(6.0, 2.2);
                ctx.lineTo(9.0, 5.2);
                ctx.moveTo(3.0, 8.8);
                ctx.lineTo(6.0, 11.8);
                ctx.lineTo(9.0, 8.8);
                ctx.stroke();
            }
        }

        MouseArea {
            id: certTypeMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.certificateTypeIndex = (root.certificateTypeIndex + 1) % root.certificateTypes.length
        }
    }

    // Let me override defaults
    Item {
        x: 125
        y: 193
        width: 190
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: root.overrideDefaults ? root.chkOn : root.chkOff

            Canvas {
                anchors.fill: parent
                visible: root.overrideDefaults
                property color ink: root.textControl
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
            width: 168
            height: 16
            text: "Let me override defaults"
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
            onClicked: root.overrideDefaults = !root.overrideDefaults
        }
    }

    Text {
        x: 144
        y: 211
        width: 257
        height: 14
        text: "(i.e. extensions, destination keychain, etc.)"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Make this CA the default (checked)
    Item {
        x: 125
        y: 234
        width: 195
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: root.makeDefaultCa ? root.chkOn : root.chkOff

            Canvas {
                anchors.fill: parent
                visible: root.makeDefaultCa
                property color ink: root.textControl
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
            width: 173
            height: 16
            text: "Make this CA the default"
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
            onClicked: root.makeDefaultCa = !root.makeDefaultCa
        }
    }

    // Email from:
    Text {
        x: 15
        y: 265
        width: 103
        height: 16
        text: "Email from:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 125
        y: 260
        width: 258
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: emailInput
            x: 7
            y: 5.5
            width: 218
            height: 16
            text: root.emailFrom
            onTextEdited: root.emailFrom = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            renderType: Text.NativeRendering
        }

        Text {
            x: 7
            y: 5.5
            width: 218
            height: 16
            visible: emailInput.text.length === 0
            text: "Required"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPlaceholder
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // Inner combo dropdown pill (355, 264, 23x18, r=5 -> local x=230, y=4)
        Rectangle {
            x: 230
            y: 4
            width: 23
            height: 18
            radius: 5
            color: root.comboPillFill

            Canvas {
                anchors.fill: parent
                property color ink: root.textControl
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.5;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(7.8, 7.2);
                    ctx.lineTo(11.5, 11.0);
                    ctx.lineTo(15.2, 7.2);
                    ctx.stroke();
                }
            }
        }
    }

    // Learn More… button (16, 295, 103x24)
    Rectangle {
        x: 16
        y: 295
        width: 103
        height: 24
        radius: 6
        color: learnMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Learn More…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: learnMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.learnMoreClicked()
        }
    }
}
