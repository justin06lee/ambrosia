// macOS 26 VoiceOver Utility Web Rotor tab pane (Web-WebRotorTab-WebRotor_t0i0-546x370).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 546
    implicitHeight: 370

    property bool isDark: Theme.dark
    property var rotorItems: []
    property int selectedIndex: -1

    signal itemToggled(int index, bool enabled)
    signal itemReordered(int fromIndex, int toIndex)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 20
        y: 25.5
        width: 506
        horizontalAlignment: Text.AlignHCenter
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        text: "Select a checkbox to enable or disable an item. To reorder the items, use ⌘↑ and\n⌘↓."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 108
        y: 65
        width: 330
        height: 244
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3e3e3e" : "#eaeaea"

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27

            Text {
                x: 10.5
                anchors.verticalCenter: parent.verticalCenter
                text: "Item Order"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.isDark ? "#e3e3e3" : "#262626"
                renderType: Text.QtRendering
            }

            Rectangle {
                x: 282
                y: 6
                width: 1
                height: 16
                radius: 0.5
                color: root.isDark ? "#414141" : "#e5e5e5"
            }
        }

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.isDark ? "#393939" : "#e5e5e5"
        }

        Rectangle {
            visible: root.isDark
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: "#343434"
        }

        ListView {
            x: 1
            y: 30
            width: parent.width - 2
            height: parent.height - 31
            clip: true
            model: root.rotorItems
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 22
                color: root.selectedIndex === index ? Theme.accent : "transparent"

                Rectangle {
                    id: chk
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14
                    height: 14
                    radius: 3.5
                    color: modelData.enabled ? (root.isDark ? "#484848" : "#e2e2e2")
                                             : (root.isDark ? "#3d3d3d" : "#ebebeb")

                    Canvas {
                        id: chkMark
                        anchors.fill: parent
                        visible: !!modelData.enabled
                        property bool dk: root.isDark
                        onDkChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            ctx.strokeStyle = dk ? "#efefef" : "#222222"
                            ctx.lineWidth = 1.6
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"
                            ctx.beginPath()
                            ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.5, 4.2)
                            ctx.stroke()
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.itemToggled(index, !modelData.enabled)
                    }
                }

                Text {
                    x: 30
                    width: parent.width - 40
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: modelData.title || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: root.selectedIndex === index ? "#ffffff" : (root.isDark ? "#fbfbfb" : "#000000")
                    renderType: Text.QtRendering
                }

                MouseArea {
                    x: 28
                    width: parent.width - 28
                    height: parent.height
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }
}
