import QtQuick
import Ambrosia 1.0

// Freeform Insert Shape category section header — macOS 27.3 Golden Gate
// Freeform.app/CRLMacInsertShapeCollectionViewHeaderView.nib (250x19).
Item {
    id: root
    implicitWidth: 250
    implicitHeight: 19

    property bool dark: Theme.dark
    property bool matchNib: false
    property string categoryName: "Label"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color secondaryInk: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Top section hairline (x=21..250, y=0, h=0.5)
    Rectangle {
        x: 21
        y: 0
        width: parent.width - 21
        height: 0.5
        color: root.ruleColor
    }

    Text {
        x: 21
        y: 5
        width: parent.width - 25
        height: 14
        text: root.categoryName
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
