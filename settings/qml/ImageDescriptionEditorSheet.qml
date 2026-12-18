// ImageDescriptionEditorSheet.qml — macOS 26 Accessibility Image Description sheet
// Nib: AccessibilitySharedSupport.framework/AXSSImageDescriptionView_macOS-view-368x196 (368x196)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 368
    implicitHeight: 196
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string descriptionText: ""
    signal cancelClicked()
    signal doneClicked(string description)

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"

    Text {
        x: 0; y: 20; width: 368; height: 17
        text: "Image Description"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 56; width: 328; height: 76
        color: Theme.dark ? "#1e1e1e" : "#ffffff"

        TextEdit {
            anchors.fill: parent
            anchors.margins: 4
            text: root.descriptionText
            onTextChanged: root.descriptionText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            wrapMode: TextEdit.Wrap
            clip: true
        }
    }

    Rectangle {
        x: 214; y: 152; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 292; y: 152; width: 56; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked(root.descriptionText) }
    }
}
