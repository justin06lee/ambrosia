import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import Ambrosia

// A screenshot just taken, small: the picture inside a white edge, a shadow
// under it, as a Mac floats one in the screen's corner. Only the picture:
// Screenshot.qml takes the shot, shows this and opens what is clicked.
Item {
    id: thumb

    property url source
    property bool hovered: false

    // The picture keeps its shape inside the box the tokens give it; until
    // it is read, the box.
    readonly property real box: Theme.size.screenshot.height / Theme.size.screenshot.width
    readonly property real shape: picture.status === Image.Ready && picture.implicitWidth > 0
        ? picture.implicitHeight / picture.implicitWidth : box
    // Crisp 3 pt matte white border like macOS 26's floating screenshot card.
    readonly property real frameWidth: 3

    implicitWidth: Math.round(shape > box ? Theme.size.screenshot.height / shape : Theme.size.screenshot.width)
    implicitHeight: Math.round(shape > box ? Theme.size.screenshot.height : Theme.size.screenshot.width * shape)
    width: implicitWidth
    height: implicitHeight
    Accessible.role: Accessible.Button
    Accessible.name: Tr.t("Screenshot Preview")
    scale: (!Settings.reduceMotion && hovered) ? 1.02 : 1.0
    Behavior on scale {
        NumberAnimation { duration: Settings.reduceMotion ? 0 : 140; easing.type: Easing.OutCubic }
    }

    Repeater {
        model: Theme.color.shadow.panel.layers

        RectangularShadow {
            required property var modelData
            x: modelData.x
            y: modelData.y + 2
            width: thumb.width
            height: thumb.height
            radius: Theme.size.screenshot.radius
            blur: modelData.blur * 1.15
            color: Qt.alpha(Theme.color.shadow.panel.color, Math.min(0.45, modelData.opacity * 1.15))
        }
    }
    // The edge is crisp white in light and dark, framed by a delicate outer
    // hairline so the card reads cleanly on bright Light wallpapers too.
    ClippingRectangle {
        anchors.fill: parent
        radius: Theme.size.screenshot.radius
        color: "#ffffff"

        ClippingRectangle {
            anchors.fill: parent
            anchors.margins: thumb.frameWidth
            radius: Math.max(2, Theme.size.screenshot.radius - thumb.frameWidth)
            color: "transparent"

            Image {
                id: picture
                anchors.fill: parent
                source: thumb.source
                // A big picture, shown small: read at the size it is shown.
                sourceSize.width: 2 * Theme.size.screenshot.width
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
            }
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: Theme.size.screenshot.radius
        color: "transparent"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders) ? Qt.rgba(0, 0, 0, 0.52) : Qt.rgba(0, 0, 0, 0.24)
    }
}
