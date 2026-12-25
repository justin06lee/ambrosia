// macOS 27.3 Wireless Diagnostics assistant shell window (WDWindow-win-624x412).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 624
    implicitHeight: 412

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string titleText: "Wireless Diagnostics"
    property bool canGoBack: false
    signal goBackClicked()
    signal continueClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 158
        y: 22
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        font.weight: Font.Bold
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 158
        y: 45
        width: 446
        height: 303
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: "#aaaaaa"
    }

    Rectangle {
        x: 422
        y: 368
        width: 85
        height: 24
        radius: 6
        color: backMa.pressed
               ? (root.dark ? "#454343" : "#dcdcdc")
               : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Go Back"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            font.weight: Font.Normal
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: backMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.goBackClicked()
        }
    }

    Rectangle {
        x: 519
        y: 368
        width: 85
        height: 24
        radius: 6
        color: contMa.pressed
               ? (root.dark ? "#454343" : "#dcdcdc")
               : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            font.weight: Font.Normal
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: contMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.continueClicked()
        }
    }
}
