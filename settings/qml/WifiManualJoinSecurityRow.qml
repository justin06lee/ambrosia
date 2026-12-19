// macOS 26 CoreWLAN manual join Security selector row (CWManualJoinDialog_SL-view-450x22-1).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 22
    clip: true

    property bool isDark: Theme.dark
    property var securityOptions: ["", "None", "WEP", "WPA2 Personal", "WPA3 Personal", "WPA2/WPA3 Enterprise"]
    property int currentIndex: 0
    signal securityPicked(int index)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20; y: 3.5; width: 144.5
        horizontalAlignment: Text.AlignRight
        text: "Security:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 173; y: -1; width: 257; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            x: 12; width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.securityOptions[root.currentIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: secChev
            x: parent.width - 20; y: 4.5; width: 13; height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#d8d8d8" : "#232323"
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
                root.currentIndex = (root.currentIndex + 1) % root.securityOptions.length
                root.securityPicked(root.currentIndex)
            }
        }
    }
}
