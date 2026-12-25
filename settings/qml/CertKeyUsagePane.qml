import QtQuick
import Ambrosia

// Certificate Assistant Key Usage Extension Pane (KeyUsageExt.nib, 418x326).
// Pixel-matched against macOS 27.3 Golden Gate Certificate Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 418
    implicitHeight: 326
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string introText: "<DNL: set programmatically>"
    property bool includeExtension: false
    property bool criticalExtension: false
    property bool capSignature: true
    property bool capNonRepudiation: false
    property bool capKeyEncipherment: false
    property bool capDataEncipherment: false
    property bool capKeyAgreement: false
    property bool capCertificateSigning: false
    property bool capCrlSigning: false
    property bool capEncipherOnly: false
    property bool capDecipherOnly: false

    signal learnMoreClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color boxFill: dk ? "#2b2929" : "#f7f7f7"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color textCheck: dk ? "#dedede" : "#262626"
    readonly property color chkOff: dk ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dk ? "#434141" : "#dbdbdb"
    readonly property color boxChkOff: dk ? "#3f3e3e" : "#dfdfdf"
    readonly property color boxChkOn: dk ? "#484646" : "#d5d5d5"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 16
        y: 9
        width: 384
        height: 16
        text: root.introText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Include Key Usage Extension (regular 16x16 checkbox)
    Item {
        x: 17
        y: 71
        width: 210
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: root.includeExtension ? root.chkOn : root.chkOff

            Canvas {
                anchors.fill: parent
                visible: root.includeExtension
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
            width: 188
            height: 16
            text: "Include Key Usage Extension"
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
            onClicked: root.includeExtension = !root.includeExtension
        }
    }

    // This extension is critical (small 14x14 checkbox)
    Item {
        x: 36
        y: 96
        width: 160
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: root.criticalExtension ? root.chkOn : root.chkOff

            Canvas {
                anchors.fill: parent
                visible: root.criticalExtension
                property color ink: root.textControl
                onInkChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.6;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(3.4, 7.2);
                    ctx.lineTo(5.9, 9.8);
                    ctx.lineTo(10.7, 4.2);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 18
            y: 0
            width: 141
            height: 14
            text: "This extension is critical"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textCheck
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.criticalExtension = !root.criticalExtension
        }
    }

    // Capabilities box title
    Text {
        x: 46
        y: 119
        width: 71
        height: 14
        text: "Capabilities:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        font.weight: Font.DemiBold
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Capabilities NSBox (35, 131, 363x135, r=10, #2b2929 / #f7f7f7)
    Rectangle {
        x: 35
        y: 131
        width: 363
        height: 135
        radius: 10
        color: root.boxFill
    }

    component CapCheck: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: parent.checked ? root.boxChkOn : root.boxChkOff

            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color ink: root.textControl
                onInkChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.6;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(3.4, 7.2);
                    ctx.lineTo(5.9, 9.8);
                    ctx.lineTo(10.7, 4.2);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 18
            y: 0
            width: parent.width - 19
            height: 14
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textCheck
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    // Left column (x=59)
    CapCheck { x: 59; y: 147; width: 150; label: "Signature"; checked: root.capSignature; onToggled: root.capSignature = !root.capSignature }
    CapCheck { x: 59; y: 169; width: 150; label: "Non Repudiation"; checked: root.capNonRepudiation; onToggled: root.capNonRepudiation = !root.capNonRepudiation }
    CapCheck { x: 59; y: 191; width: 150; label: "Key Encipherment"; checked: root.capKeyEncipherment; onToggled: root.capKeyEncipherment = !root.capKeyEncipherment }
    CapCheck { x: 59; y: 213; width: 150; label: "Data Encipherment"; checked: root.capDataEncipherment; onToggled: root.capDataEncipherment = !root.capDataEncipherment }
    CapCheck { x: 59; y: 235; width: 150; label: "Key Agreement"; checked: root.capKeyAgreement; onToggled: root.capKeyAgreement = !root.capKeyAgreement }

    // Right column (x=230)
    CapCheck { x: 230; y: 147; width: 150; label: "Certificate Signing"; checked: root.capCertificateSigning; onToggled: root.capCertificateSigning = !root.capCertificateSigning }
    CapCheck { x: 230; y: 169; width: 150; label: "CRL Signing"; checked: root.capCrlSigning; onToggled: root.capCrlSigning = !root.capCrlSigning }
    CapCheck { x: 230; y: 191; width: 150; label: "Encipher Only"; checked: root.capEncipherOnly; onToggled: root.capEncipherOnly = !root.capEncipherOnly }
    CapCheck { x: 230; y: 213; width: 150; label: "Decipher Only"; checked: root.capDecipherOnly; onToggled: root.capDecipherOnly = !root.capDecipherOnly }

    // Learn More… button (16, 282, 103x24)
    Rectangle {
        x: 16
        y: 282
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
