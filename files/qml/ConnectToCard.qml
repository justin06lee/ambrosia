import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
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

    property var finder: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool forceFocus: false
    property var favorites: []
    property var recents: []
    property int selectedFavorite: -1
    property bool recentsOpen: false
    property bool moreOpen: false
    property bool helpOpen: false

    readonly property bool canConnect: addressInput.text.trim().length > 0
    // True sRGB measured in .deviceRGB 2x Retina on macOS 27.3 Golden Gate Finder.
    readonly property color titleFill: dark ? "#302e2e" : "#ffffff"
    readonly property color titleSep: dark ? "#393838" : "#e8e8e8"
    readonly property color ground: dark ? "#272624" : "#ffffff"
    readonly property color fieldFill: dark ? "#191918" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#383636" : "#d9d9d9")
    readonly property color pillFill: dark ? "#2c2c2c" : "#e9e9e9"
    readonly property color tableFill: dark ? "#272624" : "#ffffff"
    readonly property color tableRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#848280" : "#787878")
        : (dark ? "#3a3a3a" : "#e8e8e8")
    readonly property color stripeOdd: dark ? "#333231" : "#f4f5f5"
    readonly property color btnFace: dark ? "#3a3938" : "#efefef"
    readonly property color btnPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color btnDisabled: dark ? "#31302e" : "#f6f6f6"
    readonly property color helpFace: dark ? "#3a3938" : "#efefef"
    readonly property color divColor: dark ? "#646363" : "#b4b4b4"
    readonly property color ink: dark ? "#e1e1e1" : "#2c2c2c"
    readonly property color titleInk: dark ? "#a5a4a4" : "#565656"
    readonly property color btnInk: dark ? "#e4e4e3" : "#282828"
    readonly property color disabledInk: dark ? "#6a6a69" : "#bebebe"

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
        visible: !sheet.matchNib
        anchors.fill: parent
        radius: Finder.windowRadius
        color: sheet.dark ? "#2e000000" : "#22000000"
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
        height: (sheet.matchNib ? 0 : 32) + 202
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: 0
        clip: true
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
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
            visible: !sheet.matchNib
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
                anchors.left: parent.left
                anchors.leftMargin: 9
                y: 9
                spacing: 9
                // macOS 27.3 canonical spherical traffic lights (matching TrafficLights.qml): Close, Minimize, disabled Zoom.
                Repeater {
                    model: 3
                    Rectangle {
                        id: ctLight
                        required property int index
                        readonly property bool lit: index < 2
                        readonly property color _litTop: index === 0 ? (sheet.dark ? "#f8645a" : "#fd6860") : (sheet.dark ? "#fcb402" : "#f8b62c")
                        readonly property color _litMid: index === 0 ? (sheet.dark ? "#f65246" : "#fc726a") : (sheet.dark ? "#fcb200" : "#fdc02f")
                        readonly property color _litBot: index === 0 ? (sheet.dark ? "#ef6a61" : "#f7928c") : (sheet.dark ? "#fecf31" : "#ffd64e")
                        readonly property color _litRimLight: index === 0 ? "#dc5047" : "#d89722"
                        readonly property color _litSpecDark: index === 0 ? "#f7c4bb" : "#f7f66d"
                        readonly property color _litSideDark: index === 0 ? "#c93d33" : "#cc8e00"
                        width: 14
                        height: 14
                        radius: 7
                        color: "transparent"
                        Rectangle {
                            visible: ctLight.lit && sheet.dark
                            anchors.fill: parent
                            radius: width / 2
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: ctLight._litSpecDark }
                                GradientStop { position: 0.26; color: ctLight._litSideDark }
                                GradientStop { position: 0.74; color: ctLight._litSideDark }
                                GradientStop { position: 1.0; color: ctLight._litSpecDark }
                            }
                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 1
                                radius: width / 2
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: ctLight._litTop }
                                    GradientStop { position: 0.45; color: ctLight._litMid }
                                    GradientStop { position: 1.0; color: ctLight._litBot }
                                }
                            }
                        }
                        Rectangle {
                            visible: ctLight.lit && !sheet.dark
                            anchors.fill: parent
                            radius: width / 2
                            border.width: 0.85
                            border.color: ctLight._litRimLight
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: ctLight._litTop }
                                GradientStop { position: 0.48; color: ctLight._litMid }
                                GradientStop { position: 1.0; color: ctLight._litBot }
                            }
                        }
                        Rectangle {
                            visible: !ctLight.lit && sheet.dark
                            anchors.fill: parent
                            radius: width / 2
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "#b2b2b1" }
                                GradientStop { position: 0.28; color: "#555451" }
                                GradientStop { position: 0.72; color: "#52514e" }
                                GradientStop { position: 1.0; color: "#aeaead" }
                            }
                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 1
                                radius: width / 2
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: "#5b5a58" }
                                    GradientStop { position: 1.0; color: "#504f4c" }
                                }
                            }
                        }
                        Rectangle {
                            visible: !ctLight.lit && !sheet.dark
                            anchors.fill: parent
                            radius: width / 2
                            border.width: 0.75
                            border.color: "#d2d1d5"
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "#efeff0" }
                                GradientStop { position: 0.55; color: "#ebebee" }
                                GradientStop { position: 1.0; color: "#ececf1" }
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            enabled: ctLight.index === 0
                            onClicked: sheet.dismiss()
                        }
                    }
                }
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 84
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Connect to Server")
                font.pixelSize: 13
                font.weight: 700
                color: sheet.titleInk
            }
        }
        Rectangle {
            visible: !sheet.matchNib
            x: 0; y: 32
            width: parent.width; height: 0.5
            z: 2
            color: sheet.titleSep
        }

        // Exact 486×202 pt content body matching macOS 27.3 ConnectToWindow
        Item {
            id: body
            y: sheet.matchNib ? 0 : 32
            width: 486
            height: 202

            // Editable NSComboBox (outer rim 20, 20, 446×24, r=7)
            Rectangle {
                id: comboBox
                readonly property bool focused: addressInput.activeFocus || sheet.forceFocus
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 20
                height: 24
                radius: 7
                color: sheet.fieldFill
                border.width: 1
                border.color: focused ? "transparent" : sheet.fieldRim

                Rectangle {
                    visible: comboBox.focused
                    anchors.fill: parent
                    anchors.margins: -3
                    radius: comboBox.radius + 3
                    color: "transparent"
                    border.width: 3
                    border.color: Theme.accentName === "blue" ? (sheet.dark ? "#276c9b" : "#97b7fb") : Qt.alpha(Theme.accent.bg, sheet.dark ? 0.55 : 0.42)
                }

                TextInput {
                    id: addressInput
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.right: dropPill.left
                    anchors.rightMargin: 3
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 400
                    font.variableAxes: Theme.axesFor(13, sheet.dark)
                    color: sheet.ink
                    selectionColor: Theme.textHighlight
                    selectedTextColor: sheet.ink
                    clip: true
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.connectNow(); }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.connectNow(); }
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                    Keys.onPressed: (event) => {
                        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                            sheet.dismiss();
                            event.accepted = true;
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                mouse.accepted = true;
                                addressInput.forceActiveFocus();
                                addrCtxMenu.open();
                            }
                        }
                    }
                    Platform.Menu {
                        id: addrCtxMenu
                        onAboutToShow: if (sheet.finder && sheet.finder.menusOpen !== undefined) sheet.finder.menusOpen++
                        onAboutToHide: if (sheet.finder && sheet.finder.menusOpen !== undefined) sheet.finder.menusOpen = Math.max(0, sheet.finder.menusOpen - 1)
                        Platform.MenuItem { text: qsTr("Undo"); enabled: addressInput.canUndo; onTriggered: addressInput.undo() }
                        Platform.MenuItem { text: qsTr("Redo"); enabled: addressInput.canRedo; onTriggered: addressInput.redo() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Cut"); enabled: addressInput.selectedText.length > 0; onTriggered: addressInput.cut() }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: addressInput.selectedText.length > 0; onTriggered: addressInput.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: addressInput.canPaste; onTriggered: addressInput.paste() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: addressInput.text.length > 0; onTriggered: addressInput.selectAll() }
                    }
                }
                Label {
                    visible: addressInput.text.length === 0
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0
                    text: qsTr("Server Address")
                    font.pixelSize: 13
                    font.weight: 400
                    color: sheet.dark ? "#a1a1a0" : "#8b8b8b"
                }

                // Right inner chevron pill (24×18, r=4.5)
                Rectangle {
                    id: dropPill
                    anchors.right: parent.right
                    anchors.rightMargin: 3
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    height: 18
                    radius: 4.5
                    color: dropMouse.pressed ? sheet.btnPressed : sheet.pillFill
                    Canvas {
                        anchors.fill: parent
                        property color ink: sheet.ink
                        onInkChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d");
                            if (!ctx) return;
                            ctx.clearRect(0, 0, width, height);
                            ctx.strokeStyle = ink;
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

            // "Favorite Servers:" label (x=20, y=56.5, 11 pt)
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 56.5
                text: qsTr("Favorite Servers:")
                font.pixelSize: 11
                font.weight: 400
                color: sheet.ink
            }

            // Bordered Favorite Servers well (x=20, y=78, 446×72)
            Rectangle {
                id: favTable
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 78
                height: 72
                color: sheet.tableFill
                border.width: 1
                border.color: sheet.tableRim

                Item {
                    anchors.fill: parent
                    anchors.margins: 1
                    clip: true

                    // Always draw alternating 19 pt zebra stripes behind rows, matching macOS 27.3 NSTableView.
                    Repeater {
                        model: Math.ceil(parent.height / 19)
                        Rectangle {
                            required property int index
                            y: index * 19
                            width: parent.width
                            height: 19
                            visible: index % 2 === 1
                            color: sheet.stripeOdd
                        }
                    }

                    ListView {
                        anchors.fill: parent
                        clip: true
                        model: sheet.favorites
                ScrollKeeper { scopeKey: "favorites"; keyRole: "$self" }
                        delegate: Rectangle {
                            required property string modelData
                            required property int index
                            readonly property bool chosen: index === sheet.selectedFavorite
                            width: ListView.view.width
                            height: 19
                            color: chosen ? Theme.accent.bg : "transparent"
                            Label {
                                anchors.left: parent.left
                                anchors.leftMargin: 6
                                anchors.right: parent.right
                                anchors.rightMargin: 6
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

            // Bottom-left 3-segment control [ + | − | (⋯) ⌄ ] (x=20, y=158, 87×24, r=7)
            Rectangle {
                id: segBar
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 158
                width: 87
                height: 24
                radius: 7
                color: sheet.btnFace

                Item {
                    anchors.fill: parent
                    LayoutMirroring.enabled: false
                    LayoutMirroring.childrenInherit: true

                    Rectangle { x: 24; y: 5; width: 0.5; height: 14; color: sheet.divColor }
                    Rectangle { x: 48.5; y: 5; width: 0.5; height: 14; color: sheet.divColor }

                    // Segment 0: +
                    Item {
                        x: 0; y: 0; width: 24; height: 24
                        Canvas {
                            anchors.fill: parent
                            property color ink: sheet.canConnect ? sheet.btnInk : sheet.disabledInk
                            property bool active: sheet.canConnect
                            onInkChanged: requestPaint()
                            onActiveChanged: requestPaint()
                            onPaint: {
                                const ctx = getContext("2d");
                                if (!ctx) return;
                                ctx.clearRect(0, 0, width, height);
                                ctx.strokeStyle = ink;
                                ctx.lineWidth = 1.4;
                                ctx.lineCap = "round";
                                ctx.beginPath();
                                ctx.moveTo(12, 7); ctx.lineTo(12, 17);
                                ctx.moveTo(7, 12); ctx.lineTo(17, 12);
                                ctx.stroke();
                            }
                        }
                        MouseArea { anchors.fill: parent; enabled: sheet.canConnect; onClicked: sheet.addFavorite() }
                    }

                    // Segment 1: −
                    Item {
                        x: 24.5; y: 0; width: 24; height: 24
                        Canvas {
                            anchors.fill: parent
                            property color ink: sheet.selectedFavorite >= 0 ? sheet.btnInk : sheet.disabledInk
                            onInkChanged: requestPaint()
                            onPaint: {
                                const ctx = getContext("2d");
                                if (!ctx) return;
                                ctx.clearRect(0, 0, width, height);
                                ctx.strokeStyle = ink;
                                ctx.lineWidth = 1.4;
                                ctx.lineCap = "round";
                                ctx.beginPath();
                                ctx.moveTo(7, 12); ctx.lineTo(17, 12);
                                ctx.stroke();
                            }
                        }
                        MouseArea { anchors.fill: parent; enabled: sheet.selectedFavorite >= 0; onClicked: sheet.removeFavorite() }
                    }

                    // Segment 2: (⋯) ⌄
                    Item {
                        x: 49; y: 0; width: 38; height: 24
                        Canvas {
                            anchors.fill: parent
                            property color ink: sheet.btnInk
                            onInkChanged: requestPaint()
                            onPaint: {
                                const ctx = getContext("2d");
                                if (!ctx) return;
                                ctx.clearRect(0, 0, width, height);
                                ctx.strokeStyle = ink;
                                ctx.fillStyle = ink;
                                ctx.lineWidth = 1.25;
                                ctx.lineCap = "round";
                                ctx.lineJoin = "round";
                                ctx.beginPath();
                                ctx.arc(11.5, 12, 6.0, 0, Math.PI * 2);
                                ctx.stroke();
                                for (const dx of [-2.8, 0, 2.8]) {
                                    ctx.beginPath();
                                    ctx.arc(11.5 + dx, 12, 0.85, 0, Math.PI * 2);
                                    ctx.fill();
                                }
                                ctx.lineWidth = 1.3;
                                ctx.beginPath();
                                ctx.moveTo(23.5, 10.4);
                                ctx.lineTo(27.0, 13.9);
                                ctx.lineTo(30.5, 10.4);
                                ctx.stroke();
                            }
                        }
                        MouseArea { anchors.fill: parent; onClicked: sheet.moreOpen = !sheet.moreOpen }
                    }
                }
            }

            // ? Help circle (x=119, y=158, 24×24)
            Rectangle {
                anchors.left: segBar.right
                anchors.leftMargin: 12
                y: 158
                width: 24
                height: 24
                radius: 12
                color: helpMouse.pressed ? sheet.btnPressed : sheet.helpFace
                Label {
                    anchors.centerIn: parent
                    text: "?"
                    font.pixelSize: 15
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
                anchors.right: connectBtn.left
                anchors.rightMargin: 12
                y: 158
                width: 68.5
                height: 24
                radius: 7
                color: browseMouse.pressed ? sheet.btnPressed : sheet.btnFace
                border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                border.color: sheet.fieldRim
                Label {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr("Browse")
                    font.pixelSize: 13
                    font.weight: 400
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
                id: connectBtn
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 158
                width: 75.5
                height: 24
                radius: 7
                color: !sheet.canConnect ? sheet.btnDisabled : (connMouse.pressed ? Theme.accent.pressed : Theme.accent.bg)
                border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                border.color: sheet.fieldRim
                Label {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr("Connect")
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
                anchors.left: comboBox.left
                anchors.right: comboBox.right
                y: comboBox.y + comboBox.height + 2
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
                                anchors.left: parent.left
                                anchors.leftMargin: 8
                                anchors.right: parent.right
                                anchors.rightMargin: 8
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
                anchors.left: segBar.left
                anchors.leftMargin: 44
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
                        anchors.left: parent.left; anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Clear Recent Servers")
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
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 94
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
                    text: qsTr("Enter a server address such as smb://server/share, sftp://host/path, nfs://host/export, or davs://host/path and click Connect.")
                }
            }
        }
    }

    FocusTrap {
        target: card
        active: sheet.visible && !sheet.matchNib
        initialFocus: addressInput
        selectInitialText: true
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
}
