import QtQuick
import Ambrosia

// Finder Edit ▸ Show Clipboard window content view, pixel-matched to
// live macOS 27.3 Golden Gate Finder's Clipboard window (488×333 pt).
Rectangle {
    id: root

    implicitWidth: 488
    implicitHeight: 333
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#ffffff"

    property bool dark: Theme.dark
    property string clipText: ""
    property string clipImageUrl: ""
    property string statusText: ""

    readonly property color sepColor: dark ? "#41403f" : "#e8e8e8"
    readonly property color footerFill: dark ? "#232221" : "#ffffff"
    readonly property color bodyInk: dark ? "#ffffff" : "#000000"
    readonly property color statusInk: dark ? "#e1e1e1" : "#262626"

    // Clipboard preview area (0..height - 20.5)
    Flickable {
        x: 0; y: 0
        width: root.width
        height: root.height - 20.5
        contentWidth: width
        contentHeight: Math.max(height, clipBody.implicitHeight + 8)
        clip: true

        Text {
            id: clipBody
            x: 5; y: -0.5; width: parent.width - 10
            visible: root.clipText.length > 0 && root.clipImageUrl.length === 0
            text: root.clipText
            textFormat: Text.PlainText
            color: root.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.letterSpacing: Theme.trackingFor(12, text)
            font.variableAxes: Theme.axesFor(12, root.dark)
            renderType: Text.NativeRendering
            wrapMode: Text.Wrap
        }
        Image {
            anchors.centerIn: parent
            width: Math.min(implicitWidth, parent.width - 16)
            height: Math.min(implicitHeight, parent.height - 16)
            visible: root.clipImageUrl.length > 0
            source: root.clipImageUrl
            fillMode: Image.PreserveAspectFit
            mipmap: true
        }
    }

    // 20.5 pt footer status bar
    Rectangle {
        x: 0; y: root.height - 20.5
        width: root.width
        height: 20.5
        color: root.footerFill

        Rectangle {
            x: 0; y: 0; width: parent.width; height: 1
            color: root.sepColor
        }

        Text {
            x: 13.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            width: parent.width - 27
            visible: root.statusText.length > 0
            text: root.statusText
            textFormat: Text.PlainText
            color: root.statusInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, root.dark)
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }
}
