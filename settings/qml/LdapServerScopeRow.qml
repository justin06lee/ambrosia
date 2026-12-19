// macOS 26 LDAP server search scope pop-up row — pixel-matched to
// LDAPServerScopeView-view-150x26 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 150
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property var scopes: ["Base", "One Level", "Subtree"]
    property int currentIndex: 0

    signal scopeSelected(int index, string label)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        id: pill
        x: 0
        y: 1
        width: 150
        height: 24
        radius: 6
        color: ma.pressed
            ? (root.dk ? "#3c3c3c" : "#d5d5d5")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.scopes[root.currentIndex] || "Base"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: chev
            x: 131
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#d4d4d4" : "#252525"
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
                function onDkChanged() { chev.requestPaint() }
            }
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.scopes.length
                root.scopeSelected(root.currentIndex, root.scopes[root.currentIndex])
            }
        }
    }
}
