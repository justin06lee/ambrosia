import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 Photos.app IPXProjectExtensionTypeSelectionItem.nib (600x200).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Title __DO_NOT_LOCALIZE_"
    property string descriptionText: "Description\n__DO_NOT_LOCALIZE_"
    property url previewSource: ""

    signal activated()

    implicitWidth: 600
    implicitHeight: 200

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color titleInk: dark ? "#fafafa" : "#060606"
    readonly property color descInk: dark ? "#d2d2d2" : "#404040"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Image {
        visible: root.previewSource.toString().length > 0
        x: 0; y: 0; width: 300; height: 200
        source: root.previewSource
        fillMode: Image.PreserveAspectCrop
        clip: true
    }

    Text {
        x: 320; y: 37.5; width: 262; height: 16
        text: root.titleText
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.titleInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Text {
        x: 320; y: 73.5; width: 215; height: 89
        text: root.descriptionText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.descInk
        wrapMode: Text.WordWrap
        lineHeight: 16; lineHeightMode: Text.FixedHeight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    MouseArea { anchors.fill: parent; onClicked: root.activated() }
}
