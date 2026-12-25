// macOS 27.3 Golden Gate LDAP authentication type pop-up row — pixel-matched to
// LDAPAuthenticationTypeView-view-128x26 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 128
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var authTypes: ["None", "Simple", "CRAM-MD5", "DIGEST-MD5", "Kerberos v5"]
    property int currentIndex: 0

    signal authTypeSelected(int index, string label)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        id: pill
        x: 0
        y: 1
        width: 128
        height: 24
        radius: 6
        color: ma.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.authTypes[root.currentIndex] || "None"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chev
            x: 109
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#dfdfdf" : "#232323"
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.4)
                ctx.lineTo(5.0, 1.4)
                ctx.lineTo(8.0, 4.4)
                ctx.moveTo(2.0, 7.6)
                ctx.lineTo(5.0, 10.6)
                ctx.lineTo(8.0, 7.6)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chev.requestPaint() }
            }
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.authTypes.length
                root.authTypeSelected(root.currentIndex, root.authTypes[root.currentIndex])
            }
        }
    }
}
