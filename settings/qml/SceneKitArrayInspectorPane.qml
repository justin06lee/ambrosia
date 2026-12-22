// SceneKitArrayInspectorPane.qml — macOS 27.3 SceneKit Array Inspector table & +/- footer
// Nib: SceneKit.framework/SCNUIArrayInspector.nib (250x77)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 250
    implicitHeight: 77
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property var items: []
    property int selectedIndex: -1

    signal addClicked()
    signal removeClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color borderColor: dark ? "#353535" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"
    readonly property color plusColor: dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color minusDisabledColor: dark ? "#6a6868" : "#b5b5b5"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"

    color: bgColor

    // Bordered 4-row alternating zebra table well
    Rectangle {
        x: 0; y: 0; width: 250; height: 57
        color: root.borderColor

        Rectangle { x: 1; y: 1;  width: 248; height: 14; color: root.rowEven }
        Rectangle { x: 1; y: 15; width: 248; height: 14; color: root.rowOdd }
        Rectangle { x: 1; y: 29; width: 248; height: 14; color: root.rowEven }
        Rectangle { x: 1; y: 43; width: 248; height: 13; color: root.rowOdd }

        Repeater {
            model: root.matchNib ? 0 : Math.min(4, root.items.length)
            Text {
                x: 6; y: 1 + index * 14; width: 238; height: 14
                verticalAlignment: Text.AlignVCenter
                text: root.items[index]
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelColor
                elide: Text.ElideRight
            }
        }
    }

    // Add (+) button
    Item {
        x: 0; y: 56; width: 16; height: 16
        Rectangle {
            x: 4; y: 7.5; width: 7.5; height: 1
            color: root.plusColor
        }
        Rectangle {
            x: 7.25; y: 4.5; width: 1; height: 7.5
            color: root.plusColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.addClicked()
        }
    }

    // Remove (-) button
    Item {
        x: 14; y: 56; width: 16; height: 16
        Rectangle {
            x: 4; y: 7.5; width: 7.5; height: 1
            color: root.selectedIndex >= 0 ? root.plusColor : root.minusDisabledColor
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.selectedIndex >= 0
            onClicked: root.removeClicked()
        }
    }
}
