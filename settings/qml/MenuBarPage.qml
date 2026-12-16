import QtQuick
import Ambrosia
import Settings

// Menu Bar, as macOS 26 System Settings lays it out: hiding, menu bar
// background, recent items count, Control Gallery suggestions, the Menu Bar
// Controls banner card with Add Controls…, the system controls list (Clock,
// Spotlight, Wi-Fi, Bluetooth, AirDrop, Battery, Focus, Sound, Now Playing),
// and Allow in the Menu Bar for app status items.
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
            checked: !page.hidden.includes(control.key)
            onToggled: Preferences.set("menuBarHidden", page.toggled(page.hidden, control.key, checked))
        }
        PaneIcon {
            x: 37
            anchors.verticalCenter: parent.verticalCenter
            size: 22
            glyph: control.glyph
            tint: control.tint
        }
        Label {
            x: 65
            anchors.verticalCenter: parent.verticalCenter
            text: control.text
        }
        PopUpButton {
            visible: control.idles
            x: parent.width - Look.boxPadding - width
            anchors.verticalCenter: parent.verticalCenter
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

    SectionHeading { text: qsTr("Menu Bar Controls") }
    Box {
        Item {
            width: parent.width
            height: 79
            clip: true

            Label {
                x: Look.boxPadding
                y: 12
                width: 295
                style: Theme.text.caption
                color: Theme.color.label.secondary
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                text: qsTr("System and app controls can be configured to\nappear in both Control Center and the menu bar.")
            }
            PushButton {
                x: Look.boxPadding
                y: 45
                text: qsTr("Add Controls…")
                onClicked: {}
            }

            // Miniature macOS 26 Menu Bar & Control Center diagram at top-right.
            Item {
                x: parent.width - 134
                y: 0
                width: 134
                height: 79
                // Top miniature menu bar strip
                Rectangle {
                    x: 8; y: 2; width: 126; height: 11; radius: 3
                    color: Look.dark ? "#3a3837" : "#e5e5e7"
                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 5
                        Repeater {
                            model: 7
                            Rectangle { width: 4; height: 4; radius: 2; color: Look.dark ? "#7d7b7a" : "#9c9c9f" }
                        }
                    }
                }
                // Miniature Control Center tiles grid
                Item {
                    x: 56; y: 17; width: 72; height: 56
                    readonly property color tileBg: Look.dark ? "#3e3c3b" : "#dedee1"
                    readonly property color tileRim: Look.dark ? "#5a5857" : "#cbcbd0"
                    // 2x2 top-left circular tiles
                    Rectangle { x: 0; y: 0; width: 14; height: 14; radius: 7; color: parent.tileBg; border.width: 0.7; border.color: parent.tileRim }
                    Rectangle { x: 18; y: 0; width: 14; height: 14; radius: 7; color: parent.tileBg; border.width: 0.7; border.color: parent.tileRim }
                    Rectangle { x: 0; y: 18; width: 14; height: 14; radius: 7; color: parent.tileBg; border.width: 0.7; border.color: parent.tileRim }
                    Rectangle { x: 18; y: 18; width: 14; height: 14; radius: 7; color: parent.tileBg; border.width: 0.7; border.color: parent.tileRim }
                    // Top-right 2x2 square tile (Now Playing)
                    Rectangle { x: 36; y: 0; width: 32; height: 32; radius: 8; color: parent.tileBg; border.width: 0.7; border.color: parent.tileRim }
                    // Bottom-left wide pill (Display/Sound)
                    Rectangle { x: 0; y: 36; width: 32; height: 14; radius: 7; color: parent.tileBg; border.width: 0.7; border.color: parent.tileRim }
                    // Bottom-right 2 circles
                    Rectangle { x: 36; y: 36; width: 14; height: 14; radius: 7; color: parent.tileBg; border.width: 0.7; border.color: parent.tileRim }
                    Rectangle { x: 54; y: 36; width: 14; height: 14; radius: 7; color: parent.tileBg; border.width: 0.7; border.color: parent.tileRim }
                }
            }
        }
    }

    Box {
        Item {
            width: parent.width
            height: 43
            PaneIcon {
                x: 37
                anchors.verticalCenter: parent.verticalCenter
                size: 22
                glyph: "datetime"
                tint: "gray"
            }
            Label {
                x: 65
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Clock")
            }
            PushButton {
                x: parent.width - Look.boxPadding - width
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Clock Options…")
                onClicked: clock.open = true
            }
        }
        Control { key: "search"; text: qsTr("Spotlight"); glyph: "spotlight" }
        Control { key: "wifi"; text: qsTr("Wi‑Fi"); glyph: "wifi" }
        Control { key: "bluetooth"; text: qsTr("Bluetooth"); glyph: "bluetooth" }
        Control { key: "airdrop"; text: qsTr("AirDrop"); glyph: "airdrop"; tint: "white" }
        Control { key: "battery"; text: qsTr("Battery"); glyph: "battery"; tint: "green"; visible: App.hasBattery }
        Control { key: "focus"; text: qsTr("Focus"); glyph: "focus"; tint: "indigo"; idles: true }
        Control { key: "sound"; text: qsTr("Sound"); glyph: "sound"; tint: "pink"; idles: true }
        Control { key: "nowplaying"; text: qsTr("Now Playing"); glyph: "play"; tint: "pink"; idles: true }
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
