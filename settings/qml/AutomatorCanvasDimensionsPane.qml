import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 353
    implicitHeight: 110
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string widthValue: ""
    property string heightValue: ""
    property bool scaleBeforePadding: false
    signal dimensionsEdited(string widthText, string heightText)
    signal scaleToggled(bool value)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        y: 10
        text: "Canvas dimensions:"
        color: root.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 10
        width: 50.5
        y: 36
        horizontalAlignment: Text.AlignRight
        text: "Width:"
        color: root.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 69.5
        y: 31
        width: 48
        height: 24
        radius: 6
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.widthValue
            color: root.dark ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            clip: true
            onTextEdited: {
                root.widthValue = text
                root.dimensionsEdited(root.widthValue, root.heightValue)
            }
        }
    }

    Text {
        x: 10
        width: 50.5
        y: 58
        horizontalAlignment: Text.AlignRight
        text: "Height:"
        color: root.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 69.5
        y: 61
        width: 48
        height: 16
        radius: 5
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.heightValue
            color: root.dark ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            clip: true
            onTextEdited: {
                root.heightValue = text
                root.dimensionsEdited(root.widthValue, root.heightValue)
            }
        }
    }

    // Black padding canvas preview (203,10 119.5×90) with original Ambrosia sample frame
    Rectangle {
        x: 203
        y: 10
        width: 119.5
        height: 90
        color: "#000000"

        Rectangle {
            x: 34
            y: 11
            width: 51
            height: 68
            color: "#d8d8d8"
            clip: true

            Canvas {
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    var bg = ctx.createLinearGradient(0, 0, 0, height)
                    bg.addColorStop(0, "#c8c8c8")
                    bg.addColorStop(1, "#e8e8e8")
                    ctx.fillStyle = bg
                    ctx.fillRect(0, 0, width, height)
                    ctx.fillStyle = "#c9964c"
                    ctx.beginPath()
                    ctx.arc(27, 23, 11, 0, Math.PI * 2)
                    ctx.fill()
                    ctx.fillStyle = "#d4a65e"
                    ctx.beginPath()
                    ctx.ellipse(12, 30, 30, 34)
                    ctx.fill()
                }
            }
        }
    }

    Item {
        x: 10
        y: 85
        width: 240
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 4
            color: root.scaleBeforePadding
                   ? (root.dark ? "#434141" : "#dbdbdb")
                   : (root.dark ? "#393838" : "#e6e6e6")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: "Scale image before padding"
            color: root.dark ? "#dedddd" : "#272727"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.scaleBeforePadding = !root.scaleBeforePadding
                root.scaleToggled(root.scaleBeforePadding)
            }
        }
    }
}
