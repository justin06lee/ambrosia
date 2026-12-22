import QtQuick
import Ambrosia 1.0

// FontBook font download progress sheet matched to macOS 27.3
// FontRegistryUIAgent.app/FontDownloadWindow.nib (480x130).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Downloading Fonts…"
    property string statusText: "Preparing download…"
    property real progress: 0.0
    property string cancelLabel: "Cancel"

    signal cancelled()

    implicitWidth: 480
    implicitHeight: 130
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ebebeb" : "#212121"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnHover: dark ? "#403e3e" : "#e0e0e0"
    readonly property color btnInk: dark ? "#e3e2e2" : "#242424"
    readonly property color trackRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color barFill: matchNib ? "#aaaaaa" : (Theme.accentName === "blue" ? (dark ? "#0a84ff" : "#007aff") : Theme.accent.bg)

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 20
        y: 19
        width: 440
        height: 18
        text: root.matchNib ? "<< DO NOT LOCALIZE >>" : root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // 440x8 pill progress track with 0.5pt outer rim
    Rectangle {
        x: 20
        y: 56
        width: 440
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
            clip: true

            Rectangle {
                x: 0
                y: 0
                width: root.matchNib
                    ? 3.5
                    : Math.max(0, Math.min(parent.width, parent.width * root.progress))
                height: parent.height
                radius: 3.5
                color: root.barFill
                visible: width > 0
            }
        }
    }

    Text {
        x: 22
        y: 78
        width: 348
        height: 15
        text: root.matchNib ? "<< DO NOT LOCALIZE >>" : root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 380
        y: 86
        width: 80
        height: 24
        radius: 6
        color: cancelMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: root.cancelLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.btnInk
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }
}
