// macOS 27.3 Golden Gate ColorSync Utility MFT Tag LUT Table tab pane (MftTag-Table_t0i2-588x384).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 588
    implicitHeight: 384

    property bool isDark: Theme.dark
    property var outputChannels: ["channel", "Channel 1", "Channel 2", "Channel 3"]
    property int outputChannelIndex: 0
    property int selectedChannel: -1
    property var channelValues: [1, 2, 3, 4, 5, 6, 7, 8]
    property var channelEnabled: [true, true, true, true, false, true, true, true]

    signal outputChannelChanged(int index)
    signal channelSelected(int index)
    signal channelValueStepped(int index, int value)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    Text {
        x: 171.5
        y: 10.5
        text: "Graph output values of:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 322
        y: 6
        width: 95
        height: 24
        radius: 6
        color: root.isDark ? "#3b3a3a" : "#efefef"

        Text {
            x: 11.5
            anchors.verticalCenter: parent.verticalCenter
            text: root.outputChannels[root.outputChannelIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }

        Canvas {
            id: outChev
            width: 8
            height: 12
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            property bool dk: root.isDark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = dk ? "#e6e6e6" : "#1f1f1f"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.5); ctx.lineTo(4, 2); ctx.lineTo(6.5, 4.5)
                ctx.moveTo(1.5, 7.5); ctx.lineTo(4, 10); ctx.lineTo(6.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.outputChannelIndex = (root.outputChannelIndex + 1) % root.outputChannels.length
                root.outputChannelChanged(root.outputChannelIndex)
            }
        }
    }

    Text {
        x: 452.5
        y: 38.5
        text: "For input values of:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.QtRendering
    }

    Repeater {
        model: 8
        Item {
            id: chanRow
            required property int index
            readonly property bool stepEnabled: root.channelEnabled[index] !== false
            x: 431.5
            y: 58.5 + index * 26
            width: 140
            height: 24

            Rectangle {
                x: 0
                y: 3.5
                width: 16
                height: 16
                radius: 8
                color: root.selectedChannel === chanRow.index
                       ? (root.isDark ? "#4c4b4b" : "#e2e2e2")
                       : (root.isDark ? "#403f3f" : "#ebebeb")

                Rectangle {
                    visible: root.selectedChannel === chanRow.index
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: root.isDark ? "#e7e7e7" : "#2c2c2c"
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.selectedChannel = chanRow.index
                        root.channelSelected(chanRow.index)
                    }
                }
            }

            Text {
                x: 22.5
                y: 4
                text: "Channel " + (chanRow.index + 1)
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.isDark ? "#fbfbfb" : "#000000"
                renderType: Text.QtRendering

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.selectedChannel = chanRow.index
                        root.channelSelected(chanRow.index)
                    }
                }
            }

            Text {
                x: 92
                y: 4
                width: 23
                horizontalAlignment: Text.AlignRight
                text: String(root.channelValues[chanRow.index])
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.isDark ? "#fbfbfb" : "#000000"
                renderType: Text.QtRendering
            }

            Rectangle {
                x: 120
                y: 0
                width: 20
                height: 24
                radius: 6
                color: chanRow.stepEnabled
                       ? (root.isDark ? "#3b3a3a" : "#efefef")
                       : (root.isDark ? "#302f2f" : "#f7f7f7")

                Rectangle {
                    x: 3.5
                    y: 11.5
                    width: 13
                    height: 1
                    color: chanRow.stepEnabled
                           ? (root.isDark ? "#5b5b5b" : "#d5d5d5")
                           : (root.isDark ? "#525151" : "#dddddd")
                }

                Canvas {
                    id: stepChev
                    anchors.fill: parent
                    property bool dk: root.isDark
                    property bool en: chanRow.stepEnabled
                    onDkChanged: requestPaint()
                    onEnChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        ctx.strokeStyle = en
                            ? (dk ? "#aeaeae" : "#898989")
                            : (dk ? "#626262" : "#c4c4c4")
                        ctx.lineWidth = 1.35
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(6.2, 7.6); ctx.lineTo(10.0, 4.1); ctx.lineTo(13.8, 7.6)
                        ctx.moveTo(6.2, 16.4); ctx.lineTo(10.0, 19.9); ctx.lineTo(13.8, 16.4)
                        ctx.stroke()
                    }
                }

                MouseArea {
                    x: 0; y: 0; width: 20; height: 12
                    enabled: chanRow.stepEnabled
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        var next = root.channelValues.slice()
                        next[chanRow.index] = Math.min(255, next[chanRow.index] + 1)
                        root.channelValues = next
                        root.channelValueStepped(chanRow.index, next[chanRow.index])
                    }
                }

                MouseArea {
                    x: 0; y: 12; width: 20; height: 12
                    enabled: chanRow.stepEnabled
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        var next = root.channelValues.slice()
                        next[chanRow.index] = Math.max(0, next[chanRow.index] - 1)
                        root.channelValues = next
                        root.channelValueStepped(chanRow.index, next[chanRow.index])
                    }
                }
            }
        }
    }
}
