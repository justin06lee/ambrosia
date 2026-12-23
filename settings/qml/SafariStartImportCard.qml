// SafariStartImportCard.qml — macOS 27.3 Safari Start Page Import Browser Data card
// Nib: Safari.framework/StartPageFeatureAvailabilityImportBrowserDataCollectionViewItem (692x394)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 692
    implicitHeight: 394
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool canImport: false
    color: dark ? "#242222" : "#ffffff"

    signal importSettingsClicked()
    signal notNowClicked()

    readonly property color cardFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#343434" : "#eeeeee"
    readonly property color linkInk: dark ? "#3395ff" : "#0168da"

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: root.cardFill
    }

    // Hand-drawn original Ambrosia blue folder glyph (36x36 at x:328 y:48)
    Canvas {
        id: folderIcon
        x: 328; y: 48; width: 36; height: 36
        property bool dk: root.dark
        onDkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Back tab
            ctx.fillStyle = dk ? "#4db8f3" : "#44b0ee"
            ctx.beginPath()
            ctx.moveTo(4, 9)
            ctx.quadraticCurveTo(4, 6.5, 6.5, 6.5)
            ctx.lineTo(13.5, 6.5)
            ctx.quadraticCurveTo(15.2, 6.5, 16.5, 8.2)
            ctx.lineTo(18.0, 10.0)
            ctx.lineTo(30.5, 10.0)
            ctx.quadraticCurveTo(33.0, 10.0, 33.0, 12.5)
            ctx.lineTo(33.0, 16.0)
            ctx.lineTo(4.0, 16.0)
            ctx.closePath()
            ctx.fill()
            // Front body
            var grad = ctx.createLinearGradient(0, 11, 0, 30)
            grad.addColorStop(0, dk ? "#63c8fa" : "#5ac2f6")
            grad.addColorStop(1, dk ? "#38a3eb" : "#339de6")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.moveTo(6.5, 11.0)
            ctx.lineTo(30.5, 11.0)
            ctx.quadraticCurveTo(33.0, 11.0, 33.0, 13.5)
            ctx.lineTo(33.0, 27.5)
            ctx.quadraticCurveTo(33.0, 30.0, 30.5, 30.0)
            ctx.lineTo(6.5, 30.0)
            ctx.quadraticCurveTo(4.0, 30.0, 4.0, 27.5)
            ctx.lineTo(4.0, 13.5)
            ctx.quadraticCurveTo(4.0, 11.0, 6.5, 11.0)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 119; y: 96; width: 454; height: 30
        text: "Import your Settings"
        font.family: Theme.uiFont
        font.pixelSize: 26
        font.weight: Font.Bold
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        visible: root.canImport
        x: 285.5; y: 318; width: 121.5; height: 28; radius: 14
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Import Settings"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.importSettingsClicked()
        }
    }

    Text {
        x: 313.5; y: 358; width: 65; height: 16
        text: "Not Now"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.linkInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        MouseArea {
            anchors.fill: parent
            onClicked: root.notNowClicked()
        }
    }
}
