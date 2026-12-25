// macOS 27.3 iCloud Look Me Up By Email apps tab pane (AOSUI / MMMobileDocumentsTable.nib, 501x355).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 501
    implicitHeight: 355
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var apps: []
    signal appToggled(int index, bool enabled)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 8
        y: 3.5
        width: 485
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        text: "Apps that allow other people to look you up by your Apple Account will\nappear here:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#e3e2e2" : "#212121"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 8
        y: 43
        width: 485
        height: 304
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: parent.height - 2
            clip: true

            Repeater {
                model: 8
                Rectangle {
                    required property int index
                    x: 0
                    y: index * 42
                    width: parent.width
                    height: 42
                    color: (index % 2 === 0)
                           ? (root.dark ? "#1e1e1e" : "#ffffff")
                           : (root.dark ? "#2c2c2c" : "#f4f5f5")
                }
            }

            ListView {
                anchors.fill: parent
                clip: true
                model: root.apps
                delegate: Item {
                    required property int index
                    required property var modelData
                    width: ListView.view.width
                    height: 42

                    Rectangle {
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        radius: 4
                        color: modelData.enabled
                               ? (root.dark ? "#434141" : "#dbdbdb")
                               : (root.dark ? "#393838" : "#e6e6e6")

                        Canvas {
                            id: lkuTick
                            anchors.fill: parent
                            visible: !!modelData.enabled
                            property bool dk: root.dark
                            onDkChanged: requestPaint()
                            onPaint: {
                                var ctx = getContext("2d")
                                if (!ctx) return
                                ctx.reset()
                                ctx.strokeStyle = dk ? "#e3e2e2" : "#212121"
                                ctx.lineWidth = 1.7
                                ctx.lineCap = "round"
                                ctx.lineJoin = "round"
                                ctx.beginPath()
                                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.0, 4.8)
                                ctx.stroke()
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.appToggled(index, !modelData.enabled)
                        }
                    }

                    Text {
                        x: 42
                        width: parent.width - 54
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        text: modelData.name || ""
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.variableAxes: ({ opsz: 13 })
                        color: root.isDark ? "#fbfbfb" : "#000000"
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }
}
