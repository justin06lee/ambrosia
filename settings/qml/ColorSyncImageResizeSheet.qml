// macOS 27.3 Golden Gate ColorSync Utility Image Resize sheet (FilterDoc-win-402x189).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 402
    implicitHeight: 189

    property bool isDark: Theme.dark
    property string currentSize: ""
    property var resizeModes: ["scale", "fit into", "dimensions"]
    property int resizeModeIndex: 0
    property bool showScaleField: false
    property string scalePercent: ""
    property var qualityModes: ["low", "medium", "high"]
    property int qualityIndex: 2
    property string dpiText: ""
    signal cancelClicked()
    signal applyClicked(int resizeModeIndex, string scalePercent, int qualityIndex, string dpiText)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    Text {
        x: 0
        y: 12.5
        width: 133.5
        text: "Current Size:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Text {
        visible: root.currentSize.length > 0
        x: 142
        y: 12.5
        width: 240
        elide: Text.ElideRight
        text: root.currentSize
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 39.5
        width: 133.5
        text: "Resize:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 142
        y: 35
        width: 96
        height: 24
        radius: 6
        color: root.isDark ? "#3b3a3a" : "#efefef"

        Text {
            x: 12
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.resizeModes[root.resizeModeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }

        Canvas {
            id: resizeChev
            x: parent.width - 20.5
            y: 4
            width: 14
            height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e5e5e5" : "#262626"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0)
                ctx.lineTo(6.5, 3.0)
                ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0)
                ctx.lineTo(6.5, 13.0)
                ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resizeModeIndex = (root.resizeModeIndex + 1) % root.resizeModes.length
        }
    }

    Text {
        x: 247
        y: 39.5
        text: "to:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Rectangle {
        visible: root.showScaleField
        x: 271
        y: 34
        width: 52
        height: 26
        radius: 6.5
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.scalePercent
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e5e5e5" : "#262626"
            onTextEdited: root.scalePercent = text
        }
    }

    Text {
        visible: root.showScaleField
        x: 332
        y: 39.5
        text: "%"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 73.5
        width: 133.5
        text: "Quality:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 142
        y: 69
        width: 96
        height: 24
        radius: 6
        color: root.isDark ? "#3b3a3a" : "#efefef"

        Text {
            x: 12
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.qualityModes[root.qualityIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }

        Canvas {
            id: qualityChev
            x: parent.width - 20.5
            y: 4
            width: 14
            height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e5e5e5" : "#262626"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0)
                ctx.lineTo(6.5, 3.0)
                ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0)
                ctx.lineTo(6.5, 13.0)
                ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.qualityIndex = (root.qualityIndex + 1) % root.qualityModes.length
        }
    }

    Text {
        x: 0
        y: 105.5
        width: 133.5
        text: "Set DPI:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 141
        y: 100
        width: 98
        height: 26
        radius: 6.5
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.dpiText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e5e5e5" : "#262626"
            onTextEdited: root.dpiText = text
        }
    }

    Rectangle {
        x: 238
        y: 145
        width: 66
        height: 24
        radius: 6
        color: root.isDark ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 316
        y: 145
        width: 66
        height: 24
        radius: 6
        color: root.isDark ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "Apply"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.applyClicked(root.resizeModeIndex, root.scalePercent, root.qualityIndex, root.dpiText)
        }
    }
}
