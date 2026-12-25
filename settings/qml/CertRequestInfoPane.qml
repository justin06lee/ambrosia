import QtQuick
import Ambrosia

// Certificate Assistant Certificate Signing Request Info Pane (RequestCertMisc.nib, 418x334).
// Pixel-matched against macOS 27.3 Golden Gate Certificate Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 418
    implicitHeight: 334
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string userEmail: ""
    property string commonName: ""
    property string caEmail: ""
    property int deliveryMode: -1 // 0 = emailed to CA, 1 = saved to disk
    property bool specifyKeyPair: false
    property string caOrganization: "<organization>"
    property string caOrgUnit: "<organization unit>"
    property string caLocality: "<locality>"
    property string caState: "<state/province>"
    property string caCountry: "<country/region>"

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color textCheck: dk ? "#dedddd" : "#272727"
    readonly property color fieldFill: dk ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"
    readonly property color comboPillFill: dk ? "#323232" : "#ececec"
    readonly property color ctrlOff: dk ? "#393838" : "#e6e6e6"
    readonly property color ctrlOn: dk ? "#434141" : "#dbdbdb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 16
        y: 11.5
        width: 386
        height: 36
        text: "Enter information for the certificate you are requesting. Click Continue to request a certificate from the CA."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        wrapMode: Text.WordWrap
        color: root.textPrimary
        renderType: Text.NativeRendering
    }

    // User Email Address: + small combo box (128.5, 64, 254.5x22)
    Text {
        x: 16
        y: 68
        width: 107
        height: 14
        text: "User Email Address:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 128.5
        y: 64
        width: 254.5
        height: 22
        radius: 5.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 4
            width: 221
            height: 14
            text: root.userEmail
            onTextEdited: root.userEmail = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textPrimary
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 231
            y: 4
            width: 19.5
            height: 14
            radius: 4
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
                    ctx.lineWidth = 1.4;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(6.4, 5.4);
                    ctx.lineTo(9.75, 8.8);
                    ctx.lineTo(13.1, 5.4);
                    ctx.stroke();
                }
            }
        }
    }

    // Common Name: + field (128.5, 93, 254.5x24)
    Text {
        x: 16
        y: 98
        width: 107
        height: 14
        text: "Common Name:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 128.5
        y: 93
        width: 254.5
        height: 24
        radius: 5.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 5
            width: parent.width - 12
            height: 14
            text: root.commonName
            onTextEdited: root.commonName = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textPrimary
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            renderType: Text.NativeRendering
        }
    }

    // CA Email Address: + field (128.5, 123, 254.5x24)
    Text {
        x: 16
        y: 128
        width: 107
        height: 14
        text: "CA Email Address:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 128.5
        y: 123
        width: 254.5
        height: 24
        radius: 5.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 5
            width: parent.width - 12
            height: 14
            text: root.caEmail
            onTextEdited: root.caEmail = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textPrimary
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            renderType: Text.NativeRendering
        }
    }

    // Request is: radio buttons
    Text {
        x: 16
        y: 152
        width: 107
        height: 14
        text: "Request is:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Item {
        x: 130.5
        y: 152
        width: 140
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 7
            color: root.deliveryMode === 0 ? root.ctrlOn : root.ctrlOff

            Rectangle {
                visible: root.deliveryMode === 0
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.textControl
            }
        }

        Text {
            x: 17.5
            y: 0
            width: 121
            height: 14
            text: "Emailed to the CA"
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
            onClicked: root.deliveryMode = 0
        }
    }

    Item {
        x: 130.5
        y: 170
        width: 120
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 7
            color: root.deliveryMode === 1 ? root.ctrlOn : root.ctrlOff

            Rectangle {
                visible: root.deliveryMode === 1
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.textControl
            }
        }

        Text {
            x: 17.5
            y: 0
            width: 101
            height: 14
            text: "Saved to disk"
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
            onClicked: root.deliveryMode = 1
        }
    }

    // Let me specify key pair information
    Item {
        x: 131.5
        y: 191
        width: 220
        height: 14

        Rectangle {
            width: 14
            height: 14
            radius: 3.5
            color: root.specifyKeyPair ? root.ctrlOn : root.ctrlOff

            Canvas {
                anchors.fill: parent
                visible: root.specifyKeyPair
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
            x: 17.5
            y: 0
            width: 201
            height: 14
            text: "Let me specify key pair information"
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
            onClicked: root.specifyKeyPair = !root.specifyKeyPair
        }
    }

    // CA Information:
    Text {
        x: 32
        y: 209
        width: 90.5
        height: 14
        text: "CA Information:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        font.weight: Font.Bold
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    component InfoRow: Item {
        property string keyLabel: ""
        property string valText: ""
        x: 0
        width: 418
        height: 14

        Text {
            x: 16
            y: 0
            width: 107
            height: 14
            text: parent.keyLabel
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textPrimary
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        Text {
            x: 130.5
            y: 0
            width: 280
            height: 14
            text: parent.valText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }
    }

    InfoRow { y: 229; keyLabel: "Organization:"; valText: root.caOrganization }
    InfoRow { y: 250; keyLabel: "Organization Unit:"; valText: root.caOrgUnit }
    InfoRow { y: 271; keyLabel: "Locality (City):"; valText: root.caLocality }
    InfoRow { y: 292; keyLabel: "State/Province:"; valText: root.caState }
    InfoRow { y: 313; keyLabel: "Country or Region:"; valText: root.caCountry }
}
