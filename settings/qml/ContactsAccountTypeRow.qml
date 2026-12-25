// macOS 27.3 Contacts account type pop-up row — pixel-matched to
// ContactsAccountTypeView.nib (252×24 pt) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 252
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var accountTypes: ["CardDAV", "LDAP", "Exchange"]
    property int currentIndex: 0

    signal accountTypeSelected(int index, string label)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        id: pill
        x: 0
        y: 0
        width: 252
        height: 24
        radius: 6
        color: ma.pressed
            ? (root.dk ? "#3e3e3e" : "#d4d4d4")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.accountTypes[root.currentIndex] || "CardDAV"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13)
            color: root.dk ? "#dfdfdf" : "#232323"
        }

        Canvas {
            id: chev
            x: 233
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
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
                root.currentIndex = (root.currentIndex + 1) % root.accountTypes.length
                root.accountTypeSelected(root.currentIndex, root.accountTypes[root.currentIndex])
            }
        }
    }
}
