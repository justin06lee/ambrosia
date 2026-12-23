// BrowserProfileGeneralPane — Safari Profile general settings pane (macOS 27.3 GeneralProfilesPreferencesViewController-view-700x209).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 700
    implicitHeight: 209
    width: 700
    height: 209
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string profileName: ""
    property int favoritesIndex: 0
    property int newWindowsIndex: 0
    property int newTabsIndex: 0
    property var favoritesChoices: ["", "Favorites", "Bookmarks Bar"]
    property var openWithChoices: ["Empty Page", "Same Page", "Homepage", "Start Page"]

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color popupFill: dark ? "#353333" : "#ebebeb"
    readonly property color popupInk: dark ? "#e0e0e0" : "#242424"

    // Row 1: Name: [TextField]
    Text {
        x: 279.5
        y: 16
        width: 41.5
        height: 16
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 328
        y: 11
        width: 202
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            text: root.profileName
            onTextChanged: root.profileName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Row 2: Symbol:
    Text {
        x: 270
        y: 45
        width: 51
        height: 16
        text: "Symbol:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Row 3: Color:
    Text {
        x: 282.5
        y: 70
        width: 38.5
        height: 16
        text: "Color:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Row 4: Favorites: [PopUpButton]
    Text {
        x: 260
        y: 99
        width: 61
        height: 16
        text: "Favorites:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 329
        y: 95
        width: 200
        height: 24
        radius: 6
        color: root.popupFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.favoritesChoices[root.favoritesIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupInk
        }

        Canvas {
            id: favChevron
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.popupInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.5); ctx.lineTo(8, 4.5)
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.5); ctx.lineTo(8, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.favoritesIndex = (root.favoritesIndex + 1) % root.favoritesChoices.length
        }
    }

    // Row 5: New windows open with: [PopUpButton]
    Text {
        x: 169
        y: 144
        width: 152
        height: 16
        text: "New windows open with:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 329
        y: 140
        width: 200
        height: 24
        radius: 6
        color: root.popupFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.openWithChoices[root.newWindowsIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupInk
        }

        Canvas {
            id: winChevron
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.popupInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.5); ctx.lineTo(8, 4.5)
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.5); ctx.lineTo(8, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.newWindowsIndex = (root.newWindowsIndex + 1) % root.openWithChoices.length
        }
    }

    // Row 6: New tabs open with: [PopUpButton]
    Text {
        x: 195.5
        y: 177
        width: 125.5
        height: 16
        text: "New tabs open with:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 329
        y: 173
        width: 200
        height: 24
        radius: 6
        color: root.popupFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.openWithChoices[root.newTabsIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupInk
        }

        Canvas {
            id: tabChevron
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.popupInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.5); ctx.lineTo(8, 4.5)
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.5); ctx.lineTo(8, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.newTabsIndex = (root.newTabsIndex + 1) % root.openWithChoices.length
        }
    }
}
