import QtQuick
import Ambrosia

// Directory Utility LDAPv3 Search Base sheet (LDAPv3Panel, 550x144).
// Pixel-matched against macOS 27.3 Golden Gate Directory Utility.app (LDAPv3.daplug/LDAPv3Panel.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 550
    implicitHeight: 144
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string searchBase: ""

    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#e5e5e5" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    Text {
        x: 18
        y: 24
        width: 86
        horizontalAlignment: Text.AlignRight
        text: "Search Base:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
        renderType: Text.QtRendering
    }
    Rectangle {
        x: 109
        y: 19
        width: 422
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchBase
            onTextEdited: root.searchBase = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Text {
        x: 110
        y: 52
        width: 420
        text: "Text entered here is used to find mappings for unique server mapping configurations. If you leave this field blank the root domain will be searched."
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelText
        renderType: Text.QtRendering
    }

    // Cancel (386, 100, 66x24)
    Rectangle {
        x: 386
        y: 100
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK (464, 100, 66x24)
    Rectangle {
        x: 464
        y: 100
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
