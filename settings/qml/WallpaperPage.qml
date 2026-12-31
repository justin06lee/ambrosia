import QtQuick
import QtQuick.Window
import Ambrosia
import Settings

// Wallpaper, as System Settings lays it out: what's on the desktop and how
// it fits, then what to choose from, scrolling under a rule. The shell draws
// it. Left out: Show on all Spaces (the one wallpaper is on every desktop),
// Screen Saver…, Clock Appearance…, Apple's pictures and aerials, Shuffle,
// Show All (a section wraps instead) and the help button.
Item {
    id: root

    required property var settings
    readonly property bool showsTitle: true
    readonly property string current: Preferences.wallpaper
    readonly property bool isColor: current.startsWith("#")
    readonly property bool isNectar: !isColor && !current.startsWith("/")
    readonly property string folder: "file://" + Preferences.wallpaperFolder().split("/").map(encodeURIComponent).join("/")
    readonly property var colors: [
        { color: "#000000", name: qsTr("Black") },
        { color: "#7272b7", name: qsTr("Blue Violet") },
        { color: "#4fb6d5", name: qsTr("Cyan") },
        { color: "#db7d85", name: qsTr("Dusty Rose") },
        { color: "#4a5dda", name: qsTr("Electric Blue") },
        { color: "#fae0d1", name: qsTr("Gold") },
    ]
    readonly property string currentName: {
        if (isNectar)
            return qsTr("Nectar");
        if (isColor)
            return colors.find(each => each.color === current)?.name ?? qsTr("Custom Color");
        return current.split("/").pop().replace(/\.[^.]*$/, "");
    }

    function fileName(path) {
        return path.split("/").pop().replace(/\.[^.]*$/, "");
    }

    WallpaperPicture {
        anchors.left: parent.left
        anchors.leftMargin: 16
        y: 16
        width: 160
        height: 100
        radius: 7
        color: root.isColor ? root.current : "black"
        source: root.isColor ? "" : root.isNectar
            ? root.folder + (Theme.dark ? "/nectar-night.png" : "/nectar-day.png")
            : Preferences.pictureUrl(root.current)
        fillMode: ({
            fit: Image.PreserveAspectFit,
            stretch: Image.Stretch,
            center: Image.Pad,
            tile: Image.Tile,
        })[Preferences.wallpaperFit] ?? Image.PreserveAspectCrop
    }

    Rectangle {
        id: wallCard
        anchors.left: parent.left
        anchors.leftMargin: 186
        y: 16
        width: 306
        height: 74
        radius: Look.boxRadius
        color: Look.box
        Item {
            width: parent.width
            height: 36
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                width: 160
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                text: root.currentName
                elide: Text.ElideMiddle
            }
            PopUpButton {
                visible: !root.isColor && !root.isNectar
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                items: [
                    { text: qsTr("Fill Screen"), value: "fill" },
                    { text: qsTr("Fit to Screen"), value: "fit" },
                    { text: qsTr("Stretch to Fill Screen"), value: "stretch" },
                    { text: qsTr("Center"), value: "center" },
                    { text: qsTr("Tile"), value: "tile" },
                ]
                current: Preferences.wallpaperFit
                onChosen: (value) => Preferences.wallpaperFit = value
            }
        }
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Look.boxPadding
            anchors.rightMargin: Look.boxPadding
            y: 36
            height: 1
            color: Look.hairline
        }
        Item {
            y: 37
            width: parent.width
            height: 37
            enabled: false
            opacity: 0.55
            Accessible.role: Accessible.StaticText
            Accessible.name: qsTr("Show on all Spaces: Not available")
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                text: qsTr("Show on all Spaces")
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
    }

    Row {
        anchors.right: wallCard.right
        y: 100.5
        spacing: 8
        PushButton {
            onWindow: true
            text: qsTr("Screen Saver…")
            onClicked: screenSaverSheet.open = true
        }
        PushButton {
            onWindow: true
            text: qsTr("Clock Appearance…")
            onClicked: clockSheet.open = true
        }
    }

    Rectangle {
        y: 141
        width: parent.width
        height: 1
        color: Look.bandRule
    }

    Page {
        settings: root.settings
        underToolbar: false
        topPad: 0
        y: 142
        width: parent.width
        height: parent.height - y

        Column {
            topPadding: 20.5

            Item {
                width: Look.boxWidth
                height: 25.5
                Label {
                    anchors.left: parent.left
                    text: qsTr("Dynamic Wallpapers")
                    style: Theme.text.headline
                    font.weight: 600
                }
                Label {
                    anchors.right: parent.right
                    y: 1
                    text: qsTr("Show All (%1)").arg(1)
                    font.pixelSize: 12
                    color: Theme.color.label.secondary
                }
            }
            WallpaperTile {
                anchors.left: parent.left
                source: root.folder + "/nectar-day.png"
                second: root.folder + "/nectar-night.png"
                name: qsTr("Nectar")
                caption: true
                dynamic: true
                chosen: root.isNectar
                onClicked: Preferences.wallpaper = "nectar"
            }
            Item { width: 1; height: 20 }

            Label {
                width: Look.boxWidth
                horizontalAlignment: Text.AlignLeft
                height: 25.5
                text: qsTr("Your Photos")
                style: Theme.text.headline
                font.weight: 600
            }
            Flow {
                width: Look.boxWidth + 1
                spacing: 9
                Rectangle {
                    id: addPhotoTile
                    width: 107.5
                    height: 71
                    radius: Look.tileRadius
                    color: Look.dark ? "#313030" : "#f5f5f5"
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Add Photo…")
                    Keys.onSpacePressed: (event) => { Preferences.addWallpaperPicture(); event.accepted = true; }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } Preferences.addWallpaperPicture(); event.accepted = true; }
                    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } Preferences.addWallpaperPicture(); event.accepted = true; }
                    border.width: addPhotoTile.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
                    border.color: addPhotoTile.activeFocus ? Look.focusRing : ((Theme.increaseContrast || Theme.showBorders) ? (Look.dark ? "#9a9a9a" : "#444444") : "transparent")
                    Glyph {
                        x: 35.5
                        y: 8.5
                        size: 35
                        name: "addPhoto"
                        color: Look.dark ? "#8e8e8e" : "#969696"
                    }
                    Rectangle {
                        x: 59.5
                        y: 24.5
                        width: 14
                        height: 14
                        radius: 7
                        color: Look.dark ? "#8e8e8e" : "#969696"
                        Glyph {
                            anchors.centerIn: parent
                            size: 11.5
                            name: "plus"
                            color: addPhotoTile.color
                        }
                    }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 48.5
                        text: qsTr("Add Photo…")
                        style: Theme.text.footnote
                        color: Look.dark ? "#a9a9a9" : "#858585"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: Preferences.addWallpaperPicture()
                    }
                }
                Repeater {
                    model: Preferences.wallpaperRecent
                    WallpaperTile {
                        required property string modelData
                        source: Preferences.pictureUrl(modelData)
                        name: root.fileName(modelData)
                        chosen: root.current === modelData
                        onClicked: Preferences.wallpaper = modelData
                    }
                }
            }
            Item { width: 1; height: 29 }

            Item {
                width: Look.boxWidth
                height: 26
                Label {
                    anchors.left: parent.left
                    text: qsTr("Colors")
                    style: Theme.text.headline
                    font.weight: 600
                }
                Label {
                    anchors.right: parent.right
                    y: 1
                    text: qsTr("Show All (%1)").arg(root.colors.length)
                    font.pixelSize: 12
                    color: Theme.color.label.secondary
                }
            }
            Row {
                spacing: 10
                Rectangle {
                    id: customColorTile
                    width: 48.5
                    height: 48.5
                    radius: width / 2
                    color: Look.face
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Custom Color")
                    Keys.onSpacePressed: (event) => { Colors.show(root.isColor ? root.current : "#000000", (color) => Preferences.wallpaper = color.toString(), root.Window.window); event.accepted = true; }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } Colors.show(root.isColor ? root.current : "#000000", (color) => Preferences.wallpaper = color.toString(), root.Window.window); event.accepted = true; }
                    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } Colors.show(root.isColor ? root.current : "#000000", (color) => Preferences.wallpaper = color.toString(), root.Window.window); event.accepted = true; }
                    border.width: customColorTile.activeFocus ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0)
                    border.color: customColorTile.activeFocus ? Look.focusRing : ((Theme.increaseContrast || Theme.showBorders) ? (Look.dark ? "#9a9a9a" : "#444444") : "transparent")
                    Glyph {
                        anchors.centerIn: parent
                        size: 28
                        name: "plus"
                        color: Theme.color.label.secondary
                    }
                    Rectangle {
                        visible: root.isColor && !root.colors.some(each => each.color === root.current)
                        anchors.fill: parent
                        radius: width / 2
                        color: root.current
                    }
                    MouseArea {
                        anchors.fill: parent
                        // The Colors panel (the kit's): each color
                        // chosen there is the wallpaper at once.
                        onClicked: Colors.show(root.isColor ? root.current : "#000000", (color) => Preferences.wallpaper = color.toString(), root.Window.window)
                    }
                }
                Repeater {
                    model: root.colors
                    WallpaperTile {
                        required property var modelData
                        round: true
                        color: modelData.color
                        name: modelData.name
                        chosen: root.current === modelData.color
                        onClicked: Preferences.wallpaper = modelData.color
                    }
                }
            }
            Item {
                width: Look.boxWidth
                height: 36
                HelpButton {
                    anchors.right: parent.right
                    y: 10
                }
            }
        }
    }

    Sheet {
        id: screenSaverSheet
        settings: root.settings
        sheetWidth: 380
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Screen Saver")
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Show as screen saver")
                Switch {
                    checked: Preferences.all.wallpaperAsScreenSaver ?? true
                    onToggled: Preferences.set("wallpaperAsScreenSaver", !checked)
                }
            }
            FormRow {
                label: qsTr("Show with clock")
                Switch {
                    checked: Preferences.all.screenSaverClock ?? true
                    onToggled: Preferences.set("screenSaverClock", !checked)
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: screenSaverSheet.accepted()
            }
        ]
    }

    Sheet {
        id: clockSheet
        settings: root.settings
        sheetWidth: 380
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Clock Appearance")
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Show large clock")
                PopUpButton {
                    items: [
                        { text: qsTr("On Screen Saver and Lock Screen"), value: "both" },
                        { text: qsTr("On Lock Screen"), value: "lock" },
                        { text: qsTr("Never"), value: "never" },
                    ]
                    current: Preferences.all.largeClock ?? "both"
                    onChosen: (v) => Preferences.set("largeClock", v)
                }
            }
            FormRow {
                label: qsTr("Clock style")
                PopUpButton {
                    items: [
                        { text: qsTr("Default"), value: "default" },
                        { text: qsTr("Serif"), value: "serif" },
                        { text: qsTr("Monospaced"), value: "mono" },
                    ]
                    current: Preferences.all.lockClockFont ?? "default"
                    onChosen: (v) => Preferences.set("lockClockFont", v)
                }
            }
            FormRow {
                label: qsTr("Clock weight")
                PopUpButton {
                    items: [
                        { text: qsTr("Light"), value: "light" },
                        { text: qsTr("Regular"), value: "regular" },
                        { text: qsTr("Semibold"), value: "semibold" },
                        { text: qsTr("Bold"), value: "bold" },
                    ]
                    current: Preferences.all.lockClockWeight ?? "bold"
                    onChosen: (v) => Preferences.set("lockClockWeight", v)
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: clockSheet.accepted()
            }
        ]
    }
}
