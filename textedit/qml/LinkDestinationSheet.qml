import QtQuick
import Ambrosia

// AppKit Text Link Destination Sheet (AppKit.framework/NSTextRulerOptions.nib, 350x135).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 350
    implicitHeight: 135
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string linkUrl: ""
    onLinkUrlChanged: if (linkEdit.text !== linkUrl) linkEdit.text = linkUrl

    signal removeLinkClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldRim: dk ? "#383636" : "#d9d9d9"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 120
        height: 14
        text: "Link destination:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Multi-line URL field (20, 42, 310x47)
    Rectangle {
        x: 19
        y: 41
        width: 312
        height: 49
        radius: 6
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            TextEdit {
                id: linkEdit
                anchors.fill: parent
                anchors.margins: 6
                text: root.linkUrl
                onTextChanged: root.linkUrl = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ "opsz": 11 })
                color: root.textPrimary
                wrapMode: TextEdit.WrapAnywhere
                clip: true
                renderType: Text.NativeRendering
            }
        }
    }

    component ActionButton: Rectangle {
        property string label: ""
        signal triggered()
        y: 99
        height: 20
        radius: 5
        color: ma.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.triggered()
        }
    }

    ActionButton { x: 20; width: 86.5; label: "Remove Link"; onTriggered: root.removeLinkClicked() }
    ActionButton { x: 210; width: 56; label: "Cancel"; onTriggered: root.cancelClicked() }
    ActionButton { x: 274; width: 56; label: "OK"; onTriggered: root.okClicked() }
}
