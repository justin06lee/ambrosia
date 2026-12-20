// AudioStreamFormatTablePane.qml — macOS 27 Audio MIDI Setup sample-rate stream format table view
// Nib: AudioAudioCodec / AACSampleRateStreamFormatsViewController-view-594x438 (594x438)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 594
    implicitHeight: 438
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property var streams: []
    property int selectedIndex: -1
    signal streamSelected(int index)

    readonly property color outerBorderColor: isDark ? "#3e3e3e" : "#eaeaea"
    readonly property color innerBorderColor: isDark ? "#3a3a3a" : "#ededed"

    color: isDark ? "#1e1e1e" : "#ffffff"

    // 2-ring Retina NSScrollView bezel (outer 0.5pt + inner 0.5pt)
    Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; height: 0.5; color: root.outerBorderColor }
    Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 0.5; color: root.outerBorderColor }
    Rectangle { anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 0.5; color: root.outerBorderColor }
    Rectangle { anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 0.5; color: root.outerBorderColor }
    Rectangle { x: 0.5; y: 0.5; width: parent.width - 1; height: 0.5; color: root.innerBorderColor }
    Rectangle { x: 0.5; y: parent.height - 1; width: parent.width - 1; height: 0.5; color: root.innerBorderColor }
    Rectangle { x: 0.5; y: 0.5; width: 0.5; height: parent.height - 1; color: root.innerBorderColor }
    Rectangle { x: parent.width - 1; y: 0.5; width: 0.5; height: parent.height - 1; color: root.innerBorderColor }

    // Header bottom divider
    Rectangle {
        x: 1
        y: 28
        width: parent.width - 2
        height: 1
        color: root.isDark ? "#393939" : "#e5e5e5"
    }

    // Header column separator
    Rectangle {
        x: 185
        y: 7
        width: 1
        height: 16
        color: root.isDark ? "#414141" : "#e5e5e5"
    }

    Text {
        x: 11.5
        y: 8.5
        text: "Stream"
        color: root.isDark ? "#ffffff" : "#272727"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    Text {
        x: 198.5
        y: 8.5
        text: "Stream Format"
        color: root.isDark ? "#ffffff" : "#272727"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    ListView {
        x: 1
        y: 30
        width: parent.width - 2
        height: parent.height - 31
        clip: true
        model: root.streams
        delegate: Rectangle {
            required property int index
            required property var modelData
            width: ListView.view.width
            height: 22
            color: index === root.selectedIndex
                   ? "#007aff"
                   : (index % 2 === 1 ? (root.isDark ? "#242424" : "#f5f5f5") : "transparent")

            Text {
                x: 10.5
                anchors.verticalCenter: parent.verticalCenter
                width: 170
                elide: Text.ElideRight
                text: modelData.stream || ""
                color: index === root.selectedIndex ? "#ffffff" : (root.isDark ? "#fafafa" : "#1d1d1d")
                font.family: Theme.uiFont
                font.pixelSize: 12
            }

            Text {
                x: 197.5
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 208
                elide: Text.ElideRight
                text: modelData.format || ""
                color: index === root.selectedIndex ? "#ffffff" : (root.isDark ? "#fafafa" : "#1d1d1d")
                font.family: Theme.uiFont
                font.pixelSize: 12
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.selectedIndex = index
                    root.streamSelected(index)
                }
            }
        }
    }
}
