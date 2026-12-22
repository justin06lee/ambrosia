import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string headlineValue: "<DNL>"
    property string deltaCaption: "Do Not Localize"
    property var categories: [
        { name: "Do Not Localize", duration: "Do Not Localize", accent: "blue" },
        { name: "Do Not Localize", duration: "Do Not Localize", accent: "orange" },
        { name: "Do Not Localize", duration: "Do Not Localize", accent: "blue" }
    ]

    implicitWidth: 500
    implicitHeight: 242
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: root.dark ? "#d2d2d2" : "#404040"
    readonly property color blueSwatch: root.dark ? "#0091ff" : "#0088ff"
    readonly property color orangeSwatch: root.dark ? "#ff9230" : "#ff8d28"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 0
        y: 0
        height: 30
        verticalAlignment: Text.AlignVCenter
        text: root.headlineValue
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 26
        font.weight: Font.Normal
    }

    Text {
        x: 108.5
        y: 14
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.deltaCaption
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
    }

    Repeater {
        model: root.categories

        Item {
            required property int index
            required property var modelData

            x: index === 0 ? 0 : (index === 1 ? 165.5 : 330.5)
            y: 209
            width: 161.5
            height: 33

            Rectangle {
                x: 0
                y: 3
                width: 8
                height: 8
                radius: 2
                color: modelData.accent === "orange" ? root.orangeSwatch : root.blueSwatch
            }

            Text {
                x: 14
                y: 0
                width: 147
                height: 14
                verticalAlignment: Text.AlignVCenter
                text: modelData.name
                color: root.secondaryInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                elide: Text.ElideRight
            }

            Text {
                x: 14
                y: 19
                width: 147
                height: 14
                verticalAlignment: Text.AlignVCenter
                text: modelData.duration
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                elide: Text.ElideRight
            }
        }
    }
}
