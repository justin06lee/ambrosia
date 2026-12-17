import QtQuick
import Ambrosia

// Photos Inspector Burst info summary block (4 metadata lines + favorite toggle),
// pixel-matched to macOS 26 Photos' IPXBurstInfoSummaryContainerView.nib (270×69 pt).
Rectangle {
    id: root

    implicitWidth: 270
    implicitHeight: 69
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string line1: "-"
    property string line2: "-"
    property string line3: "-"
    property string line4: "-"
    property string favoriteBadge: "F"
    property bool favorited: false

    signal favoriteToggled()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#050505"
    readonly property color favInk: Theme.dark ? "#d9d9d9" : "#4e4e4e"

    Text {
        x: 12; y: 1; width: 229; height: 16
        text: root.line1
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 12; y: 19; width: 252; height: 16
        text: root.line2
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 12; y: 33; width: 252; height: 16
        text: root.line3
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 12; y: 47; width: 252; height: 16
        text: root.line4
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Item {
        x: 243; y: 2; width: 16; height: 16

        Text {
            anchors.centerIn: parent
            text: root.favoriteBadge
            color: root.favorited ? (Theme.dark ? "#ff453a" : "#ff3b30") : root.favInk
            font.family: Theme.uiFont
            font.pixelSize: 12
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.favoriteToggled()
        }
    }
}
