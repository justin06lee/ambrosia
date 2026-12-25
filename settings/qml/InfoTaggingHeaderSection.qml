// macOS 27.3 Finder Get Info tagging header section (InfoWindowTaggingHeaderView.nib, 265x71).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 265
    implicitHeight: 71
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string itemName: "Name"
    property string sizeText: "--"
    property string modifiedLabel: "Modified:"
    property string modifiedValue: ""
    property string tagsText: ""
    property url iconSource: ""

    readonly property color primaryInk: dark ? "#e3e2e2" : "#212121"
    readonly property color secondaryInk: dark ? "#c8c8c8" : "#444444"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color sepInk: dark ? "#3f3d3d" : "#e5e5e5"

    Image {
        x: 10
        y: 10
        width: 34
        height: 34
        visible: root.iconSource.toString().length > 0
        source: root.iconSource
        fillMode: Image.PreserveAspectFit
        smooth: true
    }

    Text {
        x: 49
        y: 9
        width: 190
        height: 16
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        text: root.itemName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.primaryInk
        renderType: Text.NativeRendering
    }

    Text {
        x: 242.5
        y: 9
        width: 16.5
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: root.sizeText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.primaryInk
        renderType: Text.NativeRendering
    }

    Text {
        x: 49
        y: 28
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.modifiedLabel
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.secondaryInk
        renderType: Text.NativeRendering
    }

    Text {
        visible: root.modifiedValue.length > 0
        x: 102
        y: 28
        width: root.width - 114
        height: 14
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        text: root.modifiedValue
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.primaryInk
        renderType: Text.NativeRendering
    }

    // Tagging token scroll box (4, 51, 257x15)
    Rectangle {
        x: 4
        y: 51
        width: 257
        height: 15
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        Text {
            visible: root.tagsText.length === 0
            x: 2
            y: 0
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Add Tags…"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ opsz: 12 })
            color: root.secondaryInk
            renderType: Text.NativeRendering
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 2
            anchors.rightMargin: 2
            verticalAlignment: TextInput.AlignVCenter
            text: root.tagsText
            onTextEdited: root.tagsText = text
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ opsz: 12 })
            color: root.primaryInk
            clip: true
            renderType: Text.NativeRendering
        }
    }

    // Bottom separator hairline: y=69.5, h=1
    Rectangle {
        x: 0
        y: 69.5
        width: root.width
        height: 1
        color: root.sepInk
    }
}
