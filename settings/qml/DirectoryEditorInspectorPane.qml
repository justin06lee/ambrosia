// macOS 26 Directory Utility Directory Editor Inspector tab pane (DefaultDirEditorPlugin-Inspector_t0i0-498x439).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 498
    implicitHeight: 439

    property bool isDark: Theme.dark
    property var attributes: []
    property int selectedIndex: -1
    property int viewMode: -1 // 0=Text, 1=Data, 2=PList, 3=Image
    property string detailText: ""

    signal addAttributeRequested()
    signal removeAttributeRequested(int index)
    signal viewModeSelected(int mode)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    // Header
    Item {
        x: 0; y: 0; width: parent.width; height: 27

        Text {
            x: 29.5; anchors.verticalCenter: parent.verticalCenter
            text: "Name"
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
            color: root.isDark ? "#e3e3e3" : "#262626"
            renderType: Text.QtRendering
        }
        Rectangle { x: 204; y: 6; width: 1; height: 16; radius: 0.5; color: root.isDark ? "#414141" : "#e5e5e5" }

        Text {
            x: 210.5; anchors.verticalCenter: parent.verticalCenter
            text: "Value"
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
            color: root.isDark ? "#e3e3e3" : "#262626"
            renderType: Text.QtRendering
        }
        Rectangle { x: 455; y: 6; width: 1; height: 16; radius: 0.5; color: root.isDark ? "#414141" : "#e5e5e5" }
    }

    Rectangle { x: 0; y: 27; width: parent.width; height: 1; color: root.isDark ? "#393939" : "#e5e5e5" }
    Rectangle { visible: root.isDark; x: 0; y: 28; width: parent.width; height: 0.5; color: "#343434" }

    // 5 inset rounded zebra pills
    Repeater {
        model: 5
        Rectangle {
            required property int index
            x: 10
            y: 50 + index * 34
            width: 478
            height: 17
            radius: 6
            color: root.isDark ? "#2d2d2d" : "#f4f5f5"
        }
    }

    // + | - segmented pill
    Rectangle {
        x: 8; y: 213; width: 44; height: 20; radius: 5
        color: root.isDark ? "#363636" : "#efefef"

        Rectangle { x: 21.5; y: 3.5; width: 1; height: 13; color: root.isDark ? "#717171" : "#c1c1c1" }

        Canvas {
            id: pmGlyphs
            anchors.fill: parent
            property bool dk: root.isDark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = dk ? "#e4e4e4" : "#303030"
                ctx.lineWidth = 1.25; ctx.lineCap = "round"
                // +
                ctx.beginPath()
                ctx.moveTo(11.0, 6.0); ctx.lineTo(11.0, 14.0)
                ctx.moveTo(7.0, 10.0); ctx.lineTo(15.0, 10.0)
                ctx.stroke()
                // -
                ctx.beginPath()
                ctx.moveTo(29.0, 10.0); ctx.lineTo(37.0, 10.0)
                ctx.stroke()
            }
        }

        MouseArea { x: 0; y: 0; width: 22; height: 20; cursorShape: Qt.PointingHandCursor; onClicked: root.addAttributeRequested() }
        MouseArea { x: 22; y: 0; width: 22; height: 20; cursorShape: Qt.PointingHandCursor; onClicked: root.removeAttributeRequested(root.selectedIndex) }
    }

    // Text | Data | PList | Image segmented pill
    Rectangle {
        id: modeSeg
        x: 72; y: 213; width: 148; height: 20; radius: 5
        color: root.isDark ? "#363636" : "#efefef"
        readonly property var labels: ["Text", "Data", "PList", "Image"]
        readonly property var xs: [0, 32, 64, 96, 148]

        Repeater {
            model: 4
            Item {
                required property int index
                x: modeSeg.xs[index]
                y: 0
                width: modeSeg.xs[index + 1] - modeSeg.xs[index]
                height: 20

                Rectangle {
                    visible: root.viewMode === index
                    anchors.fill: parent
                    radius: (index === 0 || index === 3) ? 5 : 0
                    color: Theme.accent
                }

                Text {
                    anchors.centerIn: parent
                    text: modeSeg.labels[index]
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.viewMode === index ? "#ffffff" : (root.isDark ? "#e6e6e6" : "#1f1f1f")
                    renderType: Text.QtRendering
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.viewMode = index
                        root.viewModeSelected(index)
                    }
                }
            }
        }

        Rectangle { x: 32; y: 3.5; width: 1; height: 13; color: root.isDark ? "#717171" : "#c1c1c1" }
        Rectangle { x: 64; y: 3.5; width: 1; height: 13; color: root.isDark ? "#717171" : "#c1c1c1" }
        Rectangle { x: 96; y: 3.5; width: 1; height: 13; color: root.isDark ? "#717171" : "#c1c1c1" }
    }

    Rectangle { x: 0; y: 242; width: parent.width; height: 1; color: root.isDark ? "#3e3e3e" : "#eaeaea" }

    TextEdit {
        x: 10; y: 250; width: parent.width - 20; height: parent.height - 258
        wrapMode: TextEdit.Wrap
        text: root.detailText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.QtRendering
        onTextChanged: root.detailText = text
    }
}
