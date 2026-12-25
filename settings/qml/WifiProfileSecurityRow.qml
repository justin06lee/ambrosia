// macOS 27.3 Golden Gate Wi-Fi Add Profile Security selector row (CWAddProfileDialog, 450x22).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 22
    clip: true

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property var securityTypes: ["", "None", "WPA2 Personal", "WPA2/WPA3 Personal", "WPA2 Enterprise", "WPA3 Enterprise"]
    property int securityIndex: 0
    signal securityChanged(int idx)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 60; width: 105
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: "Security:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Rectangle {
        x: 173; y: -1; width: 257; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            x: 10; width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.securityTypes[root.securityIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            font.letterSpacing: Theme.trackingFor(13)
        }

        Canvas {
            id: secChev
            x: parent.width - 19; y: 4; width: 13; height: 16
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
                root.securityIndex = (root.securityIndex + 1) % root.securityTypes.length
                root.securityChanged(root.securityIndex)
            }
        }
    }
}
