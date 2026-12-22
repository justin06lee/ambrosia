import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string profileName: ""
    property string asciiName: ""

    implicitWidth: 420
    implicitHeight: 339
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 20; y: 20; width: 380; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Give your profile a name."
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 31; y: 53; width: 300; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8; y: 5; width: 284; height: 16
            text: root.profileName
            readOnly: true
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
        }
    }

    Text {
        x: 20; y: 98; width: 380
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        text: "Please enter an additional name for this profile that only contains basic English characters or numbers."
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 31; y: 145; width: 300; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8; y: 5; width: 284; height: 16
            text: root.asciiName
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
            onTextEdited: root.asciiName = text
        }
    }

    Text {
        x: 18; y: 305; width: 382; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "After you have done this step, click the Continue button."
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
}
