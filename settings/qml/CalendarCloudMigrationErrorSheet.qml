import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    signal tryAgainNowClicked()
    signal tryAgainLaterClicked()

    implicitWidth: 460
    implicitHeight: 138
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component ActionBtn: Rectangle {
        property string label: ""
        signal clicked()
        height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            text: parent.label; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.clicked() }
    }

    // Original Ambrosia sky-blue folder + curved alias badge (20, 20, 64x64)
    Canvas {
        x: 20; y: 20; width: 64; height: 64
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Soft folder drop shadow
            ctx.fillStyle = isDark ? "rgba(0,0,0,0.34)" : "rgba(0,0,0,0.14)"
            ctx.beginPath(); ctx.roundedRect(3, 18, 58, 39, 6, 6); ctx.fill()
            // Back tab
            var tabGrad = ctx.createLinearGradient(0, 8, 0, 22)
            tabGrad.addColorStop(0, "#46b8f3"); tabGrad.addColorStop(1, "#33a4e3")
            ctx.fillStyle = tabGrad
            ctx.beginPath()
            ctx.moveTo(6, 8); ctx.lineTo(20, 8); ctx.quadraticCurveTo(23, 8, 25, 12)
            ctx.lineTo(56, 12); ctx.quadraticCurveTo(61, 12, 61, 17)
            ctx.lineTo(61, 24); ctx.lineTo(3, 24); ctx.lineTo(3, 12); ctx.quadraticCurveTo(3, 8, 6, 8)
            ctx.closePath(); ctx.fill()
            // Front folder face
            var frontGrad = ctx.createLinearGradient(0, 16, 0, 56)
            frontGrad.addColorStop(0, "#74d1fc"); frontGrad.addColorStop(1, "#44b3ec")
            ctx.fillStyle = frontGrad
            ctx.beginPath(); ctx.roundedRect(3, 16, 58, 39, 5, 5); ctx.fill()
            // Top rim specular highlight
            ctx.fillStyle = "rgba(255,255,255,0.28)"
            ctx.fillRect(7, 16.5, 50, 1)
            // Alias circular badge at bottom-left
            ctx.fillStyle = "rgba(0,0,0,0.18)"
            ctx.beginPath(); ctx.arc(10.5, 55.5, 8.2, 0, Math.PI * 2); ctx.fill()
            ctx.fillStyle = "#e6e7e9"
            ctx.beginPath(); ctx.arc(10.5, 54.5, 8.0, 0, Math.PI * 2); ctx.fill()
            ctx.strokeStyle = isDark ? "#333333" : "#b8b9bb"; ctx.lineWidth = 0.7
            ctx.stroke()
            // Curved alias arrow
            ctx.fillStyle = "#181818"
            ctx.beginPath()
            ctx.moveTo(8.0, 59.0)
            ctx.quadraticCurveTo(7.4, 54.5, 11.0, 53.5)
            ctx.lineTo(11.0, 51.4)
            ctx.lineTo(14.5, 54.2)
            ctx.lineTo(11.0, 57.0)
            ctx.lineTo(11.0, 55.0)
            ctx.quadraticCurveTo(9.1, 55.3, 8.8, 59.0)
            ctx.closePath(); ctx.fill()
        }
    }

    Text {
        x: 99; y: 20; width: 344; height: 36
        wrapMode: Text.WordWrap
        text: "Couldn't move your calendars to iCloud because an error occurred."
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        renderType: Text.NativeRendering
    }

    Text {
        x: 99; y: 60; width: 344; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Make sure you're connected to the Internet, and then try again."
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }

    ActionBtn { x: 201; y: 95; width: 111.5; label: "Try Again Now"; onClicked: root.tryAgainNowClicked() }
    ActionBtn { x: 324.5; y: 95; width: 115.5; label: "Try Again Later"; onClicked: root.tryAgainLaterClicked() }
}
