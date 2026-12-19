// macOS 26 Wi-Fi Add Profile Identity selector row (CWAddProfileDialog-view-450x24).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 24

    property bool isDark: Theme.dark
    property var identities: ["", "Client Certificate", "Smart Card"]
    property int identityIndex: 0
    property bool detailsExpanded: false
    signal identityChanged(int idx)
    signal detailsToggled(bool expanded)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 60; width: 104
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: "Identity:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 172; y: 0; width: 229; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            x: 10; width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.identities[root.identityIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: idChev
            x: parent.width - 19; y: 4; width: 13; height: 16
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
                root.identityIndex = (root.identityIndex + 1) % root.identities.length
                root.identityChanged(root.identityIndex)
            }
        }
    }

    Rectangle {
        x: 407.5; y: 0; width: 24; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Canvas {
            id: discChev
            anchors.fill: parent
            property bool darkMode: root.isDark
            property bool openState: root.detailsExpanded
            onDarkModeChanged: requestPaint()
            onOpenStateChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#d8d8d8" : "#232323"
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (root.detailsExpanded) {
                    ctx.moveTo(7.5, 14.0); ctx.lineTo(12.0, 9.5); ctx.lineTo(16.5, 14.0)
                } else {
                    ctx.moveTo(7.5, 9.5); ctx.lineTo(12.0, 14.0); ctx.lineTo(16.5, 9.5)
                }
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.detailsExpanded = !root.detailsExpanded
                root.detailsToggled(root.detailsExpanded)
            }
        }
    }
}
