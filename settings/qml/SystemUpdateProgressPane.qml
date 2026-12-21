// SystemUpdateProgressPane.qml — macOS 27.3 System Update installation progress view
// Nib: Setup Assistant.app/UpdateView-view-846x358 (846x358)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 846
    implicitHeight: 358
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string statusTitle: "Installing System Update..."
    property string statusDetail: ""
    property real progress: 0.0

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"

    Text {
        x: 223; y: 270; width: 400; height: 16
        text: root.statusTitle
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 223; y: 300; width: 400; height: 8; radius: 4
        color: root.trackBorder
        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 3.5
            color: root.trackFill
            clip: true
            Rectangle {
                x: 0; y: 0
                width: Math.max(4, Math.round(parent.width * Math.max(0, Math.min(1, root.progress))))
                height: parent.height; radius: 3.5
                color: root.progress > 0 ? "#007aff" : "#aaaaaa"
            }
        }
    }

    Text {
        x: 223; y: 322; width: 400; height: 16
        visible: root.statusDetail.length > 0
        text: root.statusDetail
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
}
