// macOS 27.3 Golden Gate ColorSync Utility Image Resize sheet (FilterDoc-win-402x197).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 402
    implicitHeight: 197
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string currentSize: ""
    property var resizeModes: ["scale", "fit into", "dimensions"]
    property int resizeModeIndex: 0
    property bool showScaleField: true
    property string scalePercent: ""
    property var qualityModes: ["low", "medium", "high"]
    property int qualityIndex: 2
    property string dpiText: ""
    signal cancelClicked()
    signal applyClicked(int resizeModeIndex, string scalePercent, int qualityIndex, string dpiText)

    readonly property color labelInk: root.isDark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: root.isDark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: root.isDark ? "#dfdfdf" : "#232323"
    readonly property color fieldFill: root.isDark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: root.isDark ? "#333333" : "#d1d1d1"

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
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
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
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Text {
        x: 0
        y: 47.5
        width: 133.5
        text: "Resize:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 142
        y: 43
        width: 96
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            x: 12
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.resizeModes[root.resizeModeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.ctrlInk
            renderType: Text.NativeRendering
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
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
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
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        visible: root.showScaleField
        x: 271
        y: 42
        width: 52
        height: 26
        radius: 6.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.scalePercent
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.labelInk
            renderType: Text.NativeRendering
            onTextEdited: root.scalePercent = text
        }
    }

    Text {
        visible: root.showScaleField
        x: 332
        y: 47.5
        text: "%"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Text {
        x: 0
        y: 81.5
        width: 133.5
        text: "Quality:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 142
        y: 77
        width: 96
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            x: 12
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.qualityModes[root.qualityIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.ctrlInk
            renderType: Text.NativeRendering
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
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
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
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 141
        y: 108
        width: 98
        height: 26
        radius: 6.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.dpiText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.labelInk
            renderType: Text.NativeRendering
            onTextEdited: root.dpiText = text
        }
    }

    Rectangle {
        x: 238
        y: 153
        width: 66
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.ctrlInk
            renderType: Text.NativeRendering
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
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Apply"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.ctrlInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.applyClicked(root.resizeModeIndex, root.scalePercent, root.qualityIndex, root.dpiText)
        }
    }
}
