// WifiJoinIdentityRow — macOS 26 CWJoinDialog_SL-view-450x22
// Wi-Fi enterprise join identity selection row with popup selector and disclosure button.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property var identities: ["", "Work Certificate", "Personal Certificate"]
    property int currentIndex: 0
    property bool expanded: false
    signal identityChanged(int index, string name)
    signal disclosureToggled(bool expanded)

    onIsDarkChanged: {
        idChev.requestPaint()
        discChev.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 115; y: 4
        text: "Identity:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
    }

    Rectangle {
        x: 172; y: 0; width: 229; height: 24; radius: 6
        color: popArea.pressed
            ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
            : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.identities[root.currentIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
        }

        Canvas {
            id: idChev
            x: parent.width - 17; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#dfdfdf" : "#232323"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.5); ctx.lineTo(5.5, 1.5); ctx.lineTo(8.5, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.5, 7.5); ctx.lineTo(5.5, 10.5); ctx.lineTo(8.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popArea
            anchors.fill: parent
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.identities.length
                root.identityChanged(root.currentIndex, root.identities[root.currentIndex])
            }
        }
    }

    Rectangle {
        x: 407.5; y: 0; width: 24; height: 24; radius: 6
        color: discArea.pressed
            ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
            : (root.isDark ? "#303030" : "#e3e3e3")

        Canvas {
            id: discChev
            x: 6; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#dfdfdf" : "#232323"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.2); ctx.lineTo(6.0, 8.2); ctx.lineTo(10.0, 4.2)
                ctx.stroke()
            }
        }

        MouseArea {
            id: discArea
            anchors.fill: parent
            onClicked: {
                root.expanded = !root.expanded
                root.disclosureToggled(root.expanded)
            }
        }
    }
}
