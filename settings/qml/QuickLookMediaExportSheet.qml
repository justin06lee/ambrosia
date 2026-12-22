import QtQuick
import Ambrosia 1.0

// Quick Look Media Export progress sheet — macOS 27.3 Golden Gate
// QuickLookUI.framework/Music.qldisplay/QLMediaExportWindow.nib (350x86).
Item {
    id: root
    implicitWidth: 350
    implicitHeight: 86

    property bool dark: Theme.dark
    property bool matchNib: false
    property string statusText: "Exporting media…"
    property real progress: 0.0

    signal cancelled()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ffffff" : "#000000"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#454343" : "#dcdcdc"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color trackRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color capFill: "#aaaaaa"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Horizontal progress bar (x=20, y=20, w=310, h=8)
    Rectangle {
        x: 20
        y: 20
        width: 310
        height: 8
        radius: 4
        color: root.trackRim

        Rectangle {
            x: 0.5
            y: 0.5
            width: parent.width - 1
            height: parent.height - 1
            radius: 3.5
            color: root.trackFill
        }

        Rectangle {
            x: 0
            y: 0
            width: root.matchNib ? 4 : Math.max(4, Math.min(parent.width, Math.round(parent.width * root.progress)))
            height: parent.height
            radius: 4
            color: root.capFill
        }
    }

    Text {
        x: 20
        y: 47
        width: 236
        height: 16
        text: root.matchNib ? "<<Do not localize>>" : root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 264
        y: 43
        width: 66
        height: 24
        radius: 7
        color: cancelMa.pressed ? root.btnPress : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }
}
