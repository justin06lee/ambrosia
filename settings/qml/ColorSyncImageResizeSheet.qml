// macOS 26 ColorSync Utility Image Resize sheet (FilterDoc-win-402x197).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 402
    implicitHeight: 197

    property bool isDark: Theme.dark
    property string currentSize: ""
    property var resizeModes: ["scale", "fit into", "dimensions"]
    property int resizeModeIndex: 0
    property string scalePercent: ""
    property var qualityModes: ["low", "medium", "high"]
    property int qualityIndex: 2
    property string dpiText: ""
    signal cancelClicked()
    signal applyClicked(int resizeModeIndex, string scalePercent, int qualityIndex, string dpiText)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 20.5
        width: 133.5
        text: "Current Size:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        visible: root.currentSize.length > 0
        x: 142
        y: 20.5
        width: 240
        elide: Text.ElideRight
        text: root.currentSize
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 47.5
        width: 133.5
        text: "Resize:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 142
        y: 43
        width: 96
        height: 24
        radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            x: 12
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.resizeModes[root.resizeModeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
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
                ctx.strokeStyle = root.isDark ? "#c8c8c8" : "#262626"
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
        y: 47.5
        text: "to:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 271
        y: 42
        width: 52
        height: 26
        radius: 6.5
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.scalePercent
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"
            onTextEdited: root.scalePercent = text
        }
    }

    Text {
        x: 332
        y: 47.5
        text: "%"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 81.5
        width: 133.5
        text: "Quality:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 142
        y: 77
        width: 96
        height: 24
        radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            x: 12
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.qualityModes[root.qualityIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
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
                ctx.strokeStyle = root.isDark ? "#c8c8c8" : "#262626"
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
        y: 113.5
        width: 133.5
        text: "Set DPI:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 141
        y: 108
        width: 98
        height: 26
        radius: 6.5
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.dpiText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"
            onTextEdited: root.dpiText = text
        }
    }

    Rectangle {
        x: 238
        y: 153
        width: 66
        height: 24
        radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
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
        y: 153
        width: 66
        height: 24
        radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Apply"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.applyClicked(root.resizeModeIndex, root.scalePercent, root.qualityIndex, root.dpiText)
        }
    }
}
