import QtQuick
import Ambrosia

// QuickLook Spotlight image & metadata preview card (macOS 27.3 QLSpotlightImageAndTextView, 538x715).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string itemName: "Name"
    property string subtitleText: "sw vers"
    property string metadataLabel: "Created"
    property string metadataValue: root.matchNib ? "Application <DNL>" : "Application"

    implicitWidth: 538
    implicitHeight: 715
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: root.dark ? "#d2d2d2" : "#404040"
    readonly property color tertiaryInk: root.dark ? "#a7a6a6" : "#707070"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // 128x128 preview icon container (empty in nib default; hosts preview thumbnail at runtime)
    Item {
        id: previewSlot
        x: 205
        y: 217.5
        width: 128
        height: 128
    }

    // Centered item title (placeholder Name in nib)
    Text {
        x: 0
        y: 355.5
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: root.itemName
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 20
    }

    // Centered version / subtitle
    Text {
        x: 0
        y: 382.5
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        text: root.subtitleText
        color: root.tertiaryInk
        font.family: Theme.uiFont
        font.pixelSize: 12
    }

    // Horizontal metadata separator
    Rectangle {
        x: 20
        y: 601.5
        width: 498
        height: 1
        color: root.ruleColor
    }

    // Metadata key/value row
    Text {
        x: 185
        y: 651
        width: 46
        horizontalAlignment: Text.AlignRight
        text: root.metadataLabel
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    Text {
        x: 237
        y: 651
        text: root.metadataValue
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }
}
