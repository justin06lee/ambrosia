import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string promptMessage: ""
    property string explanationText: "Explanation"
    property string cancelLabel: "Cancel"
    property string okLabel: "OK"

    implicitWidth: 325
    implicitHeight: 131
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color placeholderText: root.dark ? "#8b8a8a" : "#767676"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"
    readonly property color btnFieldRim: root.dark ? "#403f3f" : "#d0d0d0"
    readonly property color btnText: root.dark ? "#e1e1e1" : "#212121"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: root.dark ? "#3a3939" : "#e5e5e5"
    readonly property color iconBoxBorder: root.dark ? "#5b5959" : "#afafaf"
    readonly property color iconBoxTop: root.dark ? "#3c3a3a" : "#e7e7e7"
    readonly property color iconBoxBot: root.dark ? "#444242" : "#f6f6f6"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Left 60x60 square icon well with original Ambrosia folder + alias emblem
    Rectangle {
        x: 10; y: 10; width: 60; height: 60
        border.width: 1
        border.color: root.iconBoxBorder
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.iconBoxTop }
            GradientStop { position: 1.0; color: root.iconBoxBot }
        }

        Canvas {
            x: 3; y: 3; width: 54; height: 54
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                // Back folder tab + body
                var backGrad = ctx.createLinearGradient(0, 7, 0, 22)
                backGrad.addColorStop(0.0, "#66c2eb")
                backGrad.addColorStop(1.0, "#3ca9dd")
                ctx.fillStyle = backGrad
                ctx.beginPath()
                ctx.roundedRect(3.5, 7.5, 19, 10, 3, 3)
                ctx.roundedRect(3.5, 10.5, 47, 14, 3.5, 3.5)
                ctx.fill()

                // Front folder panel
                var frontGrad = ctx.createLinearGradient(0, 14, 0, 47)
                frontGrad.addColorStop(0.0, "#75d0f7")
                frontGrad.addColorStop(0.55, "#5dc0ee")
                frontGrad.addColorStop(1.0, "#46b0e1")
                ctx.fillStyle = frontGrad
                ctx.beginPath()
                ctx.roundedRect(3.5, 14.5, 47, 32.5, 4, 4)
                ctx.fill()

                // Top specular rim on front folder
                ctx.fillStyle = "rgba(180, 235, 255, 0.55)"
                ctx.beginPath()
                ctx.roundedRect(4.5, 15.0, 45, 1.2, 0.6, 0.6)
                ctx.fill()

                // Bottom-left circular alias arrow badge
                ctx.fillStyle = "#e6e6e6"
                ctx.strokeStyle = isDark ? "#2f2f2f" : "#9c9c9c"
                ctx.lineWidth = 0.75
                ctx.beginPath()
                ctx.arc(10.5, 43.0, 7.2, 0, Math.PI * 2)
                ctx.fill()
                ctx.stroke()

                // Curved alias arrow
                ctx.strokeStyle = "#181818"
                ctx.fillStyle = "#181818"
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(8.5, 46.5)
                ctx.quadraticCurveTo(8.2, 42.2, 12.2, 41.8)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(14.0, 41.8)
                ctx.lineTo(10.8, 39.2)
                ctx.lineTo(10.8, 44.3)
                ctx.closePath()
                ctx.fill()
            }
        }
    }

    // Message field (bold 11pt placeholder)
    Rectangle {
        x: 77; y: 9; width: 237; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            Text {
                x: 5; y: 0; width: parent.width - 10; height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: "Message"
                visible: root.promptMessage.length === 0
                color: root.placeholderText
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Bold
                renderType: Text.NativeRendering
            }
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5; anchors.rightMargin: 5
                verticalAlignment: Text.AlignVCenter
                text: root.promptMessage
                onTextEdited: root.promptMessage = text
                color: root.primaryText
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Bold
                renderType: Text.NativeRendering
                clip: true
            }
        }
    }

    // Explanation multiline scroll well
    Rectangle {
        x: 78; y: 40; width: 235; height: 48.5
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
        TextEdit {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5; anchors.topMargin: 2; anchors.bottomMargin: 2
            text: root.explanationText
            onTextChanged: root.explanationText = text
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 11
            wrapMode: TextEdit.Wrap
            renderType: Text.NativeRendering
            clip: true
        }
    }

    // Editable Cancel button label field
    Rectangle {
        x: 140; y: 98; width: 82; height: 24; radius: 7
        color: root.btnFieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: root.cancelLabel
                onTextEdited: root.cancelLabel = text
                color: root.btnText
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
                clip: true
            }
        }
    }

    // Editable OK button label field
    Rectangle {
        x: 232; y: 96.5; width: 82; height: 24; radius: 7
        color: root.btnFieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: root.okLabel
                onTextEdited: root.okLabel = text
                color: root.btnText
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
                clip: true
            }
        }
    }
}
