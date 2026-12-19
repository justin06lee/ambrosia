// macOS 26 AppKit Font Panel 4-column browser (NSFontPanel-view-715x423).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 715
    implicitHeight: 423

    property bool isDark: Theme.dark
    property string previewTitle: "Font Preview"
    property int fontSize: 24
    property int minSize: 9
    property int maxSize: 144
    property var collections: []
    property var typefaces: []
    property var styles: []
    signal addCollectionRequested()
    signal removeCollectionRequested()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    // Top preview title strip
    Rectangle {
        x: 0; y: 0; width: parent.width; height: 18
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 1
            text: root.previewTitle
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.DemiBold
            color: root.isDark ? "#dfdfdf" : "#000000"
            renderType: Text.QtRendering
        }
    }

    // Column header bar
    Item {
        x: 0; y: 18; width: parent.width; height: 21.5

        Text {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            text: "Collection"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        // + and - buttons in Collection header
        Item {
            x: 169; y: 3; width: 16; height: 16
            Canvas {
                id: plusIcon
                anchors.fill: parent
                property bool darkMode: root.isDark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.isDark ? "#717171" : "#8e8e8e"
                    ctx.lineWidth = 1.4
                    ctx.beginPath()
                    ctx.moveTo(3, 8); ctx.lineTo(13, 8)
                    ctx.moveTo(8, 3); ctx.lineTo(8, 13)
                    ctx.stroke()
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.addCollectionRequested()
            }
        }

        Item {
            x: 191; y: 3; width: 14; height: 16
            Rectangle {
                x: 3; y: 7.5; width: 7; height: 1
                color: root.isDark ? "#555555" : "#bbbbbb"
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.removeCollectionRequested()
            }
        }

        Text {
            x: 220; anchors.verticalCenter: parent.verticalCenter
            text: "Typeface"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Text {
            x: 432; anchors.verticalCenter: parent.verticalCenter
            text: "Style"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Text {
            x: 644; anchors.verticalCenter: parent.verticalCenter
            text: "Size"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
    }

    // Header bottom divider
    Rectangle {
        x: 0; y: 39.5; width: parent.width; height: root.isDark ? 1 : 0.5
        color: root.isDark ? "#393939" : "#e5e5e5"
    }
    Rectangle {
        visible: !root.isDark
        x: 0; y: 40.0; width: parent.width; height: 0.5
        color: "#dddddd"
    }
    Rectangle {
        visible: !root.isDark
        x: 0; y: 40.5; width: parent.width; height: 0.5
        color: "#f6f6f6"
    }

    // Vertical column dividers
    Repeater {
        model: [211.5, 423.5, 635.5]
        delegate: Item {
            required property real modelData
            Rectangle {
                visible: !root.isDark
                x: parent.modelData - 0.5
                y: 41
                width: 0.5
                height: root.height - 41
                color: "#f6f6f6"
            }
            Rectangle {
                x: parent.modelData
                y: 22
                width: 0.5
                height: root.height - 22
                color: root.isDark ? "#393939" : "#dddddd"
            }
        }
    }

    // Size numeric input cell
    Item {
        x: 636; y: 40.5; width: 79; height: 16.5

        TextInput {
            anchors.fill: parent
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            text: String(root.fontSize)
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
            onEditingFinished: {
                var n = parseInt(text, 10)
                if (!isNaN(n)) root.fontSize = Math.max(root.minSize, Math.min(root.maxSize, n))
            }
        }
    }

    Rectangle {
        x: 636; y: 57; width: 79; height: 0.5
        color: root.isDark ? "#393939" : "#dddddd"
    }
    Rectangle {
        visible: !root.isDark
        x: 636; y: 57.5; width: 79; height: 0.5
        color: "#f6f6f6"
    }

    // Vertical size slider
    Item {
        id: vSlider
        x: 688; y: 66; width: 22; height: 348
        property real norm: Math.max(0, Math.min(1, (root.fontSize - root.minSize) / (root.maxSize - root.minSize)))
        property real thumbCenterY: 173

        // Upper track
        Rectangle {
            x: 8; y: 0; width: 6; height: parent.height; radius: 3
            color: root.isDark ? "#343434" : "#e6e6e6"
        }
        // Lower active track
        Rectangle {
            x: 8
            y: parent.thumbCenterY
            width: 6
            height: parent.height - parent.thumbCenterY
            radius: 3
            color: root.isDark ? "#515151" : "#c5c5c5"
        }
        // Thumb knob
        Rectangle {
            x: 3
            y: parent.thumbCenterY - 9.5
            width: 16
            height: 19
            radius: 8
            color: "#ffffff"
            border.width: root.isDark ? 0 : 0.5
            border.color: "#dcdcdc"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onPressed: function(m) { updateFromY(m.y) }
            onPositionChanged: function(m) { if (pressed) updateFromY(m.y) }
            function updateFromY(my) {
                var clamped = Math.max(10, Math.min(vSlider.height - 10, my))
                vSlider.thumbCenterY = clamped
                var ratio = 1.0 - (clamped - 10) / (vSlider.height - 20)
                root.fontSize = Math.round(root.minSize + ratio * (root.maxSize - root.minSize))
            }
        }
    }
}
