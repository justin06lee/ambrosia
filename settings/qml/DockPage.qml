import QtCore
import QtQuick
import Ambrosia
import Settings

// Desktop & Dock, as System Settings lays it out, with what acts on our side:
// the Dock (the shell draws it), KWin's minimize effect, double-click, edges
// and corners, and the default browser. Left out: Minimize into application
// icon (a minimized window never takes a place of its own), recent apps in
// the Dock (not built), desktop items, Stage Manager and widgets (none here),
// tabs, keep-changes and quit-closes (apps' own), Hold ⌥ and tile margins,
// Mission Control's options, Shortcuts… and the help button.
Page {
    id: page
    softScrollEdge: true

    readonly property var pinnedFolders: Array.from(Preferences.all.dockFolders ?? [])
    function localStdPath(loc) {
        return String(StandardPaths.writableLocation(loc) ?? "").replace(/^file:\/\//, "").replace(/\/+$/, "");
    }
    function toggleDockFolder(path) {
        if (!path) return;
        const cur = Array.from(Preferences.all.dockFolders ?? []);
        Preferences.set("dockFolders", cur.includes(path) ? cur.filter(p => p !== path) : cur.concat([path]));
    }

    SectionHeading {
        first: true
        text: qsTr("Dock")
    }
    Box {
        Item {
            width: parent.width
            height: 69
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10.5
                spacing: 1.5
                Label { text: qsTr("Size") }
                // From 28 to 96 points; our 52 is a little over a third along.
                Slider {
                    trackWidth: 200
                    ticks: 2
                    captions: [qsTr("Small"), qsTr("Large")]
                    value: (Preferences.dockSize - 28) / 68
                    onMoved: (value) => Preferences.dockSize = Math.round(28 + value * 68)
                }
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: 238
                y: 10.5
                spacing: 1.5
                Label { text: qsTr("Magnification") }
                Item {
                    width: 220
                    height: magSlider.implicitHeight
                    Slider {
                        id: magSlider
                        trackWidth: 220
                        ticks: 0
                        captions: [qsTr("Off"), qsTr("Large")]
                        value: Preferences.dockMagnification
                        onMoved: (value) => Preferences.dockMagnification = value < 0.03 ? 0 : value
                    }
                    Repeater {
                        model: [34.75, 209.75]
                        Rectangle {
                            required property real modelData
                            anchors.left: parent.left
                            anchors.leftMargin: modelData - width / 2
                            y: (Look.sliderKnobHeight + Look.sliderTrack) / 2 + 2.5
                            width: 2
                            height: 2
                            radius: 1
                            color: Look.dark ? "#7b7a7a" : "#c4c4c4"
                        }
                    }
                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 24.5
                        y: Look.sliderKnobHeight + 2.5
                        style: Theme.text.caption
                        font.pixelSize: 10
                        font.weight: 400
                        color: Theme.color.label.primary
                        text: qsTr("Small")
                    }
                }
            }
        }
    }
    Box {
        Item {
            width: parent.width
            height: 37
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                text: qsTr("Dock position on screen")
            }
            PopUpButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                items: [
                    { text: qsTr("Left"), value: "left" },
                    { text: qsTr("Bottom"), value: "bottom" },
                    { text: qsTr("Right"), value: "right" },
                ]
                current: Preferences.dockPosition
                onChosen: (value) => Preferences.dockPosition = value
            }
        }
        Item {
            width: parent.width
            height: 37.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                text: qsTr("Minimized window animation")
            }
            PopUpButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                items: [
                    { text: qsTr("Genie Effect"), value: "genie" },
                    { text: qsTr("Scale Effect"), value: "scale" },
                ]
                current: Windowing.minimizeEffect
                onChosen: (value) => Windowing.minimizeEffect = value
            }
        }
        Item {
            width: parent.width
            height: 37
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                text: qsTr("Window title bar double-click action")
            }
            PopUpButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                items: [
                    { text: qsTr("Zoom"), value: "Maximize" },
                    { text: qsTr("Minimize"), value: "Minimize" },
                    { text: qsTr("Do Nothing"), value: "Nothing" },
                ]
                current: Windowing.titleBarDoubleClick
                onChosen: (value) => Windowing.titleBarDoubleClick = value
            }
        }
        Item {
            width: parent.width
            height: 37
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                text: qsTr("Minimize windows into application icon")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.dockMinimizeToApp ?? false
                onToggled: Preferences.set("dockMinimizeToApp", !checked)
            }
        }
    }
    Box {
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Automatically hide and show the Dock")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.dockAutohide
                onToggled: Preferences.dockAutohide = !Preferences.dockAutohide
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Animate opening applications")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.dockBounce
                onToggled: Preferences.dockBounce = !Preferences.dockBounce
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Show indicators for open applications")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.dockIndicators
                onToggled: Preferences.dockIndicators = !Preferences.dockIndicators
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Show suggested and recent apps in Dock")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.dockRecents ?? true
                onToggled: Preferences.set("dockRecents", !checked)
            }
        }
    }

    SectionHeading { text: qsTr("Desktop & Stage Manager") }
    Box {
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Show items")
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: 17
                CheckBox {
                    text: qsTr("On Desktop")
                    checked: Preferences.all.desktopShowItems ?? true
                    onToggled: Preferences.set("desktopShowItems", !checked)
                }
                CheckBox {
                    text: qsTr("In Stage Manager")
                    checked: Preferences.all.stageManagerShowItems ?? false
                    onToggled: Preferences.set("stageManagerShowItems", !checked)
                }
            }
        }
        Item {
            width: parent.width
            height: 66
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: wallClickPop.left
                anchors.rightMargin: 14
                spacing: 2
                Label { text: qsTr("Click wallpaper to show desktop") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Click wallpaper to move windows out of the way, revealing your desktop items and widgets.")
                }
            }
            PopUpButton {
                id: wallClickPop
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 6.5
                items: [
                    { text: qsTr("Always"), value: "always" },
                    { text: qsTr("Only in Stage Manager"), value: "stage" },
                ]
                current: Preferences.all.clickWallpaperToShowDesktop ?? "always"
                onChosen: (v) => Preferences.set("clickWallpaperToShowDesktop", v)
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Stage Manager")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.stageManager ?? false
                onToggled: Preferences.set("stageManager", !checked)
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Use Stacks on Desktop")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.desktopStacks ?? false
                onToggled: Preferences.set("desktopStacks", !checked)
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Group Stacks by")
            }
            PopUpButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                enabled: Preferences.all.desktopStacks ?? false
                items: [
                    { text: qsTr("Kind"), value: "kind" },
                    { text: qsTr("Date Modified"), value: "date" },
                ]
                current: Preferences.all.desktopStackGroup ?? "kind"
                onChosen: (value) => Preferences.set("desktopStackGroup", value)
            }
        }
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Desktop icon size")
            }
            PopUpButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                items: [
                    { text: qsTr("Small"), value: 48 },
                    { text: qsTr("Default"), value: 0 },
                    { text: qsTr("Large"), value: 80 },
                ]
                current: (Preferences.all.desktopIconSize === 48 || Preferences.all.desktopIconSize === 80) ? Preferences.all.desktopIconSize : 0
                onChosen: (value) => Preferences.set("desktopIconSize", value)
            }
        }
    }
    Box {
        FormRow {
            visible: Windowing.browsers.length > 0
            label: qsTr("Default web browser")
            PopUpButton {
                items: Windowing.browsers
                current: Windowing.browser
                onChosen: (value) => Windowing.browser = value
            }
        }
    }

    SectionHeading { text: qsTr("Widgets") }
    Box {
        FormRow {
            label: qsTr("Widget style")
            PopUpButton {
                items: [
                    { text: qsTr("Automatic"), value: "default" },
                    { text: qsTr("Dark"), value: "dark" },
                    { text: qsTr("Clear"), value: "clear" },
                    { text: qsTr("Tinted"), value: "tinted" },
                ]
                current: Preferences.all.iconStyle ?? "default"
                onChosen: (v) => Preferences.set("iconStyle", v)
            }
        }
        FormRow {
            label: qsTr("Notification Center widgets")
            PushButton {
                text: qsTr("Reset Widgets")
                enabled: (Preferences.all.ncHiddenWidgets ?? []).length > 0
                    || JSON.stringify(Preferences.all.ncWidgetOrder ?? ["calendar", "weather", "reminders", "batteries", "worldclock", "notes"])
                        !== JSON.stringify(["calendar", "weather", "reminders", "batteries", "worldclock", "notes"])
                onClicked: {
                    Preferences.set("ncHiddenWidgets", []);
                    Preferences.set("ncWidgetOrder", ["calendar", "weather", "reminders", "batteries", "worldclock", "notes"]);
                }
            }
        }
    }

    Box {
        Item {
            width: parent.width
            height: 36.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Pinned Dock folders")
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10
                CheckBox {
                    readonly property string dirPath: page.localStdPath(StandardPaths.DocumentsLocation)
                    text: qsTr("Documents")
                    checked: page.pinnedFolders.includes(dirPath)
                    onToggled: page.toggleDockFolder(dirPath)
                }
                CheckBox {
                    readonly property string dirPath: page.localStdPath(StandardPaths.DesktopLocation)
                    text: qsTr("Desktop")
                    checked: page.pinnedFolders.includes(dirPath)
                    onToggled: page.toggleDockFolder(dirPath)
                }
                CheckBox {
                    readonly property string dirPath: page.localStdPath(StandardPaths.PicturesLocation)
                    text: qsTr("Pictures")
                    checked: page.pinnedFolders.includes(dirPath)
                    onToggled: page.toggleDockFolder(dirPath)
                }
            }
        }
    }

    SectionHeading { text: qsTr("Windows") }
    Box {
        Item {
            objectName: "dockCloseWindowsRow"
            width: parent.width
            height: 66
            enabled: false
            opacity: 0.55
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: closeWinUnavailable.left
                anchors.rightMargin: 12
                spacing: 2
                Label { text: qsTr("Close windows when quitting an application") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("When enabled, open documents and windows will not be restored when you re-open an application.")
                }
            }
            Label {
                id: closeWinUnavailable
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
    }
    Box {
        FormRow {
            objectName: "dockTileAtEdgesRow"
            height: 36.5
            label: qsTr("Drag windows to left or right edge of screen to tile")
            Switch {
                checked: Windowing.tileAtEdges
                onToggled: Windowing.tileAtEdges = !Windowing.tileAtEdges
            }
        }
        FormRow {
            height: 36.5
            label: qsTr("Drag windows to menu bar to fill screen")
            Switch {
                checked: Windowing.fillAtTop
                onToggled: Windowing.fillAtTop = !Windowing.fillAtTop
            }
        }
        FormRow {
            objectName: "dockHoldOptionToTileRow"
            height: 36.5
            enabled: false
            opacity: 0.55
            label: qsTr("Hold \u2325 key while dragging windows to tile")
            Label {
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        FormRow {
            objectName: "dockTileMarginsRow"
            height: 36.5
            label: qsTr("Tiled windows have margins")
            Switch {
                checked: Windowing.tileMargins
                onToggled: Windowing.tileMargins = !Windowing.tileMargins
            }
        }
    }

    Column {
        width: Look.boxWidth
        topPadding: 20.5
        bottomPadding: 0
        spacing: 2
        Label {
            anchors.left: parent.left
            anchors.leftMargin: Look.boxPadding
            text: qsTr("Mission Control")
            style: Theme.text.headline
            font.weight: 600
        }
        Label {
            anchors.left: parent.left
            anchors.leftMargin: Look.boxPadding
            width: 440
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.label.secondary
            lineHeightMode: Text.FixedHeight
            lineHeight: 13.5
            text: qsTr("Mission Control shows an overview of your open windows and thumbnails of full-screen applications, all arranged in a unified view.")
        }
    }
    Box {
        FormRow {
            objectName: "dockMcAutoRearrangeRow"
            height: 36.5
            enabled: false
            opacity: 0.55
            label: qsTr("Automatically rearrange Spaces based on most recent use")
            Label {
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            objectName: "dockMcSwitchSpaceRow"
            width: parent.width
            height: 52
            enabled: false
            opacity: 0.55
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 10
                anchors.right: mcSwitchSpaceUnavailable.left
                anchors.rightMargin: 12
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: 16
                text: qsTr("When switching to an application, switch to a Space with open windows for the application")
            }
            Label {
                id: mcSwitchSpaceUnavailable
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        FormRow {
            objectName: "dockMcGroupByAppRow"
            height: 36.5
            enabled: false
            opacity: 0.55
            label: qsTr("Group windows by application")
            Label {
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        FormRow {
            objectName: "dockMcSeparateSpacesRow"
            height: 36.5
            enabled: false
            opacity: 0.55
            label: qsTr("Displays have separate Spaces")
            Label {
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        FormRow {
            objectName: "dockMcDragToTopRow"
            height: 36.5
            enabled: false
            opacity: 0.55
            label: qsTr("Drag windows to top of screen to enter Mission Control")
            Label {
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: 34
        Row {
            anchors.right: parent.right
            y: 10
            spacing: Look.footerSpacing
            PushButton {
                onWindow: true
                text: qsTr("Shortcuts\u2026")
                onClicked: page.settings.choose("keyboard")
            }
            PushButton {
                onWindow: true
                text: qsTr("Hot Corners\u2026")
                onClicked: corners.open = true
            }
            HelpButton {
                topic: "dock"
            }
        }
    }

    HotCornersSheet {
        id: corners
        settings: page.settings
    }
}
