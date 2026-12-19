// macOS 26 Keychain Access Settings pane (KCAPreferences-win-523x99).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 523
    implicitHeight: 99

    property bool isDark: Theme.dark
    property bool searchDirectoryServices: false
    signal resetDefaultKeychainsRequested()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Item {
        x: 20; y: 20; width: 320; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.searchDirectoryServices
                   ? (root.isDark ? "#3e3e3e" : "#d4d4d4")
                   : (root.isDark ? "#343434" : "#dedede")

            Canvas {
                id: dirChk
                anchors.fill: parent
                visible: root.searchDirectoryServices
                property bool darkMode: root.isDark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.isDark ? "#e1e1e1" : "#202020"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 5.0)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22.5; anchors.verticalCenter: parent.verticalCenter
            text: "Search directory services for certificates"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.searchDirectoryServices = !root.searchDirectoryServices
        }
    }

    Rectangle {
        x: 20; y: 56; width: 181; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Reset Default Keychains..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetDefaultKeychainsRequested()
        }
    }

    Text {
        x: 209; y: 54; width: 312
        text: "Create new empty \u201clogin\u201d and \u201cLocal Items\u201d keychains. You\nwill lose all items currently stored in these keychains."
        font.family: Theme.uiFont
        font.pixelSize: 10
        lineHeight: 1.15
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }
}
