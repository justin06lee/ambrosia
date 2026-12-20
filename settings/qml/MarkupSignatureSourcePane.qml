// macOS 27.3 Golden Gate Preview / AnnotationKit ▸ Signature Capture Source switcher pane.
// Pixel-matched against macOS 27.3 AKSignatureCaptureView.nib (512×475 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 512
    implicitHeight: 475
    width: implicitWidth
    height: implicitHeight

    property int selectedSource: 0 // 0 = Trackpad, 1 = Camera, 2 = iPad or iPhone

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e5e5e5" : "#242424"
    readonly property color trackFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color activeFill: dark ? "#5a5959" : "#d6d6d6"
    readonly property color sepColor: dark ? "#717070" : "#c1c1c1"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // 3-way segmented source bar (x:98 y:10 w:316.5 h:24)
    Rectangle {
        id: segBar
        x: 98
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
            y: 5.5
            width: 1
            height: 13
            color: root.sepColor
        }

        // Divider 2 (between seg 1 & 2 when seg 0 is selected -> abs x = 309.0)
        Rectangle {
            visible: root.selectedSource === 0
            x: 211
            y: 5.5
            width: 1
            height: 13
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
