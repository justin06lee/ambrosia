import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    signal addClicked()
    signal removeClicked()

    implicitWidth: 412
    implicitHeight: 172
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellAlt: root.dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"
    readonly property color hdrRule: root.dark ? "#383838" : "#e5e5e5"
    readonly property color hdrCornerRule: root.dark ? "#343434" : "#e5e5e5"
    readonly property color hdrSubRule: root.dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color hdrTick: root.dark ? "#424242" : "#e5e5e5"
    readonly property color hdrCornerTick: root.dark ? "#3e3e3e" : "#e5e5e5"
    readonly property color hdrRightEdge: root.dark ? "#222222" : "#fbfbfb"
    readonly property color hdrRightJoin: root.dark ? "#434343" : "#cecece"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Item {
        x: 10; y: 10; width: 392; height: 125

        Rectangle { x: 1; y: 1; width: 390; height: 123; color: root.wellFill }
        // 18pt zebra rows (width 377 inside scroller gutter)
        Rectangle { x: 1; y: 47; width: 377; height: 18; color: root.wellAlt }
        Rectangle { x: 1; y: 83; width: 377; height: 18; color: root.wellAlt }
        Rectangle { x: 1; y: 119; width: 377; height: 5; color: root.wellAlt }

        // Header column divider ticks + Name title
        Rectangle { x: 26; y: 7.5; width: 1; height: 15.5; color: root.hdrTick }
        Text {
            x: 32; y: 8; width: 200; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Name"
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        Rectangle { x: 377; y: 7.5; width: 1; height: 15.5; color: root.hdrTick }
        Rectangle { x: 390; y: 7.5; width: 1; height: 15.5; color: root.hdrCornerTick }

        Rectangle { x: 1; y: 28; width: 377; height: 1; color: root.hdrRule }
        Rectangle { x: 378; y: 28; width: 13; height: 1; color: root.hdrCornerRule }
        Rectangle { x: 1; y: 29; width: 390; height: 0.5; color: root.hdrSubRule }

        Rectangle { x: 0; y: 0; width: 392; height: 1; color: root.wellBorder }
        Rectangle { x: 0; y: 1; width: 1; height: 123; color: root.wellBorder }
        Rectangle { x: 391; y: 1; width: 1; height: 28; color: root.hdrRightEdge }
        Rectangle { x: 391; y: 29; width: 1; height: 1; color: root.hdrRightJoin }
        Rectangle { x: 391; y: 30; width: 1; height: 94; color: root.wellBorder }
        Rectangle { x: 0; y: 124; width: 392; height: 1; color: root.wellBorder }
    }

    Rectangle {
        x: 10; y: 143; width: 50; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Add…"
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.addClicked() }
    }

    Rectangle {
        x: 68; y: 143; width: 62; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Remove"
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.removeClicked() }
    }
}
