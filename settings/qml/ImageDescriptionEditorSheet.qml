// ImageDescriptionEditorSheet.qml — macOS 27.3 Accessibility Image Description sheet
// Nib: AccessibilitySharedUISupport.framework/AXSSImageDescriptionView_macOS.nib (368x196)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 368
    implicitHeight: 196
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string descriptionText: ""
    signal cancelClicked()
    signal doneClicked(string description)

    readonly property color labelInk: dark ? "#e3e2e2" : "#212121"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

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
        color: root.dark ? "#1e1e1e" : "#ffffff"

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
