// SafariCredentialAutoFillRow.qml — macOS 27.3 Safari Credential AutoFill completion row
// Nib: Safari.framework/CredentialCompletionAutoFillCellView.nib (339x44)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 339
    implicitHeight: 44
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string username: "user@example.com"
    property string originText: "From example.com"

    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryColor: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryColor: dark ? "#d2d2d2" : "#404040"

    color: bgColor

    // Original Ambrosia 32x32 metallic silver key emblem
    Canvas {
        id: keyEmblem
        x: 1; y: 6; width: 32; height: 32
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var bowGrad = ctx.createLinearGradient(8, 3, 24, 20)
            bowGrad.addColorStop(0.0, "#ffffff")
            bowGrad.addColorStop(0.55, "#d8d8d8")
            bowGrad.addColorStop(1.0, "#9e9e9e")

            ctx.fillStyle = bowGrad
            ctx.beginPath()
            ctx.arc(16, 11, 7.6, 0, Math.PI * 2)
            ctx.fill()

            // Key shaft & teeth
            var shaftGrad = ctx.createLinearGradient(13, 17, 20, 30)
            shaftGrad.addColorStop(0.0, "#efefef")
            shaftGrad.addColorStop(1.0, "#9a9a9a")
            ctx.fillStyle = shaftGrad
            ctx.beginPath()
            ctx.moveTo(13.6, 17.5)
            ctx.lineTo(18.4, 17.5)
            ctx.lineTo(18.4, 21.0)
            ctx.lineTo(20.6, 22.8)
            ctx.lineTo(18.4, 24.4)
            ctx.lineTo(20.6, 26.4)
            ctx.lineTo(18.0, 29.2)
            ctx.lineTo(16.0, 30.2)
            ctx.lineTo(13.6, 28.4)
            ctx.closePath()
            ctx.fill()

            // Key bow pin hole
            ctx.fillStyle = root.bgColor
            ctx.beginPath()
            ctx.arc(16, 9.2, 2.2, 0, Math.PI * 2)
            ctx.fill()
        }
        Connections {
            target: root
            function onDarkChanged() { keyEmblem.requestPaint() }
        }
    }

    Text {
        x: 34; y: 7; width: 298
        text: root.matchNib ? "user@example.com (do not localize)" : root.username
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryColor
        elide: Text.ElideRight
    }

    Text {
        x: 34; y: 24; width: 298
        text: root.matchNib ? "From example.com (do not localize)" : root.originText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.secondaryColor
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
