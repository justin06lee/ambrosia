import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int currentTab: 0
    property var tabLabels: ["General", "Item 1", "Item 2", "Item 2", "Item 3"]

    implicitWidth: 542
    implicitHeight: 219
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color boxFill: root.dark ? "#2b2929" : "#f7f7f7"
    readonly property color boxBorder: root.dark ? "#454343" : "#ececec"
    readonly property color tabBarFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color tabActiveFill: root.dark ? "#242222" : "#ffffff"
    readonly property color tabText: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Rectangle {
        x: 20
        y: 35
        width: root.width - 40
        height: 120
        radius: 6
        color: root.boxFill
        border.width: 0.5
        border.color: root.boxBorder
    }

    Rectangle {
        id: tabBar
        x: 100
        y: 23.5
        width: 342.5
        height: 24
        radius: 6
        color: root.tabBarFill

        readonly property var centers: [37.75, 108.25, 175.0, 242.0, 309.0]
        readonly property var segX: [2, 74.5, 141.5, 208.5, 275.5]
        readonly property var segW: [71.5, 66.0, 66.0, 66.0, 65.0]

        Rectangle {
            x: tabBar.segX[root.currentTab]
            y: 2
            width: tabBar.segW[root.currentTab]
            height: 20
            radius: 5
            color: root.tabActiveFill
        }

        Repeater {
            model: root.tabLabels

            Item {
                required property int index
                required property string modelData

                x: tabBar.segX[index]
                y: 0
                width: tabBar.segW[index]
                height: tabBar.height

                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -0.5
                    visible: !(root.matchNib && index === 0)
                    text: modelData
                    color: root.tabText
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Normal
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.currentTab = index
                }
            }
        }
    }
}
