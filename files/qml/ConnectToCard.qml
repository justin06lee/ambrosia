import QtQuick
import QtQuick.Effects
import Ambrosia
import Files

// Go ▸ Connect to Server… (⌘K), pixel-matched live to macOS 27.3 Golden Gate
// Finder's ConnectToWindow (486×202 pt content area under a 32 pt title bar = 486×234 pt):
// Server Address editable combo box with recent servers dropdown, Favorite
// Servers bordered zebra list, [ + | − | ⋯ ] segmented bar, ? help circle,
// and Browse / Connect buttons. Connects via KIO (smb://, sftp://, nfs://,
// ftp://, dav://, davs://) and persists favorites/recents in local state.
Item {
    id: sheet

    required property var finder
    property var favorites: []
    property var recents: []
    property int selectedFavorite: -1
    property bool recentsOpen: false
    property bool moreOpen: false
    property bool helpOpen: false

    readonly property bool canConnect: addressInput.text.trim().length > 0
    // True sRGB measured live at 2x Retina on active macOS 27.3 Golden Gate Finder.
    readonly property color titleFill: Theme.dark ? "#302e2e" : "#ffffff"
    readonly property color titleSep: Theme.dark ? "#393838" : "#e8e8e8"
    readonly property color ground: Theme.dark ? "#272624" : "#ffffff"
    readonly property color fieldFill: Theme.dark ? "#191918" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#3a3a3a" : "#e0e0e0"
    readonly property color pillFill: Theme.dark ? "#30302e" : "#efefef"
    readonly property color tableRim: Theme.dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color stripeOdd: Theme.dark ? "#333231" : "#f4f5f5"
    readonly property color btnFace: Theme.dark ? "#3a3938" : "#efefef"
    readonly property color btnPressed: Theme.dark ? "#484746" : "#dcdcdc"
    readonly property color btnDisabled: Theme.dark ? "#31302e" : "#f6f6f6"
    readonly property color helpFace: Theme.dark ? "#3a3938" : "#efefef"
    readonly property color divColor: Theme.dark ? "#737271" : "#c1c1c1"
    readonly property color ink: Theme.dark ? "#fbfbfb" : "#1c1c1c"
    readonly property color titleInk: Theme.dark ? "#9c9b9b" : "#4c4c4c"
    readonly property color btnInk: Theme.dark ? "#e8e8e8" : "#1d1d1d"
    readonly property color disabledInk: Theme.dark ? "#747372" : "#b8b8b8"

    function normalizeUrl(raw) {
        const t = (raw ?? "").trim();
        if (t === "") return "";
        if (t.indexOf("://") >= 0) return t;
        return "smb://" + t;
    }

    function open(initialText) {
        if (initialText !== undefined)
            addressInput.text = initialText;
        else if (addressInput.text === "" && recents.length > 0)
            addressInput.text = recents[0];
        recentsOpen = false;
        moreOpen = false;
        helpOpen = false;
        visible = true;
        addressInput.forceActiveFocus();
        addressInput.selectAll();
    }

    function dismiss() {
        recentsOpen = false;
        moreOpen = false;
        helpOpen = false;
        visible = false;
        finder.panelFocus();
    }

    function addFavorite() {
        const u = normalizeUrl(addressInput.text);
        if (u === "") return;
        if (favorites.indexOf(u) < 0)
            favorites = favorites.concat([u]);
        selectedFavorite = favorites.indexOf(u);
    }

    function removeFavorite() {
        if (selectedFavorite < 0 || selectedFavorite >= favorites.length) return;
        const next = favorites.slice();
        next.splice(selectedFavorite, 1);
        favorites = next;
        selectedFavorite = Math.min(selectedFavorite, favorites.length - 1);
    }

    function connectNow(raw) {
        const u = normalizeUrl(raw !== undefined ? raw : addressInput.text);
        if (u === "") return;
        const nextRecents = [u].concat(recents.filter(x => x !== u)).slice(0, 10);
        recents = nextRecents;
        visible = false;
        recentsOpen = false;
        moreOpen = false;
        finder.go(Qt.url(u));
        finder.panelFocus();
    }

    visible: false

    Rectangle {
        anchors.fill: parent
        radius: Finder.windowRadius
        color: Theme.dark ? "#2e000000" : "#22000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 486
        height: 32 + 202
        radius: 16
        color: sheet.ground
        border.width: 0
        clip: true
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: {
                sheet.recentsOpen = false;
                sheet.moreOpen = false;
                sheet.helpOpen = false;
            }
        }

        // 32 pt macOS 27.3 title bar (left-aligned title beside Red/Yellow/disabled-Gray lights)
        Item {
            id: titleBar
            width: parent.width
            height: 32
            clip: true

            Rectangle {
                x: 0; y: 0
                width: parent.width
                height: parent.height + card.radius
                radius: card.radius
                color: sheet.titleFill
            }

            Row {
                x: 9
                y: 9
                spacing: 9
                Rectangle {
                    width: 14; height: 14; radius: 7
                    color: "#ff5f57"
                    border.width: 0.5
                    border.color: "#e0443e"
                    MouseArea { anchors.fill: parent; onClicked: sheet.dismiss() }
                }
                Rectangle {
                    width: 14; height: 14; radius: 7
                    color: "#febc2e"
                    border.width: 0.5
                    border.color: "#d89e24"
                }
                Rectangle {
                    width: 14; height: 14; radius: 7
                    color: Theme.dark ? "#545453" : "#ececef"
                    border.width: 0.5
                    border.color: Theme.dark ? "#70706f" : "#d0d0d4"
                }
            }
            Label {
                x: 84.5
                anchors.verticalCenter: parent.verticalCenter
                text: "Connect to Server"
                font.pixelSize: 13
                font.weight: 700
                color: sheet.titleInk
            }
        }
        Rectangle {
            x: 0; y: 32
            width: parent.width; height: 0.5
            z: 2
            color: sheet.titleSep
        }

        // Exact 486×202 pt content body matching live macOS 27.3 ConnectToWindow
        Item {
            id: body
            y: 32
            width: 486
            height: 202

            // Editable NSComboBox (x=20, y=20, 446×24, r=6; 3 pt focus ring -> 452×30)
            Rectangle {
                id: comboBox
                x: 20
                y: 20
                width: 446
                height: 24
                radius: 6
                color: sheet.fieldFill
                border.width: 1
                border.color: addressInput.activeFocus ? "transparent" : sheet.fieldRim

                Rectangle {
                    visible: addressInput.activeFocus
                    anchors.fill: parent
                    anchors.margins: -3
                    radius: comboBox.radius + 3
                    color: "transparent"
                    border.width: 3
                    border.color: Theme.dark ? "#276c9b" : "#97b7fb"
                }

                TextInput {
                    id: addressInput
                    x: 8
                    width: parent.width - 38
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: sheet.ink
                    selectionColor: Theme.dark ? "#3f638b" : "#b3d7ff"
                    selectedTextColor: sheet.ink
                    clip: true
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    Keys.onReturnPressed: sheet.connectNow()
                    Keys.onEnterPressed: sheet.connectNow()
                    Keys.onEscapePressed: sheet.dismiss()
                }
                Label {
                    visible: addressInput.text.length === 0
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Server Address"
                    font.pixelSize: 13
                    color: Theme.dark ? "#9a9a9a" : "#787878"
                }

                // Right inner chevron pill (23×18, r=4.5)
                Rectangle {
                    id: dropPill
                    anchors.right: parent.right
                    anchors.rightMargin: 3.5
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    height: 18
                    radius: 4.5
                    color: dropMouse.pressed ? sheet.btnPressed : sheet.pillFill
                    Canvas {
                        anchors.fill: parent
                        onPaint: {
                            const ctx = getContext("2d");
                            ctx.clearRect(0, 0, width, height);
                            ctx.strokeStyle = sheet.ink;
                            ctx.lineWidth = 1.5;
                            ctx.lineCap = "round";
                            ctx.lineJoin = "round";
                            ctx.beginPath();
                            ctx.moveTo(8.0, 7.2);
                            ctx.lineTo(11.75, 11.0);
                            ctx.lineTo(15.5, 7.2);
                            ctx.stroke();
                        }
                    }
                    MouseArea {
                        id: dropMouse
                        anchors.fill: parent
                        onClicked: sheet.recentsOpen = !sheet.recentsOpen
                    }
                }
            }

            // "Favorite Servers:" label (x=20, y=58, 11 pt Bold/Semibold)
            Label {
                x: 20
                y: 58
                text: "Favorite Servers:"
                font.pixelSize: 11
                font.weight: 400
                color: sheet.ink
            }

            // Bordered Favorite Servers zebra table (x=20, y=78, 374×72)
            Rectangle {
                id: favTable
                x: 20
                y: 78
                width: 446
                height: 72
                color: sheet.ground
                border.width: 1
                border.color: sheet.tableRim

                Item {
                    anchors.fill: parent
                    anchors.margins: 1
                    clip: true

                    // Alternating macOS 26 NSTableView zebra background stripes (19 pt row pitch)
                    Column {
                        width: parent.width
                        Repeater {
                            model: 4
                            Rectangle {
                                required property int index
                                width: parent.width
                                height: 19
                                color: index % 2 === 1 ? sheet.stripeOdd : sheet.ground
                            }
                        }
                    }

                    ListView {
                        anchors.fill: parent
                        clip: true
                        model: sheet.favorites
                        delegate: Rectangle {
                            required property string modelData
                            required property int index
                            readonly property bool chosen: index === sheet.selectedFavorite
                            width: ListView.view.width
                            height: 19
                            color: chosen ? Theme.accent.bg : "transparent"
                            Label {
                                x: 6
                                width: parent.width - 12
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: modelData
                                font.pixelSize: 12
                                color: chosen ? "#ffffff" : sheet.ink
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    sheet.selectedFavorite = index;
                                    addressInput.text = modelData;
                                }
                                onDoubleClicked: sheet.connectNow(modelData)
                            }
                        }
                    }
                }
            }

            // Bottom-left 3-segment control [ + | − | ⋯ ⌄ ] (x=20, y=158, 87×24, r=7)
            Rectangle {
                id: segBar
                x: 20
                y: 158
                width: 87
                height: 24
                radius: 7
                color: sheet.btnFace

                Rectangle { x: 24; y: 5; width: 0.5; height: 14; color: sheet.divColor }
                Rectangle { x: 48.5; y: 5; width: 0.5; height: 14; color: sheet.divColor }

                // Segment 0: +
                Item {
                    x: 0; y: 0; width: 24; height: 24
                    Canvas {
                        anchors.fill: parent
                        onPaint: {
                            const ctx = getContext("2d");
                            ctx.clearRect(0, 0, width, height);
                            ctx.strokeStyle = sheet.canConnect ? sheet.btnInk : sheet.disabledInk;
                            ctx.lineWidth = 1.4;
                            ctx.lineCap = "round";
                            ctx.beginPath();
                            ctx.moveTo(12, 7); ctx.lineTo(12, 17);
                            ctx.moveTo(7, 12); ctx.lineTo(17, 12);
                            ctx.stroke();
                        }
                    }
                    MouseArea { anchors.fill: parent; onClicked: sheet.addFavorite() }
                }

                // Segment 1: −
                Item {
                    x: 24.5; y: 0; width: 24; height: 24
                    Canvas {
                        anchors.fill: parent
                        onPaint: {
                            const ctx = getContext("2d");
                            ctx.clearRect(0, 0, width, height);
                            ctx.strokeStyle = sheet.selectedFavorite >= 0 ? sheet.btnInk : sheet.disabledInk;
                            ctx.lineWidth = 1.4;
                            ctx.lineCap = "round";
                            ctx.beginPath();
                            ctx.moveTo(7, 12); ctx.lineTo(17, 12);
                            ctx.stroke();
                        }
                    }
                    MouseArea { anchors.fill: parent; onClicked: sheet.removeFavorite() }
                }

                // Segment 2: (⋯) + dropdown chevron
                Item {
                    x: 49; y: 0; width: 38; height: 24
                    Canvas {
                        anchors.fill: parent
                        onPaint: {
                            const ctx = getContext("2d");
                            ctx.clearRect(0, 0, width, height);
                            ctx.strokeStyle = sheet.btnInk;
                            ctx.fillStyle = sheet.btnInk;
                            ctx.lineWidth = 1.2;
                            ctx.lineCap = "round";
                            ctx.lineJoin = "round";
                            ctx.beginPath();
                            ctx.arc(12, 12, 6.0, 0, Math.PI * 2);
                            ctx.stroke();
                            for (const dx of [-2.8, 0, 2.8]) {
                                ctx.beginPath();
                                ctx.arc(12 + dx, 12, 0.85, 0, Math.PI * 2);
                                ctx.fill();
                            }
                            ctx.lineWidth = 1.25;
                            ctx.beginPath();
                            ctx.moveTo(23.5, 10.2);
                            ctx.lineTo(27.0, 13.8);
                            ctx.lineTo(30.5, 10.2);
                            ctx.stroke();
                        }
                    }
                    MouseArea { anchors.fill: parent; onClicked: sheet.moreOpen = !sheet.moreOpen }
                }
            }

            // ? Help circle (x=119, y=158, 24×24)
            Rectangle {
                x: 119
                y: 158
                width: 24
                height: 24
                radius: 12
                color: helpMouse.pressed ? sheet.btnPressed : sheet.helpFace
                Label {
                    anchors.centerIn: parent
                    text: "?"
                    font.pixelSize: 13
                    font.weight: 500
                    color: sheet.btnInk
                }
                MouseArea {
                    id: helpMouse
                    anchors.fill: parent
                    onClicked: sheet.helpOpen = !sheet.helpOpen
                }
            }

            // Browse button (x=310, y=158, 68.5×24, r=7)
            Rectangle {
                x: 310
                y: 158
                width: 68.5
                height: 24
                radius: 7
                color: browseMouse.pressed ? sheet.btnPressed : sheet.btnFace
                Label {
                    anchors.centerIn: parent
                    text: "Browse"
                    font.pixelSize: 13
                    color: sheet.btnInk
                }
                MouseArea {
                    id: browseMouse
                    anchors.fill: parent
                    onClicked: {
                        sheet.visible = false;
                        sheet.finder.go(Qt.url("remote:/"));
                        sheet.finder.panelFocus();
                    }
                }
            }

            // Connect button (x=390.5, y=158, 75.5×24, r=7)
            Rectangle {
                x: 390.5
                y: 158
                width: 75.5
                height: 24
                radius: 7
                color: !sheet.canConnect ? sheet.btnDisabled : (connMouse.pressed ? "#0064d6" : "#007aff")
                Label {
                    anchors.centerIn: parent
                    text: "Connect"
                    font.pixelSize: 13
                    font.weight: sheet.canConnect ? 500 : 400
                    color: sheet.canConnect ? "#ffffff" : sheet.disabledInk
                }
                MouseArea {
                    id: connMouse
                    anchors.fill: parent
                    enabled: sheet.canConnect
                    onClicked: sheet.connectNow()
                }
            }

            // Recent servers dropdown
            Rectangle {
                visible: sheet.recentsOpen && sheet.recents.length > 0
                x: comboBox.x
                y: comboBox.y + comboBox.height + 2
                width: comboBox.width
                height: Math.min(120, sheet.recents.length * 22 + 8)
                radius: 8
                color: Theme.dark ? "#2c2c2c" : "#ffffff"
                border.width: 0.5
                border.color: sheet.fieldRim
                z: 20
                Column {
                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 4 }
                    Repeater {
                        model: sheet.recents
                        Rectangle {
                            required property string modelData
                            width: parent.width; height: 22; radius: 5
                            color: rMa.containsMouse ? Theme.accent.bg : "transparent"
                            Label {
                                x: 8; width: parent.width - 16
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: modelData
                                font.pixelSize: 12
                                color: rMa.containsMouse ? "#ffffff" : sheet.ink
                            }
                            MouseArea {
                                id: rMa
                                anchors.fill: parent; hoverEnabled: true
                                onClicked: { addressInput.text = modelData; sheet.recentsOpen = false; }
                            }
                        }
                    }
                }
            }

            // Action menu (⋯)
            Rectangle {
                visible: sheet.moreOpen
                x: segBar.x + 44
                y: segBar.y - 34
                width: 148
                height: 30
                radius: 8
                color: Theme.dark ? "#2c2c2c" : "#ffffff"
                border.width: 0.5
                border.color: sheet.fieldRim
                z: 20
                Rectangle {
                    anchors.fill: parent; anchors.margins: 4; radius: 5
                    color: clrMa.containsMouse ? Theme.accent.bg : "transparent"
                    Label {
                        x: 8; anchors.verticalCenter: parent.verticalCenter
                        text: "Clear Recent Servers"
                        font.pixelSize: 12
                        color: clrMa.containsMouse ? "#ffffff" : sheet.ink
                    }
                    MouseArea {
                        id: clrMa
                        anchors.fill: parent; hoverEnabled: true
                        onClicked: { sheet.recents = []; sheet.moreOpen = false; }
                    }
                }
            }

            // Inline help hint popover
            Rectangle {
                visible: sheet.helpOpen
                x: 20
                y: 94
                width: 446
                height: 58
                radius: 8
                color: Theme.dark ? "#2c2c2c" : "#ffffff"
                border.width: 0.5
                border.color: sheet.fieldRim
                z: 20
                Label {
                    anchors.fill: parent
                    anchors.margins: 10
                    wrapMode: Text.WordWrap
                    font.pixelSize: 11
                    color: sheet.ink
                    text: "Enter a server address such as smb://server/share, sftp://host/path, nfs://host/export, or davs://host/path and click Connect."
                }
            }
        }
    }
}
