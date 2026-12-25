import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 233
    implicitHeight: 45
    clip: true

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string portText: ""
    property bool useSsl: true
    property bool useKerberos: false

    onDkChanged: {
        sslCheck.requestPaint()
        krbCheck.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    // Port text field (top slightly clipped in slice view)
    Rectangle {
        x: 0
        y: -1
        width: 61
        height: 24
        radius: 6
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.portText
            onTextChanged: root.portText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13)
            color: root.dk ? "#ffffff" : "#000000"
            clip: true
        }
    }

    // Use SSL checkbox
    Item {
        x: 82
        y: 4
        width: 78
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: root.useSsl
                   ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                   : (root.dk ? "#343434" : "#dedede")

            Canvas {
                id: sslCheck
                anchors.fill: parent
                visible: root.useSsl
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.dk ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.8, 8.2)
                    ctx.lineTo(6.8, 11.4)
                    ctx.lineTo(12.2, 4.4)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 23
            y: 0
            text: "Use SSL"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13)
            color: root.dk ? "#dfdfdf" : "#232323"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.useSsl = !root.useSsl
                sslCheck.requestPaint()
            }
        }
    }

    // Use Kerberos v5 for authentication checkbox
    Item {
        x: 0
        y: 27
        width: 233
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: root.useKerberos
                   ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                   : (root.dk ? "#343434" : "#dedede")

            Canvas {
                id: krbCheck
                anchors.fill: parent
                visible: root.useKerberos
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.dk ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.8, 8.2)
                    ctx.lineTo(6.8, 11.4)
                    ctx.lineTo(12.2, 4.4)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 23
            y: 0
            text: "Use Kerberos v5 for authentication"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13)
            color: root.dk ? "#dfdfdf" : "#232323"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.useKerberos = !root.useKerberos
                krbCheck.requestPaint()
            }
        }
    }
}
