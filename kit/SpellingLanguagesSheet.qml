import QtQuick
import Ambrosia

// Shared macOS Spelling Languages Setup sheet, pixel-matched to macOS 27.3
// AppKit.framework NSSpellChecker.nib (354×408 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 354
    implicitHeight: 408
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var languages: []

    signal cancelClicked()
    signal doneClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color listBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#2c2c2c" : "#f4f5f5"

    Text {
        x: 20; y: 20; width: 314; height: 48
        text: "Drag the languages into the order you prefer, and select those that should be used when spelling is being checked automatically by language."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 20; y: 76; width: 314; height: 224
        color: root.rowEven
        border.width: 1
        border.color: root.listBorder
        clip: true

        Item {
            anchors.fill: parent
            anchors.margins: 1
            clip: true

            Repeater {
                model: 12
                Rectangle {
                    x: 0; y: index * 20; width: parent.width; height: 20
                    color: index % 2 === 0 ? root.rowEven : root.rowOdd
                }
            }

            ListView {
                anchors.fill: parent
                model: root.languages
                delegate: Item {
                    width: ListView.view.width; height: 20
                    Text {
                        x: 8; anchors.verticalCenter: parent.verticalCenter
                        text: typeof modelData === "string" ? modelData : (modelData.name || "")
                        color: root.labelInk
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                    }
                }
            }
        }
    }

    Text {
        x: 20; y: 308; width: 314; height: 48
        text: "To add an additional spelling dictionary, copy the dictionary files (.aff and .dic) to the Spelling folder in your Library folder."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 190; y: 364; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 268; y: 364; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Done"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneClicked() }
    }
}
