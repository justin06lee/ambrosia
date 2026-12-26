import QtQuick
import Ambrosia
import Settings

// Menu Bar, as macOS 27.3 Golden Gate System Settings lays it out: hiding,
// menu bar background, recent items count, Control Gallery suggestions,
// Menu Bar Options (Clock, Spotlight, Wi-Fi, Bluetooth, AirDrop, Battery,
// Focus, Screen Mirroring, Display, Sound, Now Playing), and app status items.
Page {
    id: page

    readonly property var hidden: Preferences.all.menuBarHidden ?? ["bluetooth", "airdrop"]
    readonly property var always: Preferences.all.menuBarAlways ?? []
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
        // Shows while it has something to say, or always.
        property bool idles: false
        width: parent.width
        height: 42
        CheckBox {
            x: 13.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            checked: !page.hidden.includes(control.key)
            onToggled: Preferences.set("menuBarHidden", page.toggled(page.hidden, control.key, checked))
        }
        PaneIcon {
            x: 36.5
            anchors.verticalCenter: parent.verticalCenter
            size: 22
            glyph: control.glyph
            tint: control.tint
        }
        Label {
            x: 63.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: control.text
        }
        PopUpButton {
            visible: control.idles
            x: parent.width - Look.boxPadding - width
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1.5
            items: [
                { text: qsTr("Show When Active"), value: false },
                { text: qsTr("Always Show"), value: true },
            ]
            current: page.always.includes(control.key)
            onChosen: (value) => Preferences.set("menuBarAlways", page.toggled(page.always, control.key, value))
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
            height: 36.5
            label: qsTr("Show suggestions in Control Gallery")
            Switch {
                checked: Preferences.all.controlGallerySuggestions ?? true
                onToggled: Preferences.set("controlGallerySuggestions", !checked)
            }
        }
    }

    SectionHeading { text: qsTr("Menu Bar Options") }
    Box {
        Item {
            width: parent.width
            height: 43
            PaneIcon {
                x: 36.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -1
                size: 22
                glyph: "datetime"
                tint: "gray"
            }
            Label {
                x: 63.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                text: qsTr("Clock")
            }
            PushButton {
                x: parent.width - Look.boxPadding - width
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
                x: Look.boxPadding + 30
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Show Percentage")
            }
            Switch {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                checked: Preferences.all.batteryPercentage === true
                onToggled: Preferences.set("batteryPercentage", !checked)
            }
        }
        Control { key: "focus"; text: qsTr("Focus"); glyph: "focus"; tint: "indigo"; idles: true }
        Control { key: "mirror"; text: qsTr("Screen Mirroring"); glyph: "screenMirroring"; tint: "teal"; idles: true }
        Control { key: "display"; text: qsTr("Display"); glyph: "displays"; tint: "blue"; idles: true }
        Control { key: "sound"; text: qsTr("Sound"); glyph: "sound"; tint: "pink"; idles: true }
        Control { key: "hearing"; text: qsTr("Hearing"); glyph: "sound"; tint: "blue"; idles: true }
        Control { key: "nowplaying"; text: qsTr("Now Playing"); glyph: "play"; tint: "pink"; idles: true }
        FormRow {
            height: 43
            label: qsTr("Status item order")
            PushButton {
                text: qsTr("Reset Order")
                enabled: JSON.stringify(Preferences.all.menuBarOrder ?? ["input", "battery", "wifi", "bluetooth", "airdrop", "mirror", "display", "nowplaying", "sound", "hearing", "focus", "search"])
                    !== JSON.stringify(["input", "battery", "wifi", "bluetooth", "airdrop", "mirror", "display", "nowplaying", "sound", "hearing", "focus", "search"])
                onClicked: Preferences.set("menuBarOrder", ["input", "battery", "wifi", "bluetooth", "airdrop", "mirror", "display", "nowplaying", "sound", "hearing", "focus", "search"])
            }
        }
    }

    SectionHeading { text: qsTr("Allow in the Menu Bar") }
    Box {
        Item {
            visible: page.extras.length === 0
            width: parent.width
            height: 43
            Label {
                x: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.color.label.secondary
                text: qsTr("Apps appear here once they've put an item in the menu bar.")
            }
        }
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
                    x: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    width: 22
                    height: 22
                    sourceSize: Qt.size(44, 44)
                    visible: status === Image.Ready && implicitWidth > 0
                    source: "image://icon/" + extra.modelData.id
                }
                PaneIcon {
                    x: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    size: 22
                    visible: !extraIcon.visible
                    glyph: "menubar"
                    tint: "gray"
                }
                Label {
                    x: Look.boxPadding + 22 + 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: extra.modelData.name
                }
                Switch {
                    x: parent.width - Look.boxPadding - width
                    anchors.verticalCenter: parent.verticalCenter
                    checked: !page.hidden.includes(extra.key)
                    onToggled: Preferences.set("menuBarHidden", page.toggled(page.hidden, extra.key, checked))
                }
            }
        }
    }

    ClockOptionsSheet {
        id: clock
        settings: page.settings
    }
}
