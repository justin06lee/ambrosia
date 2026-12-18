// macOS 26 Feedback Assistant settings pane (FBAPreferencesController-win-505x150).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 505
    implicitHeight: 150

    property bool isDark: Theme.dark
    property bool showMostRecentAtTop: false
    signal changeLanguageClicked()
    signal resetWarningsClicked()
    signal showMostRecentToggled(bool checked)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 20.5
        width: 224
        text: "Preferred Language:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 233
        y: 16
        width: 197.5
        height: 24
        radius: 6
        color: langMa.pressed
               ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
               : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Change in System Settings..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: langMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.changeLanguageClicked()
        }
    }

    Text {
        x: 0
        y: 49.5
        width: 224
        text: "Viewing feedback:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Item {
        x: 233
        y: 49
        width: 240
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.showMostRecentAtTop
                   ? "#0a84ff"
                   : (root.isDark ? "#343434" : "#dedede")

            Canvas {
                id: cbCheck
                anchors.fill: parent
                visible: root.showMostRecentAtTop
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.0)
                    ctx.lineTo(12.2, 5.0)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0.5
            text: "Show most recent at the top"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.showMostRecentAtTop = !root.showMostRecentAtTop
                root.showMostRecentToggled(root.showMostRecentAtTop)
            }
        }
    }

    Rectangle {
        x: 20
        y: 84.5
        width: 465
        height: 1
        color: root.isDark ? "#393939" : "#dddddd"
    }

    Text {
        x: 0
        y: 110.5
        width: 224
        text: "Reset dialog warnings:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 233
        y: 106
        width: 117
        height: 24
        radius: 6
        color: resetMa.pressed
               ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
               : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Reset warnings"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: resetMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetWarningsClicked()
        }
    }
}
