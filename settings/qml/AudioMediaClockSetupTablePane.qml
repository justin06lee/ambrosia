// AudioMediaClockSetupTablePane.qml — AVB/network audio media clock source setup table
// Reference: macOS 27 AACEntitiesSetupMediaClockViewController-view-519x56
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 519
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight

    property var rows: []
    property int selectedIndex: -1
    signal rowSelected(int index)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#ffffff"
    readonly property color outerBorderColor: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color innerBorderColor: dark ? "#3a3a3a" : "#ededed"
    readonly property color headerSepColor: dark ? "#393939" : "#e5e5e5"
    readonly property color headerShadowColor: dark ? "#343434" : "#eaeaea"
    readonly property color colDivColor: dark ? "#414141" : "#e5e5e5"
    readonly property color headerTextColor: dark ? "#fafafa" : "#060606"
    readonly property color rowTextColor: dark ? "#e5e5e5" : "#1d1d1d"
    readonly property color selRowBg: dark ? "#2a4a7a" : "#0a60ff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor

        // 2-ring Retina NSScrollView bezel (outer 0.5pt + inner 0.5pt)
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; height: 0.5; color: root.outerBorderColor }
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 0.5; color: root.outerBorderColor }
        Rectangle { anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 0.5; color: root.outerBorderColor }
        Rectangle { anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 0.5; color: root.outerBorderColor }
        Rectangle { x: 0.5; y: 0.5; width: parent.width - 1; height: 0.5; color: root.innerBorderColor }
        Rectangle { x: 0.5; y: parent.height - 1; width: parent.width - 1; height: 0.5; color: root.innerBorderColor }
        Rectangle { x: 0.5; y: 0.5; width: 0.5; height: parent.height - 1; color: root.innerBorderColor }
        Rectangle { x: parent.width - 1; y: 0.5; width: 0.5; height: parent.height - 1; color: root.innerBorderColor }

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.headerSepColor
        }

        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: root.headerShadowColor
        }

        Rectangle {
            x: 183
            y: 7
            width: 1
            height: 16
            color: root.colDivColor
        }

        Rectangle {
            x: 390
            y: 7
            width: 1
            height: 16
            color: root.colDivColor
        }

        Text {
            x: 11
            y: 8
            text: "Clock Type"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.headerTextColor
        }

        Text {
            x: 196
            y: 8
            text: "Entity"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.headerTextColor
        }

        Text {
            x: 403
            y: 8
            text: "Clock Source"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.headerTextColor
        }

        ListView {
            x: 1
            y: 30
            width: parent.width - 2
            height: parent.height - 31
            clip: true
            model: root.rows
            delegate: Rectangle {
                required property var modelData
                required property int index
                width: ListView.view.width
                height: 22
                color: index === root.selectedIndex ? root.selRowBg : "transparent"

                Text {
                    x: 10
                    width: 166
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.clockType || ""
                    elide: Text.ElideRight
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: index === root.selectedIndex ? "#ffffff" : root.rowTextColor
                }

                Text {
                    x: 195
                    width: 188
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.entity || ""
                    elide: Text.ElideRight
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: index === root.selectedIndex ? "#ffffff" : root.rowTextColor
                }

                Text {
                    x: 402
                    width: parent.width - 412
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.clockSource || ""
                    elide: Text.ElideRight
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: index === root.selectedIndex ? "#ffffff" : root.rowTextColor
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedIndex = index
                        root.rowSelected(index)
                    }
                }
            }
        }
    }
}
