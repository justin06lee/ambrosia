// macOS 27.3 Golden Gate Keychain Access password preview header (PasswordPreview-view-829x140).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 829
    implicitHeight: 140

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string itemName: ""
    property string itemKind: ""
    property string accountName: ""
    property string itemWhere: ""
    property string modifiedDate: ""

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 88
        y: 9
        height: 16
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 134
        y: 9
        height: 16
        text: root.itemName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Repeater {
        model: [
            { yPos: 29.0, label: "Kind:", value: root.itemKind, valX: 122.5 },
            { yPos: 45.0, label: "Account:", value: root.accountName, valX: 142.5 },
            { yPos: 62.0, label: "Where:", value: root.itemWhere, valX: 131.5 },
            { yPos: 79.0, label: "Modified:", value: root.modifiedDate, valX: 146.0 }
        ]

        Item {
            required property var modelData
            x: 88
            y: modelData.yPos

            Text {
                x: 0
                y: 0
                height: 14
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Bold
                font.variableAxes: ({ opsz: 11 })
                color: root.dark ? "#b4b4b4" : "#555555"
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            Text {
                x: modelData.valX - 88
                y: 0
                height: 14
                text: modelData.value
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                color: root.dark ? "#fbfbfb" : "#050505"
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }
        }
    }
}
