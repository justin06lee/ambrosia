// AudioStreamConnectionsTablePane.qml — AVB/Audio entity stream connections table pane
// Reference: macOS 26 AACEntitiesSetupStreamConnectionsViewController-view-519x226 (519x226)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 519
    implicitHeight: 226
    width: implicitWidth
    height: implicitHeight

    property var rows: [] // [{ inputStream, outputEntity, outputStream }]
    property int selectedIndex: -1

    signal rowActivated(int index)

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#ffffff"
    readonly property color borderColor: dark ? "#353535" : "#e5e5e5"
    readonly property color hdrSepColor: dark ? "#383838" : "#e5e5e5"
    readonly property color hdrSepShadow: dark ? "#2e2e2e" : "#ffffff"
    readonly property color colSepColor: dark ? "#424242" : "#e5e5e5"
    readonly property color textColor: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
        border.width: 1
        border.color: root.borderColor
    }

    Item {
        x: 1
        y: 1
        width: parent.width - 2
        height: 27

        Text {
            x: 10
            y: 6
            text: "Input Stream"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.textColor
        }

        Rectangle {
            x: 182
            y: 6
            width: 1
            height: 16
            color: root.colSepColor
        }

        Text {
            x: 195
            y: 6
            text: "Output Entity"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.textColor
        }

        Rectangle {
            x: 367
            y: 6
            width: 1
            height: 16
            color: root.colSepColor
        }

        Text {
            x: 380
            y: 6
            text: "Output Stream"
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
        visible: root.dark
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
                x: 10; width: 170; anchors.verticalCenter: parent.verticalCenter
                text: modelData.inputStream || ""
                elide: Text.ElideRight
                font.family: Theme.uiFont; font.pixelSize: 12
                color: index === root.selectedIndex ? "#ffffff" : root.textColor
            }
            Text {
                x: 195; width: 170; anchors.verticalCenter: parent.verticalCenter
                text: modelData.outputEntity || ""
                elide: Text.ElideRight
                font.family: Theme.uiFont; font.pixelSize: 12
                color: index === root.selectedIndex ? "#ffffff" : root.textColor
            }
            Text {
                x: 380; width: parent.width - 390; anchors.verticalCenter: parent.verticalCenter
                text: modelData.outputStream || ""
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
