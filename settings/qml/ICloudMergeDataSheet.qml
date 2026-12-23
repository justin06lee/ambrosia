// ICloudMergeDataSheet.qml — macOS 27.3 iCloud Merge Data confirmation sheet
// Nib: iCloudSwiftUIPlugin.bundle/iCloudAccountSetup.nib (468x131)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 468
    implicitHeight: 131
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib ? "<DNL>Merge %@ with iCloud?" : "Merge Data with Cloud?"
    property string bodyText: matchNib
                              ? "<DNL>Your information on this Mac will be uploaded and merged with %@ stored in iCloud."
                              : "Your local information on this computer will be uploaded and merged with data stored in your cloud account."
    property string secondaryLabel: matchNib ? "<DNL>" : "Don't Merge"
    property string primaryLabel: matchNib ? "<DNL>" : "Merge"

    signal secondaryClicked()
    signal primaryClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    // Original Ambrosia 64x64 white rounded-square cloud badge
    Canvas {
        id: cloudEmblem
        x: 20; y: 21; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()

            // Crisp white app tile
            ctx.fillStyle = "#ffffff"
            ctx.strokeStyle = root.dark ? "rgba(0,0,0,0.22)" : "rgba(0,0,0,0.08)"
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(3.5, 3.5, 57.0, 57.0, 12.0, 12.0)
            ctx.fill()
            ctx.stroke()

            // Layered sky-to-azure cloud silhouette
            var grad = ctx.createLinearGradient(14, 18, 48, 48)
            grad.addColorStop(0.0, "#63d2ff")
            grad.addColorStop(0.55, "#2ea2ff")
            grad.addColorStop(1.0, "#1e7eff")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.arc(23.5, 36.5, 9.5, Math.PI * 0.5, Math.PI * 1.48)
            ctx.arc(34.5, 29.0, 11.8, Math.PI * 1.05, Math.PI * 1.92)
            ctx.arc(43.8, 37.0, 8.8, Math.PI * 1.45, Math.PI * 0.5)
            ctx.closePath()
            ctx.fill()

            // Translucent inner puff highlight
            var hi = ctx.createLinearGradient(16, 28, 34, 46)
            hi.addColorStop(0.0, "rgba(255,255,255,0.42)")
            hi.addColorStop(1.0, "rgba(255,255,255,0.0)")
            ctx.fillStyle = hi
            ctx.beginPath()
            ctx.arc(24.0, 36.5, 8.8, 0, Math.PI * 2)
            ctx.fill()
        }
        Connections {
            target: root
            function onDarkChanged() { cloudEmblem.requestPaint() }
        }
    }

    Text {
        x: 102; y: 20; width: 348
        text: root.headingText
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Bold
        color: root.labelColor
    }

    Text {
        x: 102; y: 45; width: 348
        text: root.bodyText
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        color: root.labelColor
    }

    Rectangle {
        x: 303; y: 87; width: 66.5; height: 24; radius: 6
        color: secMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: root.secondaryLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: secMa
            anchors.fill: parent
            onClicked: root.secondaryClicked()
        }
    }

    Rectangle {
        x: 381.5; y: 87; width: 66.5; height: 24; radius: 6
        color: priMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: root.primaryLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: priMa
            anchors.fill: parent
            onClicked: root.primaryClicked()
        }
    }
}
