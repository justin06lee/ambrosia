// AudioEntityConfigurationsTablePane.qml — AVB/Audio entity configurations 2-column table pane
// Reference: macOS 27.3 Golden Gate AACEntitiesSetupConfigurationsViewController-view-400x321 (400x321)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 400
    implicitHeight: 321
    width: implicitWidth
    height: implicitHeight

    property var rows: [] // [{ entityName, configurationName }]
    property int selectedIndex: -1

    signal rowActivated(int index)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#ffffff"
    readonly property color borderColor: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color borderInnerColor: dark ? "#3a3a3a" : "#ededed"
    readonly property color hdrSepColor: dark ? "#393939" : "#e5e5e5"
    readonly property color hdrSepShadow: dark ? "#343434" : "#eaeaea"
    readonly property color colSepColor: dark ? "#414141" : "#e5e5e5"
    readonly property color textColor: dark ? "#e5e5e5" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
        border.width: 0.5
        border.color: root.borderColor
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            color: "transparent"
            border.width: 0.5
            border.color: root.borderInnerColor
        }
    }

    Item {
        x: 1
        y: 1
        width: parent.width - 2
        height: 27

        Text {
            x: 10
            y: 6
            text: "Entity Name"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.textColor
        }

        Rectangle {
            x: 193
            y: 6
            width: 1
            height: 16
            color: root.colSepColor
        }

        Text {
            x: 206
            y: 6
            text: "Configuration Name"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.textColor
        }
    }

    Rectangle {
        x: 1
        y: 28
        width: parent.width - 2
        height: 1
        color: root.hdrSepColor
    }

    Rectangle {
        x: 1
        y: 29
        width: parent.width - 2
        height: 0.5
        color: root.hdrSepShadow
    }

    ListView {
        x: 1
        y: 29.5
        width: parent.width - 2
        height: parent.height - 30.5
        clip: true
        model: root.rows

        delegate: Rectangle {
            required property int index
            required property var modelData
            width: ListView.view.width
            height: 22
            color: index === root.selectedIndex ? Theme.accent : "transparent"

            Text {
                x: 10; width: 180; anchors.verticalCenter: parent.verticalCenter
                text: modelData.entityName || ""
                elide: Text.ElideRight
                font.family: Theme.uiFont; font.pixelSize: 12
                color: index === root.selectedIndex ? "#ffffff" : root.textColor
            }
            Text {
                x: 206; width: parent.width - 216; anchors.verticalCenter: parent.verticalCenter
                text: modelData.configurationName || ""
                elide: Text.ElideRight
                font.family: Theme.uiFont; font.pixelSize: 12
                color: index === root.selectedIndex ? "#ffffff" : root.textColor
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.selectedIndex = index
                onDoubleClicked: root.rowActivated(index)
            }
        }
    }
}
