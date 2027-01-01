import QtQuick
import Ambrosia
import Settings

// Displays, as System Settings lays it out: the displays in a band across
// the top, then the one chosen's scale (Larger Text … More Space),
// brightness where it can be dimmed, color profile, refresh rate and
// rotation; Advanced… and Night Shift… (their sheets) at the foot. True Tone and the
// TV's options are Apple's and left out.
Item {
    id: page

    required property var settings
    readonly property bool underToolbar: false
    readonly property bool showsTitle: true
    readonly property bool scrolled: false
    property alias scrollPage: scrollPage

    property int chosen: 0
    readonly property var display: Displays.list[Math.min(chosen, Displays.list.length - 1)] ?? null
    function secondaryDisplay() {
        if (page.display && !(page.display.primary ?? false))
            return page.display;
        for (let i = 0; i < Displays.list.length; i++) {
            if (!(Displays.list[i].primary ?? false))
                return Displays.list[i];
        }
        return page.display;
    }

    // Fixed display band pinned below the toolbar (y=0..158); cards scroll beneath it.
    Item {
        id: band
        anchors.left: parent.left
        anchors.right: parent.right
        y: 0
        height: Look.displayBand

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: Look.bandTop }
                GradientStop { position: 1.0; color: Look.bandBottom }
            }
        }
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            y: Look.displayBand - 1
            height: 1
            color: Look.bandRule
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            Repeater {
                model: Displays.list
                Item {
                    id: slot
                    required property var modelData
                    required property int index
                    width: Math.min(304, page.width / Math.max(1, Displays.list.length))
                    height: Look.displayBand
                    activeFocusOnTab: Displays.list.length > 1
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: slot.modelData.name
                    Accessible.checked: slot.index === page.chosen
                    Keys.onPressed: (event) => {
                        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                            page.chosen = slot.index;
                            event.accepted = true;
                        }
                    }
                    Rectangle {
                        visible: slot.activeFocus && slot.focusReason === Qt.TabFocusReason
                        x: preview.x - 4; y: preview.y - 4
                        width: preview.width + 8; height: preview.height + 8
                        radius: 6; color: "transparent"; border.width: 2; border.color: Look.focusRing
                    }

                    // Sleek vector monitor / laptop preview silhouette (120×76 pt),
                    // matching macOS 26 Displays band without external asset paths.
                    Item {
                        id: preview
                        x: (parent.width - width) / 2
                        y: 38.5
                        width: 120
                        height: 76.5

                        // Outer bezel
                        Rectangle {
                            anchors.left: parent.left
                            y: 0
                            width: 120
                            height: 70
                            radius: 4
                            color: "#141414"
                            border.width: 1
                            border.color: Theme.dark ? "#464544" : "#b8b8b8"

                            // Inner screen with warm twilight-horizon wallpaper preview
                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 3
                                radius: 1.5
                                clip: true
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: "#2b3954" }
                                    GradientStop { position: 0.45; color: "#765d69" }
                                    GradientStop { position: 0.72; color: "#c98b5b" }
                                    GradientStop { position: 0.85; color: "#44383b" }
                                    GradientStop { position: 1.0; color: "#222026" }
                                }
                                Rectangle {
                                    x: parent.width * 0.14
                                    y: parent.height * 0.66
                                    width: parent.width * 0.72
                                    height: parent.height * 0.34
                                    radius: 10
                                    color: "#2a2730"
                                    opacity: 0.55
                                }
                            }
                        }
                        // Chin / stand foot (laptop base when builtIn, slim monitor stand otherwise)
                        Rectangle {
                            visible: !slot.modelData.builtIn
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 70
                            width: 24
                            height: 4.5
                            color: Theme.dark ? "#484746" : "#a8a8a8"
                        }
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: slot.modelData.builtIn ? 70 : 74
                            width: slot.modelData.builtIn ? 132 : 48
                            height: slot.modelData.builtIn ? 4.5 : 2.5
                            radius: 1.5
                            color: Theme.dark ? "#5a5958" : "#bdbdbd"
                        }
                    }
                    Label {
                        x: (parent.width - width) / 2
                        y: 124.5
                        text: slot.modelData.name
                        textFormat: Text.PlainText
                        font.weight: slot.index === page.chosen ? 700 : 400
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: page.chosen = slot.index
                    }
                }
            }
        }
        Rectangle {
            id: addDisplayBtn
            anchors.right: parent.right
            anchors.rightMargin: Look.margin
            y: Look.displayBand - 38
            width: 60
            height: Look.popupHeight
            radius: Look.pushRadius
            color: addDisplayMouse.pressed ? Look.facePressed : (Look.dark ? "#41403f" : "#e7e7e7")
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Add Display")
            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Down) {
                    addDisplayMenu.openUnder(addDisplayBtn);
                    event.accepted = true;
                }
            }
            Rectangle {
                visible: addDisplayBtn.activeFocus && addDisplayBtn.focusReason === Qt.TabFocusReason
                anchors.fill: parent; anchors.margins: -2.5
                radius: Look.pushRadius + 2; color: "transparent"; border.width: 2; border.color: Look.focusRing
            }
            Glyph {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                name: "plus"
                size: 15
                color: Theme.color.label.primary
            }
            Glyph {
                anchors.right: parent.right
                anchors.rightMargin: 9
                anchors.verticalCenter: parent.verticalCenter
                name: "chevronDown"
                size: 13
                color: Theme.color.label.primary
            }
            MouseArea {
                id: addDisplayMouse
                anchors.fill: parent
                onClicked: addDisplayMenu.openUnder(addDisplayBtn)
            }
            PopupMenu {
                id: addDisplayMenu
                items: Displays.list.length > 1 ? [
                    { text: qsTr("Detect Displays"), value: "detect" },
                    { text: qsTr("Display Mode…"), value: "mode" },
                    { text: qsTr("Display Arrangement…"), value: "arrange" },
                ] : [
                    { text: qsTr("Detect Displays"), value: "detect" },
                    { text: qsTr("Display Arrangement…"), value: "arrange" },
                ]
                onChosen: (v) => {
                    if (v === "detect") Displays.read();
                    else if (v === "mode") displayModeSheet.open = true;
                    else advancedSheet.open = true;
                }
            }
        }
    }

    Page {
        id: scrollPage
        anchors.left: parent.left
        anchors.right: parent.right
        y: Look.displayBand
        height: Math.max(0, page.height - Look.displayBand)
        underToolbar: false
        topPad: 22.5
        settings: page.settings

    // The scale, as what the display looks like: larger text to more space.
    Item {
        visible: page.display !== null && !Displays.showAsList
        width: Look.boxWidth
        height: 118
        Box {
            width: parent.width
            Item {
                id: scales
                readonly property var choices: page.display?.scales ?? []
                readonly property real pitch: Math.min(112, 365 / Math.max(1, choices.length - 1))
                width: parent.width
                height: 108

                // Delicate macOS 26 horizontal guide line connecting "Larger Text" to "More Space".
                Rectangle {
                    visible: scales.choices.length > 1
                    x: scales.width / 2 - (scales.choices.length - 1) * scales.pitch / 2 + 44
                    y: 80
                    width: Math.max(0, (scales.choices.length - 1) * scales.pitch - 88)
                    height: 1
                    color: Look.dark ? "#605f5d" : "#cacaca"
                }
                Repeater {
                    model: scales.choices
                    Item {
                        id: choice
                        required property var modelData
                        required property int index
                        readonly property bool isDefault: Math.abs(modelData.scale - page.display.defaultScale) < 0.01
                        x: scales.width / 2 + (index - (scales.choices.length - 1) / 2) * scales.pitch - 24.5
                        y: 19
                        width: 49
                        height: 49
                        activeFocusOnTab: true
                        Accessible.role: Accessible.RadioButton
                        Accessible.name: choice.modelData.width + " × " + choice.modelData.height
                        Accessible.checked: Math.abs(page.display.scale - choice.modelData.scale) < 0.01
                        Keys.onPressed: (event) => {
                            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                Displays.setScale(page.display.id, choice.modelData.scale);
                                event.accepted = true;
                            }
                        }
                        Rectangle {
                            visible: choice.activeFocus && choice.focusReason === Qt.TabFocusReason
                            anchors.fill: parent; anchors.margins: -3
                            radius: 10; color: "transparent"; border.width: 2; border.color: Look.focusRing
                        }

                        ScaleTile {
                            anchors.fill: parent
                            factor: choice.modelData.scale
                            rank: scales.choices.length > 1 ? 1.0 - choice.index / (scales.choices.length - 1) : 0.5
                            chosen: Math.abs(page.display.scale - choice.modelData.scale) < 0.01
                        }
                        Label {
                            x: (parent.width - width) / 2
                            y: 55
                            style: Theme.text.caption
                            text: choice.index === 0 ? qsTr("Larger Text")
                                : choice.index === scales.choices.length - 1 ? qsTr("More Space")
                                : (choice.isDefault && Math.abs(page.display.scale - choice.modelData.scale) < 0.01) ? qsTr("Default") : ""
                            font.weight: choice.isDefault ? 600 : 500
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: Displays.setScale(page.display.id, choice.modelData.scale)
                        }
                    }
                }
            }
        }
    }

    // Advanced…'s list of sizes in place of the tiles' scale: not photographed
    // on the Mac (it would mean changing its setting), laid out as our lists are.
    Box {
        visible: page.display !== null && Displays.showAsList
        Repeater {
            model: Displays.showAsList ? (page.display?.scales ?? []) : []
            Item {
                id: size
                required property var modelData
                readonly property bool chosen: Math.abs(modelData.scale - (page.display?.scale ?? 0)) < 0.01
                width: parent.width
                height: 36
                Glyph {
                    visible: size.chosen
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    name: "tick"
                    size: 16
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 36
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: Math.abs(size.modelData.scale - (page.display?.defaultScale ?? 0)) < 0.01
                        ? qsTr("%1 × %2 (Default)").arg(size.modelData.width).arg(size.modelData.height)
                        : qsTr("%1 × %2").arg(size.modelData.width).arg(size.modelData.height)
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: Displays.setScale(page.display.id, size.modelData.scale)
                }
            }
        }
    }
    Box {
        visible: page.display?.dimmable ?? false
        FormRow {
            height: 39
            label: qsTr("Brightness")
            firstLine: 16
            Slider {
                minGlyph: "sunLow"
                maxGlyph: "sunHigh"
                minSize: 16.5
                maxSize: 18
                value: page.display?.brightness ?? 1
                onMoved: (value) => Displays.setBrightness(page.display.id, value)
            }
        }
    }

    Box {
        visible: page.display !== null && Displays.list.length > 1
        Item {
            width: parent.width
            height: 37.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Use as")
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                PushButton {
                    objectName: "displayModeBtn"
                    text: qsTr("Mode…")
                    onClicked: displayModeSheet.open = true
                }
                PopUpButton {
                    items: {
                        const mainName = Displays.list[0]?.name ?? qsTr("Main Display");
                        const opts = [{ text: qsTr("Main display"), value: "main" }];
                        if (!(page.display?.primary ?? true)) {
                            opts.push({ text: qsTr("Extended display"), value: "extended" });
                            opts.push({ text: qsTr("Mirror for %1").arg(mainName), value: "mirror" });
                        }
                        return opts;
                    }
                    current: page.display?.useAs ?? "main"
                    onChosen: (v) => Displays.setUseAs(page.display.id, v)
                }
            }
        }
    }

    Box {
        visible: page.display !== null
        Item {
            width: parent.width
            height: 37.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Color profile")
            }
            PopUpButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                items: (page.display?.profiles ?? []).map(profile => ({ text: profile.name, value: profile.id }))
                current: page.display?.profile ?? ""
                onChosen: (value) => Displays.setProfile(page.display.id, value)
            }
        }
    }
    Box {
        visible: page.display !== null
        Item {
            visible: page.display !== null && (!page.display.builtIn || page.display.rates.length > 1)
            width: parent.width
            height: 37
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Refresh rate")
            }
            PopUpButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                items: (page.display?.rates ?? []).map(rate => ({ text: rate.text, value: rate.id }))
                current: page.display?.rate ?? ""
                onChosen: (value) => Displays.setRate(page.display.id, value)
            }
        }
        Item {
            objectName: "displaysHdrRow"
            readonly property bool canHdr: page.display?.hdrCapable ?? false
            width: parent.width
            height: 51.5
            enabled: canHdr
            opacity: canHdr ? 1 : 0.55
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.right: parent.canHdr ? hdrSwitch.left : hdrUnavailable.left
                anchors.rightMargin: 14
                y: 11
                spacing: 1.5
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("High Dynamic Range")
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    text: qsTr("Automatically adjust the display to show high dynamic range content.")
                }
            }
            Switch {
                id: hdrSwitch
                objectName: "displaysHdrSwitch"
                visible: parent.canHdr
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 11
                checked: page.display?.hdr ?? false
                onToggled: Displays.setHdr(page.display.id, !checked)
            }
            Label {
                id: hdrUnavailable
                visible: !parent.canHdr
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 12.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
    }
    Box {
        visible: page.display !== null && !page.display.builtIn
        Item {
            width: parent.width
            height: 37.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Rotation")
            }
            PopUpButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                items: [
                    { text: qsTr("Standard"), value: "0" },
                    { text: qsTr("90°"), value: "90" },
                    { text: qsTr("180°"), value: "180" },
                    { text: qsTr("270°"), value: "270" },
                ]
                current: page.display?.rotation ?? "0"
                onChosen: (value) => Displays.setRotation(page.display.id, value)
            }
        }
    }
    Box {
        visible: page.display !== null
        Item {
            objectName: "displaysTvConnectRow"
            width: parent.width
            height: 66
            enabled: false
            opacity: 0.55
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 11
                anchors.right: tvUnavailable.left
                anchors.rightMargin: 14
                spacing: 2
                Label { text: qsTr("When connected to TV") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Choose what to show or use the TV as a secondary display.")
                }
            }
            Label {
                id: tvUnavailable
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 12.5
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
    }
    // 20 under what's above, as the page's foot.
    Item {
        width: Look.boxWidth
        height: 37
        Row {
            anchors.right: parent.right
            y: 10
            spacing: Look.footerSpacing
            PushButton {
                onWindow: true
                text: qsTr("Advanced…")
                onClicked: advancedSheet.open = true
            }
            PushButton {
                onWindow: true
                text: qsTr("Night Shift…")
                onClicked: nightSheet.open = true
            }
            HelpButton {
                topic: "displays"
            }
        }
    }
    }
    NightShiftSheet {
        id: nightSheet
        settings: page.settings
    }
    DisplaysAdvancedSheet {
        id: advancedSheet
        settings: page.settings
    }
    Sheet {
        id: displayModeSheet
        objectName: "displayModeSheet"
        settings: page.settings
        chromeless: true
        sheetWidth: 486
        onAccepted: close()
        DisplayConnectedModePane {
            objectName: "displayConnectedModePane"
            onMirrorDisplaysClicked: {
                const target = page.secondaryDisplay();
                if (target)
                    Displays.setUseAs(target.id, "mirror");
                displayModeSheet.close();
            }
            onExtendDesktopClicked: {
                const target = page.secondaryDisplay();
                if (target)
                    Displays.setUseAs(target.id, "extended");
                displayModeSheet.close();
            }
        }
    }
}
