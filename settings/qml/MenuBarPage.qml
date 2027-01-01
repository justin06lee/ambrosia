import QtQuick
import Ambrosia
import Settings

// Menu Bar, as macOS 27.3 Golden Gate System Settings lays it out: hiding,
// menu bar background, recent items count, Control Gallery suggestions,
// Menu Bar Options (Clock, Spotlight, Wi-Fi, Bluetooth, AirDrop, Battery,
// Focus, Screen Mirroring, Display, Sound, Now Playing), and app status items.
Page {
    id: page

    readonly property var hidden: Preferences.all.menuBarHidden ?? ["bluetooth", "airdrop", "fastUser", "timeMachine", "vpn", "weather"]
    readonly property var always: Preferences.all.menuBarAlways ?? ["sound"]
    readonly property var extras: (Preferences.all.menuBarExtras ?? []).map(each => {
        const parts = each.split("\t");
        return { id: parts[0], name: parts[1] || parts[0] };
    }).sort((a, b) => a.name.localeCompare(b.name))

    function toggled(list, key, on) {
        const others = list.filter(each => each !== key);
        return on ? others.concat([key]) : others;
    }

    component Control: Item {
        id: control
        property string key
        property string text
        property string glyph
        property string tint: "blue"
        property color glyphColor: tint === "white" ? "#007aff" : "white"
        // Shows while it has something to say, or always.
        property bool idles: false
        property bool weatherTile: false
        property var customItems: null
        property string customPrefKey: ""
        property string customDefault: ""
        property bool unavailable: false
        readonly property bool checked: !unavailable && !page.hidden.includes(control.key)
        width: parent.width
        height: 42
        opacity: unavailable ? 0.55 : 1.0
        CheckBox {
            objectName: "menuBarCheck_" + control.key
            anchors.left: parent.left
            anchors.leftMargin: 13.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            enabled: !control.unavailable
            checked: control.checked
            onToggled: if (!control.unavailable) Preferences.set("menuBarHidden", page.toggled(page.hidden, control.key, checked))
        }
        PaneIcon {
            visible: !control.weatherTile
            anchors.left: parent.left
            anchors.leftMargin: 38
            anchors.verticalCenter: parent.verticalCenter
            size: 20
            glyph: control.glyph
            tint: control.tint
            glyphColor: control.glyphColor
        }
        // Miniature Weather icon tile (sun + cumulus cloud on blue sky gradient)
        Rectangle {
            visible: control.weatherTile
            anchors.left: parent.left
            anchors.leftMargin: 38
            anchors.verticalCenter: parent.verticalCenter
            width: 20
            height: 20
            radius: 5
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#3c8cf4" }
                GradientStop { position: 1.0; color: "#1862d6" }
            }
            Item {
                anchors.fill: parent
                LayoutMirroring.enabled: false
                LayoutMirroring.childrenInherit: true
                Rectangle {
                    anchors.left: parent.left; anchors.leftMargin: 9.5; y: 3.5; width: 7; height: 7; radius: 3.5
                    color: "#ffd12e"
                }
                Rectangle {
                    anchors.left: parent.left; anchors.leftMargin: 5.5; y: 6.5; width: 7.5; height: 7.5; radius: 3.75
                    color: "#ffffff"
                }
                Rectangle {
                    anchors.left: parent.left; anchors.leftMargin: 3; y: 8.5; width: 12.5; height: 6.5; radius: 3.25
                    color: "#ffffff"
                }
            }
        }
        Label {
            anchors.left: parent.left
            anchors.leftMargin: 63.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: control.text
        }
        PopUpButton {
            visible: control.idles
            anchors.right: parent.right
            anchors.rightMargin: Look.boxPadding
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1.5
            items: [
                { text: qsTr("Show When Active"), value: false },
                { text: qsTr("Always Show"), value: true },
            ]
            current: page.always.includes(control.key)
            onChosen: (value) => Preferences.set("menuBarAlways", page.toggled(page.always, control.key, value))
        }
        PopUpButton {
            visible: !control.unavailable && control.customItems !== null
            enabled: control.checked
            anchors.right: parent.right
            anchors.rightMargin: Look.boxPadding
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1.5
            items: control.customItems ?? []
            current: Preferences.all[control.customPrefKey] ?? control.customDefault
            onChosen: (value) => Preferences.set(control.customPrefKey, value)
        }
        Label {
            visible: control.unavailable
            anchors.right: parent.right
            anchors.rightMargin: Look.boxPadding
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            color: Theme.color.label.secondary
            text: qsTr("Not available")
        }
    }

    Box {
        FormRow {
            height: 37.5
            label: qsTr("Automatically hide and show the menu bar")
            PopUpButton {
                items: [
                    { text: qsTr("Always"), value: "always" },
                    { text: qsTr("On Desktop Only"), value: "desktop" },
                    { text: qsTr("In Full Screen Only"), value: "fullscreen" },
                    { text: qsTr("Never"), value: "never" },
                ]
                current: Preferences.all.menuBarAutohide ?? "fullscreen"
                onChosen: (value) => Preferences.set("menuBarAutohide", value)
            }
        }
        FormRow {
            height: 36.5
            label: qsTr("Show menu bar background")
            Switch {
                checked: Preferences.all.menuBarBackground ?? false
                onToggled: Preferences.set("menuBarBackground", !checked)
            }
        }
        FormRow {
            height: 37
            label: qsTr("Recent documents, applications, and servers")
            PopUpButton {
                items: [
                    { text: qsTr("None"), value: 0 },
                    { text: "5", value: 5 },
                    { text: "10", value: 10 },
                    { text: "15", value: 15 },
                    { text: "20", value: 20 },
                    { text: "30", value: 30 },
                    { text: "50", value: 50 },
                ]
                current: Preferences.all.recentItemsLimit ?? 10
                onChosen: (value) => Preferences.set("recentItemsLimit", value)
            }
        }
    }

    Box {
        FormRow {
            objectName: "menuBarControlGalleryRow"
            height: 36.5
            enabled: false
            opacity: 0.55
            label: qsTr("Show suggestions in Control Gallery")
            Label {
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
    }

    SectionHeading { text: qsTr("Menu Bar Options") }
    Box {
        Item {
            width: parent.width
            height: 43
            PaneIcon {
                anchors.left: parent.left
                anchors.leftMargin: 38
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -1
                size: 20
                glyph: "datetime"
                tint: "gray"
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 63.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                text: qsTr("Clock")
            }
            PushButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -1
                text: qsTr("Clock Options…")
                onClicked: clock.open = true
            }
        }
        Control { key: "search"; text: qsTr("Spotlight"); glyph: "spotlight" }
        Control { key: "wifi"; text: qsTr("Wi‑Fi"); glyph: "wifi" }
        Control { key: "bluetooth"; text: qsTr("Bluetooth"); glyph: "bluetooth" }
        Control { key: "airdrop"; text: qsTr("AirDrop"); glyph: "airdrop"; tint: "white" }
        Control { key: "battery"; text: qsTr("Battery"); glyph: "battery"; tint: "green"; visible: App.hasBattery }
        Item {
            visible: App.hasBattery
            width: parent.width
            height: 43
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding + 30
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Show Percentage")
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.batteryPercentage === true
                onToggled: Preferences.set("batteryPercentage", !checked)
            }
        }
        Control { key: "focus"; text: qsTr("Focus"); glyph: "focus"; tint: "indigo"; idles: true }
        Control { key: "mirror"; text: qsTr("Screen Mirroring"); glyph: "screenMirroring"; tint: "teal"; idles: true }
        Control { key: "display"; text: qsTr("Display"); glyph: "displays"; tint: "blue"; idles: true }
        Control { key: "sound"; text: qsTr("Sound"); glyph: "sound"; tint: "pink"; idles: true }
        Control {
            key: "fastUser"
            unavailable: true
            height: 43.5
            text: qsTr("Fast User Switching")
            glyph: "fastUser"
            tint: "gray"
            customPrefKey: "fastUserDisplay"
            customDefault: "icon"
            customItems: [
                { text: qsTr("Icon"), value: "icon" },
                { text: qsTr("Full Name"), value: "fullName" },
                { text: qsTr("Account Name"), value: "accountName" },
            ]
        }
        Control { key: "input"; text: qsTr("Text Input"); glyph: "keyboard"; tint: "gray" }
        Control { key: "timeMachine"; unavailable: true; text: qsTr("Time Machine"); glyph: "timeMachine"; tint: "white"; glyphColor: "#00b49c" }
        Control { key: "vpn"; unavailable: true; text: qsTr("VPN"); glyph: "vpn"; tint: "blue" }
        Control { key: "weather"; unavailable: true; text: qsTr("Weather"); glyph: "weather"; tint: "blue"; weatherTile: true }
    }

    Column {
        width: Look.boxWidth
        topPadding: 22
        bottomPadding: 0.5
        spacing: 3
        Label {
            anchors.left: parent.left
            anchors.leftMargin: Look.boxPadding
            text: qsTr("Live Activities")
            style: Theme.text.headline
            font.weight: 600
        }
        Label {
            anchors.left: parent.left
            anchors.leftMargin: Look.boxPadding
            width: 438
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.label.secondary
            lineHeightMode: Text.FixedHeight
            lineHeight: 13.5
            text: qsTr("Follow ongoing activity with up-to-date information displayed in the Menu Bar. Live Activities can help you track updates and progress for tasks or events such as sports, timers, deliveries, live workouts, and more.")
        }
    }
    Box {
        Item {
            width: parent.width
            height: 40
            PaneIcon {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                size: 21
                glyph: "nowPlayingWave"
                tint: "white"
                glyphColor: "#ff2d55"
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 41.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Now Playing")
            }
            Switch {
                objectName: "menuBarLiveNowPlayingSwitch"
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.liveActivityNowPlaying ?? true
                onToggled: Preferences.set("liveActivityNowPlaying", !checked)
            }
        }
        Item {
            width: parent.width
            height: 40
            PaneIcon {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                size: 21
                glyph: "screenshot"
                tint: "white"
                glyphColor: "#2c2c2e"
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 41.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Screenshot")
            }
            Switch {
                objectName: "menuBarLiveScreenshotSwitch"
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.liveActivityScreenshot ?? true
                onToggled: Preferences.set("liveActivityScreenshot", !checked)
            }
        }
    }

    SectionHeading {
        visible: page.extras.length > 0
        text: qsTr("Allow in the Menu Bar")
    }
    Box {
        visible: page.extras.length > 0
        Repeater {
            model: page.extras
            Item {
                id: extra
                required property var modelData
                readonly property string key: "extra:" + modelData.id
                width: parent.width
                height: 43
                Image {
                    id: extraIcon
                    anchors.left: parent.left
                    anchors.leftMargin: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    width: 22
                    height: 22
                    sourceSize: Qt.size(44, 44)
                    visible: status === Image.Ready && implicitWidth > 0
                    source: "image://icon/" + extra.modelData.id
                }
                PaneIcon {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    size: 22
                    visible: !extraIcon.visible
                    glyph: "menubar"
                    tint: "gray"
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.boxPadding + 22 + 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: extra.modelData.name
                }
                Switch {
                    anchors.right: parent.right
                    anchors.rightMargin: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    checked: !page.hidden.includes(extra.key)
                    onToggled: Preferences.set("menuBarHidden", page.toggled(page.hidden, extra.key, checked))
                }
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: 35.5
        Row {
            anchors.right: parent.right
            y: 11.5
            spacing: Look.footerSpacing
            PushButton {
                onWindow: true
                text: qsTr("Menu Bar Controls\u2026")
                onClicked: page.settings.choose("controls")
            }
            PushButton {
                onWindow: true
                text: qsTr("Reset Control Center\u2026")
                onClicked: {
                    Preferences.set("menuBarOrder", ["input", "battery", "wifi", "bluetooth", "airdrop", "mirror", "display", "nowplaying", "sound", "hearing", "focus", "search"]);
                    Preferences.set("menuBarHidden", ["bluetooth", "airdrop", "fastUser", "timeMachine", "vpn", "weather"]);
                    Preferences.set("menuBarAlways", ["sound"]);
                }
            }
            HelpButton {
                topic: "menubar"
            }
        }
    }

    ClockOptionsSheet {
        id: clock
        settings: page.settings
    }
}
