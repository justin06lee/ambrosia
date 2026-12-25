import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 187
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string value0: ""
    property string value1: ""
    property string value2: ""

    onDarkChanged: {
        step0.requestPaint()
        step1.requestPaint()
        step2.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    // Group box card
    Rectangle {
        x: 20
        y: 24
        width: 260
        height: 143
        radius: 11
        color: root.dark ? "#252525" : "#eeeeee"
    }

    Text {
        x: 31
        y: 10
        text: "Input"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#e7e7e7" : "#2c2c2c"
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Row 0
    Text {
        x: 120
        y: 45
        text: "="
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#e7e7e7" : "#2c2c2c"
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 133.5
        y: 40.5
        width: 107.5
        height: 26
        radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#393939" : "#cacaca"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.value0
            onTextChanged: root.value0 = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            clip: true
            font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        }
    }

    Item {
        x: 246
        y: 41.5
        width: 20
        height: 24

        Canvas {
            id: step0
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                var r = 6
                ctx.save()
                ctx.beginPath()
                ctx.moveTo(r, 0); ctx.lineTo(width - r, 0); ctx.arcTo(width, 0, width, r, r)
                ctx.lineTo(width, height - r); ctx.arcTo(width, height, width - r, height, r)
                ctx.lineTo(r, height); ctx.arcTo(0, height, 0, height - r, r)
                ctx.lineTo(0, r); ctx.arcTo(0, 0, r, 0, r); ctx.closePath()
                ctx.clip()
                ctx.fillStyle = root.dark ? "#363636" : "#dcdcdc"
                ctx.fillRect(0, 0, width, height)
                ctx.fillStyle = root.dark ? "#575555" : "#c4c4c4"
                ctx.fillRect(0, 11.5, width, 1)
                ctx.strokeStyle = root.dark ? "#a2a1a1" : "#777777"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(6, 7.8); ctx.lineTo(10, 4.0); ctx.lineTo(14, 7.8); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(6, 16.5); ctx.lineTo(10, 20.3); ctx.lineTo(14, 16.5); ctx.stroke()
                ctx.restore()
            }
        }

        MouseArea {
            x: 0; y: 0; width: parent.width; height: 12; cursorShape: Qt.PointingHandCursor
            onClicked: root.value0 = String((parseFloat(root.value0) || 0) + 1)
        }
        MouseArea {
            x: 0; y: 12; width: parent.width; height: 12; cursorShape: Qt.PointingHandCursor
            onClicked: root.value0 = String((parseFloat(root.value0) || 0) - 1)
        }
    }

    // Row 1
    Text {
        x: 120
        y: 86
        text: "="
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#e7e7e7" : "#2c2c2c"
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 133.5
        y: 81.5
        width: 107.5
        height: 26
        radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#393939" : "#cacaca"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.value1
            onTextChanged: root.value1 = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            clip: true
            font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        }
    }

    Item {
        x: 246
        y: 82.5
        width: 20
        height: 24

        Canvas {
            id: step1
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                var r = 6
                ctx.save()
                ctx.beginPath()
                ctx.moveTo(r, 0); ctx.lineTo(width - r, 0); ctx.arcTo(width, 0, width, r, r)
                ctx.lineTo(width, height - r); ctx.arcTo(width, height, width - r, height, r)
                ctx.lineTo(r, height); ctx.arcTo(0, height, 0, height - r, r)
                ctx.lineTo(0, r); ctx.arcTo(0, 0, r, 0, r); ctx.closePath()
                ctx.clip()
                ctx.fillStyle = root.dark ? "#363636" : "#dcdcdc"
                ctx.fillRect(0, 0, width, height)
                ctx.fillStyle = root.dark ? "#575555" : "#c4c4c4"
                ctx.fillRect(0, 11.5, width, 1)
                ctx.strokeStyle = root.dark ? "#a2a1a1" : "#777777"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(6, 7.8); ctx.lineTo(10, 4.0); ctx.lineTo(14, 7.8); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(6, 16.5); ctx.lineTo(10, 20.3); ctx.lineTo(14, 16.5); ctx.stroke()
                ctx.restore()
            }
        }

        MouseArea {
            x: 0; y: 0; width: parent.width; height: 12; cursorShape: Qt.PointingHandCursor
            onClicked: root.value1 = String((parseFloat(root.value1) || 0) + 1)
        }
        MouseArea {
            x: 0; y: 12; width: parent.width; height: 12; cursorShape: Qt.PointingHandCursor
            onClicked: root.value1 = String((parseFloat(root.value1) || 0) - 1)
        }
    }

    // Row 2
    Text {
        x: 120
        y: 127.5
        text: "="
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#e7e7e7" : "#2c2c2c"
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 133.5
        y: 122.5
        width: 107.5
        height: 26
        radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#393939" : "#cacaca"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.value2
            onTextChanged: root.value2 = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            clip: true
            font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        }
    }

    Item {
        x: 246
        y: 123.5
        width: 20
        height: 24

        Canvas {
            id: step2
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                var r = 6
                ctx.save()
                ctx.beginPath()
                ctx.moveTo(r, 0); ctx.lineTo(width - r, 0); ctx.arcTo(width, 0, width, r, r)
                ctx.lineTo(width, height - r); ctx.arcTo(width, height, width - r, height, r)
                ctx.lineTo(r, height); ctx.arcTo(0, height, 0, height - r, r)
                ctx.lineTo(0, r); ctx.arcTo(0, 0, r, 0, r); ctx.closePath()
                ctx.clip()
                ctx.fillStyle = root.dark ? "#363636" : "#dcdcdc"
                ctx.fillRect(0, 0, width, height)
                ctx.fillStyle = root.dark ? "#575555" : "#c4c4c4"
                ctx.fillRect(0, 11.5, width, 1)
                ctx.strokeStyle = root.dark ? "#a2a1a1" : "#777777"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(6, 7.8); ctx.lineTo(10, 4.0); ctx.lineTo(14, 7.8); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(6, 16.5); ctx.lineTo(10, 20.3); ctx.lineTo(14, 16.5); ctx.stroke()
                ctx.restore()
            }
        }

        MouseArea {
            x: 0; y: 0; width: parent.width; height: 12; cursorShape: Qt.PointingHandCursor
            onClicked: root.value2 = String((parseFloat(root.value2) || 0) + 1)
        }
        MouseArea {
            x: 0; y: 12; width: parent.width; height: 12; cursorShape: Qt.PointingHandCursor
            onClicked: root.value2 = String((parseFloat(root.value2) || 0) - 1)
        }
    }
}
