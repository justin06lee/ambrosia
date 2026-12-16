import QtQuick
import Ambrosia
import Settings

// General › Storage: the disk's use, what takes it, sized in the background at
// the lowest priority while the page shows. Left out: All Volumes…, iCloud and
// the other Recommendations, each row's ⓘ, Apple's other categories, and the
// help button. Empty Trash Automatically is KDE's own setting, after 30 days.
Page {
    id: page

    readonly property var colors: [Theme.color.palette.red, Theme.color.palette.orange, Theme.color.palette.yellow, Look.dark ? "#767574" : "#989898"]
    readonly property var glyphs: ["general", "storage", "storage", "general"]
    readonly property var tints: ["gray", "gray", "gray", "gray"]
    Component.onCompleted: Storage.start()
    Component.onDestruction: Storage.stop()

    Box {
        Item {
            width: parent.width
            height: 87.5
            Label {
                x: Look.boxPadding
                y: 12
                text: Storage.volume
            }
            Label {
                x: parent.width - Look.boxPadding - width
                y: 12
                text: Storage.usedText
                color: Theme.color.label.secondary
            }
            Rectangle {
                id: bar
                x: Look.boxPadding
                y: 40
                width: parent.width - 2 * x
                height: 21
                radius: 4
                clip: true
                color: Look.dark ? "#504f4d" : "#dbdbdb"
                // Immediate used-space bar fill even while categories are still calculating
                Rectangle {
                    visible: Storage.total > 0 && Storage.used > 0
                    width: Math.min(bar.width, Math.max(4, bar.width * Storage.used / Storage.total))
                    height: bar.height
                    topLeftRadius: bar.radius
                    bottomLeftRadius: bar.radius
                    topRightRadius: width >= bar.width - 1 ? bar.radius : 0
                    bottomRightRadius: width >= bar.width - 1 ? bar.radius : 0
                    color: Look.dark ? "#767574" : "#989898"
                }
                Row {
                    Repeater {
                        model: Storage.categories
                        Rectangle {
                            required property var modelData
                            required property int index
                            visible: modelData.bytes > 0 && Storage.total > 0
                            width: Math.max(3, bar.width * modelData.bytes / Storage.total)
                            height: bar.height
                            topLeftRadius: index === 0 ? bar.radius : 0
                            bottomLeftRadius: index === 0 ? bar.radius : 0
                            color: page.colors[index]
                            Rectangle {
                                visible: parent.width > 4
                                anchors.right: parent.right
                                width: 1
                                height: parent.height
                                color: Look.box
                            }
                        }
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    radius: bar.radius
                    color: "transparent"
                    border.width: 0.5
                    border.color: Look.dark ? "#4c4b4a" : "#cfcfcf"
                }
            }
            Row {
                x: Look.boxPadding
                y: 66
                spacing: 14
                Repeater {
                    model: Storage.categories
                    Row {
                        required property var modelData
                        required property int index
                        spacing: 5
                        Rectangle {
                            y: 3.5
                            width: 8
                            height: 8
                            radius: 4
                            color: page.colors[parent.index]
                        }
                        Label {
                            text: parent.modelData.name
                            style: Theme.text.caption
                            color: Theme.color.label.secondary
                        }
                    }
                }
            }
        }
    }

    SectionHeading { text: qsTr("Recommendations") }
    Box {
        Item {
            width: parent.width
            height: 54
            PaneIcon {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                size: 28
                glyph: "storage"
                tint: "gray"
            }
            Column {
                x: Look.boxPadding + 28 + 10
                width: parent.width - x - Look.boxPadding - trashSwitch.width - 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1
                Label { text: qsTr("Empty Trash Automatically") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    text: qsTr("Erase items that have been in the Trash for more than 30 days.")
                }
            }
            Switch {
                id: trashSwitch
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Storage.emptyTrash
                onToggled: Storage.emptyTrash = !Storage.emptyTrash
            }
        }
    }

    Box {
        Repeater {
            model: Storage.categories
            Item {
                required property var modelData
                required property int index
                width: parent.width
                height: Look.navRow
                PaneIcon {
                    x: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    size: 22
                    glyph: page.glyphs[index] ?? "storage"
                    tint: page.tints[index] ?? "gray"
                }
                Label {
                    x: Look.boxPadding + 22 + 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name
                }
                Label {
                    x: parent.width - Look.boxPadding - width
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.color.label.secondary
                    text: modelData.text
                }
            }
        }
    }
}
