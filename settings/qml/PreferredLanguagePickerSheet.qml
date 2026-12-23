// macOS 27.3 Preferred Language Picker sheet — pixel-matched to
// TV_VAPreferences_NSViewController-ERy-ox-ZtZ-view-450x350 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string searchQuery: ""
    property var languages: []
    property int selectedIndex: -1

    signal helpClicked()
    signal cancelled()
    signal languageAdded(int index)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderColor: dark ? "#9e9e9e" : "#767676"
    readonly property color listFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color listBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 14
        width: 218
        height: 16
        text: "Select a preferred language to add:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // Pill search field (244,10 186x22 -> outer 1pt border 243,8 188x26, r: 13)
    Rectangle {
        x: 243
        y: 8
        width: 188
        height: 26
        radius: 13
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: langSearchGlass
            x: 8
            y: 6
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.placeholderColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.8, 5.8, 4.1, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(8.8, 8.8)
                ctx.lineTo(12.2, 12.2)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { langSearchGlass.requestPaint() }
            }
        }

        Text {
            x: 25
            y: 5
            width: parent.width - 34
            height: 16
            text: "Search"
            visible: langInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: langInput
            x: 25
            y: 5
            width: parent.width - 34
            height: 16
            text: root.searchQuery
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.searchQuery = text
        }
    }

    // Bordered language scroll list (20,42 410x254)
    Rectangle {
        x: 20
        y: 42
        width: 410
        height: 254
        color: root.listFill
        border.width: 1
        border.color: root.listBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.languages
            delegate: Rectangle {
                width: parent ? parent.width : 0
                height: 24
                color: index === root.selectedIndex
                    ? Theme.accent.bg
                    : "transparent"
                Text {
                    x: 10
                    width: parent.width - 20
                    height: parent.height
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.labelColor
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // Help ? circle button (20,306 24x24, r: 12)
    Rectangle {
        x: 20
        y: 306
        width: 24
        height: 24
        radius: 12
        color: langHelpMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            color: root.btnText
        }

        MouseArea {
            id: langHelpMa
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }

    // Cancel button (305.5,306 66x24, r: 6)
    Rectangle {
        x: 305.5
        y: 306
        width: 66
        height: 24
        radius: 6
        color: langCancelMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: langCancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Add button (381.5,306 48.5x24, r: 6)
    Rectangle {
        x: 381.5
        y: 306
        width: 48.5
        height: 24
        radius: 6
        color: langAddMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: langAddMa
            anchors.fill: parent
            onClicked: root.languageAdded(root.selectedIndex)
        }
    }
}
