// AudioStreamConnectionsTablePane.qml — AVB/Audio entity stream connections table pane
// Reference: macOS 27 AACEntitiesSetupStreamConnectionsViewController-view-519x226 (519x226)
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

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#ffffff"
    readonly property color outerBorderColor: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color innerBorderColor: dark ? "#3a3a3a" : "#ededed"
    readonly property color hdrSepColor: dark ? "#393939" : "#e5e5e5"
    readonly property color hdrSepShadow: "#343434"
    readonly property color colSepColor: dark ? "#414141" : "#e5e5e5"
    readonly property color textColor: dark ? "#fafafa" : "#060606"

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
