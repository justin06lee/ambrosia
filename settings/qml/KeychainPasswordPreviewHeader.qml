// macOS 26 Keychain Access password preview header (PasswordPreview-view-829x140).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 829
    implicitHeight: 140

    property bool isDark: Theme.dark
    property string itemName: ""
    property string itemKind: ""
    property string accountName: ""
    property string itemWhere: ""
    property string modifiedDate: ""

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 90
        y: 10
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 136
        y: 10
        text: root.itemName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Repeater {
        model: [
            { yPos: 28.5, label: "Kind:", value: root.itemKind, valX: 124 },
            { yPos: 45.0, label: "Account:", value: root.accountName, valX: 146 },
            { yPos: 62.0, label: "Where:", value: root.itemWhere, valX: 136 },
            { yPos: 78.5, label: "Modified:", value: root.modifiedDate, valX: 148 }
        ]

        Item {
            required property var modelData
            x: 90
            y: modelData.yPos

            Text {
                x: 0
                y: 0
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.isDark ? "#d1d1d1" : "#3e3e3e"
                renderType: Text.QtRendering
            }

            Text {
                x: modelData.valX - 90
                y: 0
                text: modelData.value
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                color: root.isDark ? "#d1d1d1" : "#3e3e3e"
                renderType: Text.QtRendering
            }
        }
    }
}
