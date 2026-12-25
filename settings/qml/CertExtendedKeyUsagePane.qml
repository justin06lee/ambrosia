import QtQuick
import Ambrosia

// Certificate Assistant Extended Key Usage Extension Pane (ExtendedKUExt.nib, 418x343).
// Pixel-matched against macOS 27.3 Golden Gate Certificate Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 418
    implicitHeight: 343
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string introText: "<DNL: set programmatically>"
    property bool includeExtension: false
    property bool criticalExtension: false
    property bool capAny: true
    property bool capSslClient: false
    property bool capSslServer: false
    property bool capCodeSigning: false
    property bool capPkinitClient: false
    property bool capPkinitServer: false
    property bool capEmailProtection: false
    property string customLeftLabel: "<DNL>"
    property bool customLeftChecked: false
    property string customRightLabel: "<DNL>"
    property bool customRightChecked: false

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

    // Include Extended Key Usage Extension (16x16 checkbox)
    Item {
        x: 17
        y: 70
        width: 265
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
            width: 243
            height: 16
            text: "Include Extended Key Usage Extension"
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

    // This extension is critical (14x14 checkbox)
    Item {
        x: 36
        y: 95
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
        y: 115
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

    // Capabilities NSBox (35, 127, 363x150, r=10)
    Rectangle {
        x: 35
        y: 127
        width: 363
        height: 150
        radius: 10
        color: root.boxFill
    }

    component SmallCheck: Item {
        property string label: ""
        property bool checked: false
        property bool onBox: true
        signal toggled()
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: parent.onBox
                   ? (parent.checked ? root.boxChkOn : root.boxChkOff)
                   : (parent.checked ? root.chkOn : root.chkOff)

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

    // Inside box (left x=51, right x=225.5)
    SmallCheck { x: 51; y: 139; width: 170; label: "Any"; checked: root.capAny; onToggled: root.capAny = !root.capAny }
    SmallCheck { x: 51; y: 161; width: 170; label: "SSL Client Authentication"; checked: root.capSslClient; onToggled: root.capSslClient = !root.capSslClient }
    SmallCheck { x: 51; y: 183; width: 170; label: "SSL Server Authentication"; checked: root.capSslServer; onToggled: root.capSslServer = !root.capSslServer }
    SmallCheck { x: 51; y: 205; width: 170; label: "Code Signing"; checked: root.capCodeSigning; onToggled: root.capCodeSigning = !root.capCodeSigning }
    SmallCheck { x: 51; y: 227; width: 170; label: "PKINIT Client Authentication"; checked: root.capPkinitClient; onToggled: root.capPkinitClient = !root.capPkinitClient }
    SmallCheck { x: 51; y: 249; width: 170; label: "PKINIT Server Authentication"; checked: root.capPkinitServer; onToggled: root.capPkinitServer = !root.capPkinitServer }
    SmallCheck { x: 225.5; y: 139; width: 140; label: "Email Protection"; checked: root.capEmailProtection; onToggled: root.capEmailProtection = !root.capEmailProtection }

    // Below box (on window ground)
    SmallCheck { x: 50; y: 278; width: 150; onBox: false; label: root.customLeftLabel; checked: root.customLeftChecked; onToggled: root.customLeftChecked = !root.customLeftChecked }
    SmallCheck { x: 225; y: 278; width: 150; onBox: false; label: root.customRightLabel; checked: root.customRightChecked; onToggled: root.customRightChecked = !root.customRightChecked }

    // Learn More… button (16, 299, 103x24)
    Rectangle {
        x: 16
        y: 299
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
