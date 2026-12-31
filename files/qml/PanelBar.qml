import QtQuick
import Ambrosia

// Under another app's Open or Save panel: New Folder where something is
// being saved, the kinds of file the app takes when it names more than
// one, and on the right Cancel and the button that chooses.
Item {
    id: bar

    required property var finder // the FinderWindow, a panel
    readonly property var filters: finder.panel?.filters ?? []
    readonly property bool saving: finder.panelKind !== "open"

    height: Finder.panelBar

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.dark ? "#464443" : "#e8e8e8"
    }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        spacing: 12
        PushButton {
            objectName: "panelNewFolderBtn"
            visible: bar.saving
            enabled: bar.finder.local
            text: qsTr("New Folder")
            width: Math.max(implicitWidth, 94)
            onClicked: bar.finder.newFolder()
        }
        PopupButton {
            visible: bar.filters.length > 1
            anchors.verticalCenter: parent.verticalCenter
            items: bar.filters
            current: bar.finder.panelFilter
            onChosen: (value) => bar.finder.panelFilter = value
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        spacing: 8
        PushButton {
            text: qsTr("Cancel")
            width: Math.max(implicitWidth, accept.implicitWidth, 79)
            onClicked: bar.finder.close()
        }
        PushButton {
            id: accept
            primary: true
            text: bar.finder.panelVerb
            width: Math.max(implicitWidth, 79)
            enabled: bar.finder.panelCanChoose
            onClicked: bar.finder.panelChoose()
        }
    }
}
