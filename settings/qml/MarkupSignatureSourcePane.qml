// macOS 26 Preview / AnnotationKit ▸ Signature Capture Source switcher pane.
// Pixel-matched against macOS 26 AKSignatureCaptureView-view-381x379 (381×379 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 381
    implicitHeight: 379
    width: implicitWidth
    height: implicitHeight

    property int selectedSource: 0 // 0 = Trackpad, 1 = Camera, 2 = iPad or iPhone

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color trackFill: dark ? "#303030" : "#e3e3e3"
    readonly property color activeFill: dark ? "#4a4a4a" : "#c7c7c7"
    readonly property color sepColor: dark ? "#646464" : "#adadad"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // 3-way segmented source bar (x:32.5 y:10 w:316.5 h:24)
    Rectangle {
        id: segBar
        x: 32.5
        y: 10
        width: 316.5
        height: 24
        radius: 6
        color: root.trackFill

        // Active segment highlight pill
        Rectangle {
            x: root.selectedSource * 105.5
            y: 0
            width: 105.5
            height: 24
            radius: 6
            color: root.activeFill
        }

        // Divider 1 (between seg 0 & 1 when neither is selected)
        Rectangle {
            visible: root.selectedSource === 2
            x: 105.5
            y: 5
            width: 1
            height: 14
            color: root.sepColor
        }

        // Divider 2 (between seg 1 & 2 when seg 0 is selected -> abs x = 243.5)
        Rectangle {
            visible: root.selectedSource === 0
            x: 211
            y: 5
            width: 1
            height: 14
            color: root.sepColor
        }

        Repeater {
            model: ["Trackpad", "Camera", "iPad or iPhone"]
            Item {
                required property string modelData
                required property int index
                x: index * 105.5
                y: 0
                width: 105.5
                height: 24
                Text {
                    anchors.centerIn: parent
                    text: modelData
                    color: root.textColor
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedSource = index
                }
            }
        }
    }
}
