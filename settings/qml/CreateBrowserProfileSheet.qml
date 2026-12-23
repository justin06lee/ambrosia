// CreateBrowserProfileSheet — Safari Create Profile sheet (macOS 27.3 CreateProfilePreferencesViewController.nib 432×236).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 432
    implicitHeight: 236
    width: 432
    height: 236
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string profileName: ""
    property int favoritesMode: -1 // 0 = new folder, 1 = existing folder
    property int existingFolderIndex: 0
    property var folderChoices: ["", "Favorites", "Bookmarks Bar"]

    signal cancelled()
    signal createProfile(string name, int favoritesMode, int folderIndex)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color radioLabelInk: dark ? "#e0e0e0" : "#242424"
    readonly property color radioFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioFillChecked: dark ? "#444242" : "#dadada"
    readonly property color radioDotInk: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color controlFill: dark ? "#353333" : "#ebebeb"
    readonly property color controlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disabledFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disabledInk: dark ? "#686868" : "#b8b8b8"

    // Outer NSBox border
    Rectangle {
        anchors.fill: parent
        radius: 4
        color: "transparent"
        border.width: 1
        border.color: root.dark ? "#9c9b9b" : "#808080"
    }

    // Name:
    Text {
        x: 49
        y: 25
        width: 61
        height: 16
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 117
        y: 20
        width: 265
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

    // Symbol:
    Text {
        x: 49
        y: 53
        width: 61
        height: 16
        text: "Symbol:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Color:
    Text {
        x: 49
        y: 77
        width: 61
        height: 16
        text: "Color:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Favorites:
    Text {
        x: 49
        y: 101
        width: 61
        height: 16
        text: "Favorites:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Radio 1: Create new bookmarks folder
    Item {
        x: 118
        y: 101
        width: 263
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: root.favoritesMode === 0 ? root.radioFillChecked : root.radioFill

            Rectangle {
                visible: root.favoritesMode === 0
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.radioDotInk
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: "Create new bookmarks folder"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.radioLabelInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.favoritesMode = 0
        }
    }

    // Radio 2: Use existing folder:
    Item {
        x: 118
        y: 125
        width: 263
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: root.favoritesMode === 1 ? root.radioFillChecked : root.radioFill

            Rectangle {
                visible: root.favoritesMode === 1
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.radioDotInk
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: "Use existing folder:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.radioLabelInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.favoritesMode = 1
        }
    }

    // Existing folder PopUpButton
    Rectangle {
        x: 138
        y: 147
        width: 243
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.folderChoices[root.existingFolderIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
        }

        Canvas {
            id: folderChevron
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
                ctx.strokeStyle = root.controlInk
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
            onClicked: root.existingFolderIndex = (root.existingFolderIndex + 1) % root.folderChoices.length
        }
    }

    // Cancel button
    Rectangle {
        x: 213
        y: 191
        width: 79
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Create Profile button (disabled until profileName is non-empty)
    Rectangle {
        x: 304
        y: 191
        width: 107
        height: 24
        radius: 6
        color: root.profileName.length > 0 ? root.controlFill : root.disabledFill

        Text {
            anchors.centerIn: parent
            text: "Create Profile"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.profileName.length > 0 ? root.controlInk : root.disabledInk
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.profileName.length > 0
            onClicked: root.createProfile(root.profileName, root.favoritesMode, root.existingFolderIndex)
        }
    }
}
