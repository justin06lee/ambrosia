// macOS 27.3 Golden Gate Keychain Access Settings pane (KCAPreferences-win-523x99).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 523
    implicitHeight: 99

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool searchDirectoryServices: false
    signal resetDefaultKeychainsRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Item {
        x: 20; y: 20; width: 320; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.searchDirectoryServices
                   ? (root.dark ? "#434141" : "#dbdbdb")
                   : (root.dark ? "#393838" : "#e6e6e6")

            Canvas {
                id: dirChk
                anchors.fill: parent
                visible: root.searchDirectoryServices
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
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
            color: root.dark ? "#fbfbfb" : "#050505"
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
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "Reset Default Keychains\u2026"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetDefaultKeychainsRequested()
        }
    }

    Text {
        x: 207; y: 53; width: 298
        text: "Create new empty \u201clogin\u201d and \u201cLocal Items\u201d keychains. You\nwill lose all items currently stored in these keychains."
        font.family: Theme.uiFont
        font.pixelSize: 10
        lineHeight: 1.15
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }
}
