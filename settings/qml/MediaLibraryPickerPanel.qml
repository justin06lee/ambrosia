// MediaLibraryPickerPanel — macOS 26 AMMediaPanel-win-320x488
// Media Browser panel with 3-segment Audio / Photos / Movies switcher.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 320
    implicitHeight: 488
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property int currentTab: 0
    property var tabs: ["Audio", "Photos", "Movies"]
    signal tabChanged(int index, string name)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    // Segmented control
    Rectangle {
        x: 74; y: 9; width: 172.5; height: 20; radius: 5
        color: root.isDark ? "#303030" : "#e3e3e3"

        // Active pill
        Rectangle {
            x: root.currentTab * 57.5
            y: 0
            width: 57.5
            height: 20
            radius: 5
            color: root.isDark ? "#4a4a4a" : "#c7c7c7"
        }

        // Dividers between inactive segments
        Rectangle {
            visible: root.currentTab !== 0 && root.currentTab !== 1
            x: 57; y: 4.5; width: 1; height: 11
            color: root.isDark ? "#646464" : "#adadad"
        }
        Rectangle {
            visible: root.currentTab !== 1 && root.currentTab !== 2
            x: 115; y: 4.5; width: 1; height: 11
            color: root.isDark ? "#646464" : "#adadad"
        }

        Row {
            anchors.fill: parent
            Repeater {
                model: root.tabs
                Item {
                    width: 57.5; height: 20
                    Text {
                        anchors.centerIn: parent
                        text: modelData
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: root.isDark ? "#fafafa" : "#060606"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            root.currentTab = index
                            root.tabChanged(index, modelData)
                        }
                    }
                }
            }
        }
    }
}
