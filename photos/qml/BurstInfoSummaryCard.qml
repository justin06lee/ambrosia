import QtQuick
import Ambrosia

// Photos Inspector Burst info summary block (4 metadata lines + favorite toggle),
// pixel-matched to macOS 27.3 Photos' IPXBurstInfoSummaryContainerView.nib (270×65 pt).
Rectangle {
    id: root

    implicitWidth: 270
    implicitHeight: 65
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string line1: "-"
    property string line2: "-"
    property string line3: "-"
    property string line4: "-"
    property string favoriteBadge: "F"
    property bool favorited: false

    signal favoriteToggled()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color favInk: dark ? "#d9d9d9" : "#4e4e4e"

    Text {
        x: 12; y: 1; width: 229; height: 16
        text: root.line1
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 12; y: 15; width: 252; height: 16
        text: root.line2
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 12; y: 29; width: 252; height: 16
        text: root.line3
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 12; y: 43; width: 252; height: 16
        text: root.line4
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Item {
        x: 243; y: 0; width: 16; height: 16

        Text {
            anchors.centerIn: parent
            text: root.favoriteBadge
            color: root.favorited ? (root.dark ? "#ff453a" : "#ff3b30") : root.favInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ opsz: 12 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.favoriteToggled()
        }
    }
}
