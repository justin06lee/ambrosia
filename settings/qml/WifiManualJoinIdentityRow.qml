// macOS 27.3 Golden Gate CoreWLAN manual join Identity picker row (CWManualJoinDialog_SL, 450x24).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 24
    clip: true

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property var identities: ["", "Certificate 1", "Certificate 2"]
    property int currentIndex: 0
    property bool expanded: false
    signal identityPicked(int index)
    signal detailsToggled(bool expanded)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20; y: 3.5; width: 143.5
        horizontalAlignment: Text.AlignRight
        text: "Identity:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Rectangle {
        x: 172; y: 0; width: 229; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            x: 12; width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.identities[root.currentIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            font.letterSpacing: Theme.trackingFor(13)
        }

        Canvas {
            id: idChev
            x: parent.width - 20; y: 4.5; width: 13; height: 16
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0); ctx.lineTo(6.5, 3.0); ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0); ctx.lineTo(6.5, 13.0); ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.identities.length
                root.identityPicked(root.currentIndex)
            }
        }
    }

    Rectangle {
        x: 407.5; y: 0; width: 24; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Canvas {
            id: discChev
            anchors.fill: parent
            property bool darkMode: root.dark
            property bool open: root.expanded
            onDarkModeChanged: requestPaint()
            onOpenChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (open) {
                    ctx.moveTo(7.0, 14.5); ctx.lineTo(12.0, 9.5); ctx.lineTo(17.0, 14.5)
                } else {
                    ctx.moveTo(7.0, 9.5); ctx.lineTo(12.0, 14.5); ctx.lineTo(17.0, 9.5)
                }
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.expanded = !root.expanded
                root.detailsToggled(root.expanded)
            }
        }
    }
}
