import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Photos Retouch Size Slider — pixel-matched to IPXRetouchTouchBarSliderView-BBBAA77A32-C4EBFEA440-view-564x30 (564x30pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string label: "Size"
    property real value: 0.5
    signal valueEdited(real value)

    width: 564
    height: 30
    implicitWidth: 564
    implicitHeight: 30
    color: dark ? "#5a5959" : "#ffffff"

    Text {
        x: 24
        y: 6.5
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 15
        color: root.dark ? "#fbfbfb" : "#050505"
    }

    Item {
        id: trackArea
        x: 61
        y: 0
        width: 503
        height: 30

        Rectangle {
            x: 0
            y: 12
            width: trackArea.width
            height: 6
            radius: 3
            color: root.dark ? "#6a6969" : "#e6e6e6"
        }

        Rectangle {
            x: 0
            y: 12
            width: Math.max(6, thumb.x + thumb.width / 2)
            height: 6
            radius: 3
            color: root.dark ? "#7f7e7e" : "#c5c5c5"
        }

        Rectangle {
            id: thumb
            x: (trackArea.width - width) * root.value
            y: 7
            width: 20
            height: 16
            radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#dcdcdc"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateFromMouse(mx) {
                var v = Math.max(0, Math.min(1, (mx - thumb.width / 2) / (trackArea.width - thumb.width)))
                root.value = v
                root.valueEdited(v)
            }
            onPressed: function(mouse) { updateFromMouse(mouse.x) }
            onPositionChanged: function(mouse) { if (pressed) updateFromMouse(mouse.x) }
        }
    }
}
