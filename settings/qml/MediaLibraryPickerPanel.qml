// MediaLibraryPickerPanel — macOS 27.3 Golden Gate Automator.framework/AMMediaPanel.nib (320x488)
// Media Browser panel with 3-segment Audio / Photos / Movies switcher.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 320
    implicitHeight: 488
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property int currentTab: 0
    property var tabs: ["Audio", "Photos", "Movies"]
    signal tabChanged(int index, string name)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    // Segmented control
    Rectangle {
        x: 74; y: 9; width: 172.5; height: 20; radius: 5
        color: root.dark ? "#3b3a3a" : "#efefef"

        // Active pill
        Rectangle {
            x: root.currentTab * 57.5
            y: 0
            width: 57.5
            height: 20
            radius: 5
            color: root.dark ? "#5a5959" : "#d6d6d6"
        }

        // Dividers between inactive segments
        Rectangle {
            visible: root.currentTab !== 0 && root.currentTab !== 1
            x: 57; y: 4.5; width: 1; height: 11
            color: root.dark ? "#717070" : "#c1c1c1"
        }
        Rectangle {
            visible: root.currentTab !== 1 && root.currentTab !== 2
            x: 115; y: 4.5; width: 1; height: 11
            color: root.dark ? "#717070" : "#c1c1c1"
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
                        color: root.dark ? "#e5e5e5" : "#242424"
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
