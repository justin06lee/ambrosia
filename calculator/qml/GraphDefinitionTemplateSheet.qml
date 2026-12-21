import QtQuick
import Ambrosia

// Grapher Definition Template chooser sheet, pixel-matched to macOS 27.3
// Grapher.app DefinitionTemplate.nib (528×361 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 528
    implicitHeight: 361
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property var templates: []

    signal cancelled()
    signal accepted()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color tabBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color tabBorder: dark ? "#454343" : "#ececec"
    readonly property color tabInnerBorder: dark ? "#363434" : "#f4f4f4"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color hdrRule: dark ? "#ffffff" : "#e5e5e5"
    readonly property color hdrText: dark ? "#ffffff" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    // TabView bordered card (20,22 488×281, r=6, 0.5pt outer + 0.5pt inner rim)
    Rectangle {
        x: 20; y: 22; width: 488; height: 281; radius: 6
        color: root.tabBg
        border.width: 0.5; border.color: root.tabBorder
        Rectangle {
            anchors.fill: parent; anchors.margins: 0.5; radius: 5.5
            color: root.tabBg
            border.width: 0.5; border.color: root.tabInnerBorder
        }
    }

    // Centered top tab segmented pill over top border (217.5,12.5 93.5×20, r=5)
    Rectangle {
        x: 217.5; y: 12.5; width: 93.5; height: 20; radius: 5
        color: root.ground
    }

    // White template table well (44,52 440×229) with Description | Equation header
    Rectangle {
        x: 44; y: 52; width: 440; height: 229
        color: "#ffffff"
        border.width: 1; border.color: root.tableBorder
        clip: true

        Item {
            x: 1; y: 1; width: 438; height: 27
            Text { x: 10; y: 0; height: 27; text: "Description"; color: root.hdrText; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 195; y: 6; width: 1; height: 15; color: root.hdrRule }
            Text { x: 201; y: 0; height: 27; text: "Equation"; color: root.hdrText; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold; verticalAlignment: Text.AlignVCenter }
        }
        Rectangle { x: 1; y: 28; width: 438; height: 1.5; color: root.hdrRule }

        ListView {
            x: 1; y: 30; width: 438; height: 198
            model: root.templates
            delegate: Item {
                width: ListView.view.width; height: 22
                Text {
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: "#050505"; font.family: Theme.uiFont; font.pixelSize: 12
                }
            }
        }
    }

    // Cancel & OK buttons (y=319, 72×24, r=7)
    Rectangle {
        x: 352; y: 319; width: 72; height: 24; radius: 7
        color: canMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 436; y: 319; width: 72; height: 24; radius: 7
        color: okMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted() }
    }
}
