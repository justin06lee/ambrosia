import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 Photos.app IPXProjectExtensionTypeSelectionViewController.nib (600x761).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string extensionName: "Extension Name __DO NOT LOCALIZE__"
    property url extensionIcon: ""
    property bool showPrevious: false

    signal cancelClicked()
    signal previousClicked()
    signal createClicked()

    implicitWidth: 600
    implicitHeight: 761

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color titleInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPress: dark ? "#464444" : "#dcdcdc"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Image {
        visible: root.extensionIcon.toString().length > 0
        x: 20; y: 14; width: 32; height: 32
        source: root.extensionIcon
        fillMode: Image.PreserveAspectFit
    }

    Text {
        x: 67; y: 20; width: 480; height: 17
        text: root.extensionName
        font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.DemiBold
        color: root.titleInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 14 })
    }

    // Extension types list container slot (0, 60, 600x647)
    Item {
        id: listSlot
        x: 0; y: 60; width: parent.width; height: 647
    }

    // Footer buttons
    Rectangle {
        visible: root.showPrevious
        x: 431; y: 722; width: 76.5; height: 24; radius: 6
        color: prevMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Previous"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { id: prevMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.previousClicked() }
    }

    Rectangle {
        visible: !root.showPrevious
        x: 441.5; y: 722; width: 66; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 515.5; y: 722; width: 64.5; height: 24; radius: 6
        color: crMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Create"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { id: crMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.createClicked() }
    }
}
