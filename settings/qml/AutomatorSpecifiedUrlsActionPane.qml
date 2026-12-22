import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    signal addClicked()
    signal removeClicked()
    signal openUrlClicked()

    implicitWidth: 506
    implicitHeight: 160
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellAlt: root.dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"
    readonly property color wellTopEdge: root.dark ? "#222222" : "#fbfbfb"
    readonly property color hdrRule: root.dark ? "#383838" : "#e5e5e5"
    readonly property color hdrSubRule: root.dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Bordered Address table well
    Item {
        x: 10; y: 10; width: 486; height: 113

        // Background + zebra stripes
        Rectangle {
            x: 1; y: 1; width: 484; height: 111
            color: root.wellFill
        }
        // Zebra rows inside table body (y=29..112 local, 16pt height)
        Rectangle { x: 1; y: 45; width: 484; height: 16; color: root.wellAlt }
        Rectangle { x: 1; y: 77; width: 484; height: 16; color: root.wellAlt }
        Rectangle { x: 1; y: 109; width: 484; height: 3; color: root.wellAlt }

        // Header text + bottom hairline
        Text {
            x: 11; y: 10; width: 200; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Address"
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        Rectangle { x: 1; y: 28; width: 484; height: 1; color: root.hdrRule }
        Rectangle { x: 1; y: 29; width: 484; height: 0.5; color: root.hdrSubRule }

        // Outer borders (header uses scroll-pocket edge tone; body uses wellBorder)
        Rectangle { x: 0; y: 0; width: 486; height: 1; color: root.wellTopEdge }
        Rectangle { x: 0; y: 1; width: 1; height: 27; color: root.wellTopEdge }
        Rectangle { x: 485; y: 1; width: 1; height: 27; color: root.wellTopEdge }
        Rectangle { x: 0; y: 28; width: 1; height: 84; color: root.wellBorder }
        Rectangle { x: 485; y: 28; width: 1; height: 84; color: root.wellBorder }
        Rectangle { x: 0; y: 112; width: 486; height: 1; color: root.wellBorder }
    }

    component SmallBtn: Rectangle {
        property string label: ""
        signal clicked()
        height: 20
        radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: parent.label
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.clicked() }
    }

    SmallBtn { x: 10; y: 131; width: 41; label: "Add"; onClicked: root.addClicked() }
    SmallBtn { x: 59; y: 131; width: 62; label: "Remove"; onClicked: root.removeClicked() }
    SmallBtn { x: 422.5; y: 131; width: 73.5; label: "Open URL"; onClicked: root.openUrlClicked() }
}
