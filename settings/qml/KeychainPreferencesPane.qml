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
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Item {
        x: 20; y: 20; width: 320; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.searchDirectoryServices
                   ? "#017aff"
                   : (root.dark ? "#343434" : "#dedede")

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
                    ctx.strokeStyle = "#ffffff"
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
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.searchDirectoryServices = !root.searchDirectoryServices
        }
    }

    Rectangle {
        x: 20; y: 56; width: 181; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Reset Default Keychains..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetDefaultKeychainsRequested()
        }
    }

    Text {
        x: 209; y: 54; width: 298
        text: "Create new empty \u201clogin\u201d and \u201cLocal Items\u201d keychains. You\nwill lose all items currently stored in these keychains."
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        lineHeight: 13.0
        lineHeightMode: Text.FixedHeight
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
}
