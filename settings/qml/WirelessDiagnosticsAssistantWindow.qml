// macOS 26 Wireless Diagnostics assistant shell window (WDWindow-win-624x412).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 624
    implicitHeight: 412

    property bool isDark: Theme.dark
    property string titleText: "Wireless Diagnostics"
    property bool canGoBack: false
    signal goBackClicked()
    signal continueClicked()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 158
        y: 22
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 158
        y: 45
        width: 446
        height: 303
        color: root.isDark ? "#1e1e1e" : "#ffffff"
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
               ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
               : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Go Back"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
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
               ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
               : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: contMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.continueClicked()
        }
    }
}
