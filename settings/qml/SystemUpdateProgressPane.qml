// SystemUpdateProgressPane.qml — macOS 26 System Update installation progress view
// Nib: SoftwareUpdate.framework/UpdateView-view-846x358 (846x358)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 846
    implicitHeight: 358
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string statusTitle: "Installing System Update…"
    property string statusDetail: ""
    property real progress: 0.0

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color trackFill: Theme.dark ? "#303030" : "#e8e8e8"
    readonly property color trackBorder: Theme.dark ? "#383838" : "#d8d8d8"

    Text {
        x: 223; y: 270; width: 400; height: 16
        text: root.statusTitle
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 223; y: 300; width: 400; height: 8; radius: 4
        color: root.trackFill
        border.color: root.trackBorder
        border.width: 0.5

        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.round(parent.width * Math.max(0, Math.min(1, root.progress))))
            height: 8; radius: 4
            color: root.progress > 0 ? "#007aff" : "#aaaaaa"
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
