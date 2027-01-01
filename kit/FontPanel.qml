import QtCore
import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia

// The Fonts panel an app of ours shows (Fonts.qml shows it), measured from
// macOS 27's in Dark (2026-11-28, raised behind everything by a program of
// our own): 470 by 270, the families down its left half, each after a
// tile 26 square saying Aa in it, 32 apart under the letter they begin
// with, the chosen one on a rounded fill with its name bold and its tile's
// letters in the accent color; right of a hairline, under a bar 38 tall
// holding the size and the search, the family's typefaces 30 apart, each
// written as it looks. A Mac's has its lights in the left half's top and
// no bar of its own (ours is the session's frame around this), collections
// to choose from where ours says All Fonts, and a button for text effects.
// `source` knows the fonts: families, styles(family) and style(family,
// name) saying { weight, italic }. It says `picked` at every change, and which it was.
Window {
    id: panel

    property var source: null
    property string family
    property int weight: 400
    property bool italic: false
    property real size: 12
    // `what`: "family", "face" or "size".
    signal picked(string family, int weight, bool italic, real size, string what)

    property bool dark: Theme.dark
    readonly property QtObject colors: dark ? Theme.darkColors : Theme.lightColors
    // Sampled in true sRGB from live active macOS 27.3 Golden Gate NSFontPanel (Dark & Light).
    readonly property color left: dark ? "#332b24" : "#f0efee"
    readonly property color right: dark ? "#272422" : "#ffffff"
    readonly property color barFill: dark ? "#272422" : "#ffffff"
    readonly property color divider: Theme.increaseContrast ? (dark ? "#8e8883" : "#8c8b8a") : (dark ? "#4b4a48" : "#dad9d8")
    readonly property color tile: dark ? "#181817" : "#ffffff"
    readonly property color chosenFamilyActive: Theme.accent.bg
    readonly property color chosenFamily: dark ? "#42403f" : "#dcdcdc"
    readonly property color chosenFace: dark ? "#464646" : "#dcdcdc"
    readonly property color field: dark ? "#181818" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#858682" : "#8c8c8c") : (dark ? "#3a3937" : "#d8d8d8")
    readonly property color capsule: dark ? "#464643" : "#fcfcfc"
    readonly property color ink: dark ? "#ebebea" : "#141414"
    readonly property color quiet: dark ? "#ecebeb" : "#1d1d1f"
    readonly property color faint: dark ? "#868584" : "#9c9c9e"

    property string wanted: ""
    property bool searching: false
    property bool previewShown: false
    property string collection: "all" // "all" | "preferred" | "favorites" | "recent" | "mono"
    property var favoriteFamilies: []
    property var favoriteFaces: []
    property var recentFamilies: []
    Settings {
        id: fontKept
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/ambrosia/fonts.conf"
        category: "panel"
        property string favoritesJson: "[]"
        property string recentsJson: "[]"
        property bool showPreview: false
    }
    Component.onCompleted: {
        previewShown = fontKept.showPreview;
        try {
            const f = JSON.parse(fontKept.favoritesJson || "[]");
            favoriteFamilies = Array.isArray(f) ? f.filter(x => typeof x === "string") : [];
        } catch (_) { favoriteFamilies = []; }
        try {
            const r = JSON.parse(fontKept.recentsJson || "[]");
            recentFamilies = Array.isArray(r) ? r.filter(x => typeof x === "string") : [];
        } catch (_) { recentFamilies = []; }
    }
    function toggleFavoriteFamily(name) {
        if (!name) return;
        const next = favoriteFamilies.includes(name)
            ? favoriteFamilies.filter(x => x !== name)
            : favoriteFamilies.concat([name]);
        favoriteFamilies = next;
        fontKept.favoritesJson = JSON.stringify(next);
    }
    function noteRecentFamily(name) {
        if (!name) return;
        const next = [name].concat(recentFamilies.filter(x => x !== name)).slice(0, 12);
        recentFamilies = next;
        fontKept.recentsJson = JSON.stringify(next);
    }
    function clearRecentFamilies() {
        recentFamilies = [];
        fontKept.recentsJson = "[]";
    }
    function copyText(text) {
        if (!text) return;
        fontClipHelper.text = text;
        fontClipHelper.selectAll();
        fontClipHelper.copy();
    }
    function stepFamily(delta) {
        const only = listed.filter(e => e.family !== "").map(e => e.family);
        if (only.length === 0) return;
        const cur = only.indexOf(family);
        const next = cur < 0 ? 0 : Math.max(0, Math.min(only.length - 1, cur + delta));
        chooseFamily(only[next]);
        Qt.callLater(reveal);
    }
    function sampleGlyph(familyName) {
        if (!familyName) return "Aa";
        if (/^(Apple ?SD|AppleMyungjo|GungSeo|HeadLineA|Nanum|Noto (Sans|Serif) KR|PCMyungjo|PilGi|Batang|Dotum|Gulim|Malgun)/i.test(familyName))
            return "동";
        if (/^(Hiragino|Yu ?Gothic|Yu ?Mincho|Noto (Sans|Serif) JP|Osaka)/i.test(familyName))
            return "あ";
        if (/^(PingFang|Songti|Heiti|Kaiti|STSong|STHeiti|Noto (Sans|Serif) (SC|TC|HK))/i.test(familyName))
            return "字";
        return "Aa";
    }
    readonly property string collectionTitle: collection === "preferred" ? qsTr("Preferred Languages")
        : collection === "favorites" ? qsTr("Favorites")
        : collection === "recent" ? qsTr("Recently Used")
        : collection === "mono" ? qsTr("Fixed Width")
        : qsTr("All Fonts")
    readonly property var families: source ? Array.from(source.families) : []
    // The families under their letters: { letter } or { family }.
    readonly property var listed: {
        const asked = wanted.trim().toLowerCase(), made = [];
        let pool = families;
        if (collection === "favorites")
            pool = families.filter(n => favoriteFamilies.includes(n));
        else if (collection === "recent")
            pool = recentFamilies.filter(n => families.includes(n));
        else if (collection === "mono")
            pool = families.filter(n => /mono|code|console|courier|menlo|consolas|fixed|term/i.test(n));
        let last = "";
        for (const name of pool) {
            if (asked !== "" && !name.toLowerCase().includes(asked))
                continue;
            const first = name.charAt(0).toUpperCase();
            const letter = /[A-Z]/.test(first) ? first : "#";
            if (letter !== last && asked === "" && collection !== "recent") {
                made.push({ letter: letter, family: "" });
                last = letter;
            }
            made.push({ letter: "", family: name });
        }
        return made;
    }
    // The family's typefaces: Regular & its italic/oblique first (matching
    // macOS 27.3 NSFontPanel), then remaining weights lightest to heaviest.
    readonly property var faces: {
        if (!source || family === "")
            return [];
        const all = Array.from(source.styles(family)).map(name => {
            const is = source.style(family, name);
            return { name: name, weight: is.weight, italic: is.italic ? 1 : 0 };
        });
        const rank = w => (w === 400 ? -1 : w);
        all.sort((a, b) => rank(a.weight) - rank(b.weight) || a.italic - b.italic);
        return all.map(each => each.name);
    }
    onFaceChanged: Qt.callLater(panel.revealFace)
    function revealFace() {
        const at = faces.indexOf(face);
        if (at >= 0)
            styles.positionViewAtIndex(at, ListView.Contain);
    }
    // The typeface in use: the one of the weight and slant.
    readonly property string face: {
        if (!source || family === "")
            return "";
        for (const name of faces) {
            const is = source.style(family, name);
            if (is.weight === weight && is.italic === italic)
                return name;
        }
        return "";
    }

    // A font shown (nobody is told).
    function present(family, weight, italic, size) {
        // A name the system only answers to (Helvetica) is shown as the
        // family that stands in for it here.
        if (!families.includes(family)) {
            probe.font.family = family;
            if (families.includes(probe.fontInfo.family))
                family = probe.fontInfo.family;
        }
        panel.family = family;
        panel.weight = weight;
        panel.italic = italic;
        panel.size = size;
        Qt.callLater(panel.reveal);
    }
    function reveal() {
        const at = listed.findIndex(entry => entry.family === family);
        if (at >= 0)
            names.positionViewAtIndex(at, ListView.Center);
    }
    function chooseFamily(name) {
        if (!source || name === family)
            return;
        family = name;
        noteRecentFamily(name);
        // The typeface of the same weight and slant if the family has it,
        // else its plain one.
        if (face === "") {
            const plain = faces.find(each => { const is = source.style(name, each); return is.weight === 400 && !is.italic; }) ?? faces[0];
            const is = plain !== undefined ? source.style(name, plain) : { weight: 400, italic: false };
            weight = is.weight;
            italic = is.italic;
        }
        picked(family, weight, italic, size, "family");
    }
    function chooseFace(name) {
        if (!source) return;
        const is = source.style(family, name);
        weight = is.weight;
        italic = is.italic;
        picked(family, weight, italic, size, "face");
    }
    function chooseSize(value) {
        const n = Number(value);
        if (!Number.isFinite(n))
            return;
        size = Math.max(1, Math.min(1000, Math.round(n * 10) / 10));
        picked(family, weight, italic, size, "size");
    }

    onVisibleChanged: {
        if (visible) {
            Qt.callLater(panel.reveal);
            Qt.callLater(panel.revealFace);
        }
    }
    Text { id: probe; visible: false }

    title: qsTr("Fonts")
    flags: Qt.Tool | Qt.FramelessWindowHint
    width: 470
    height: 270
    minimumWidth: 470
    minimumHeight: 200
    maximumWidth: 470
    color: "transparent"

    // ⌘W closes the panel. Not by a Shortcut: the key is the menu's Close
    // too, and with the panel belonging to a document's window Qt takes
    // the two for one window's and hands the key to each in turn, so the
    // document closed. Whatever has the keys here claims it before
    // shortcuts are looked at.
    function claims(event) {
        return (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))
            && !(event.modifiers & (Qt.ShiftModifier | Qt.AltModifier))
            && (event.key === Qt.Key_W || event.key === Qt.Key_Period);
    }

    component Words: Text {
        property int px: 13
        font.family: Theme.uiFont
        font.pixelSize: px
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(px, text)
        font.variableAxes: Theme.axesFor(px, panel.dark)
        color: panel.ink
        textFormat: Text.PlainText
        renderType: Text.NativeRendering
    }

    FocusScope {
        id: keys
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        focus: true
        Keys.onShortcutOverride: (event) => {
            if (panel.claims(event)) {
                event.accepted = true;
            } else if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && !(event.modifiers & (Qt.ShiftModifier | Qt.AltModifier))
                    && (event.key === Qt.Key_F || (event.key >= Qt.Key_1 && event.key <= Qt.Key_4))) {
                event.accepted = true;
            }
        }
        Keys.onPressed: (event) => {
            if (panel.claims(event)) {
                panel.close();
                event.accepted = true;
            } else if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && !(event.modifiers & Qt.AltModifier)) {
                if (event.key === Qt.Key_F) {
                    panel.searching = true;
                    asked.forceActiveFocus();
                    asked.selectAll();
                    event.accepted = true;
                } else if (event.key === Qt.Key_Plus || event.key === Qt.Key_Equal) {
                    panel.chooseSize(panel.size + 1);
                    event.accepted = true;
                } else if (event.key === Qt.Key_Minus) {
                    panel.chooseSize(panel.size - 1);
                    event.accepted = true;
                } else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_4) {
                    const cols = ["all", "favorites", "recent", "mono"];
                    panel.collection = cols[event.key - Qt.Key_1];
                    event.accepted = true;
                }
            } else if (event.key === Qt.Key_Up) {
                panel.stepFamily(-1);
                event.accepted = true;
            } else if (event.key === Qt.Key_Down) {
                panel.stepFamily(1);
                event.accepted = true;
            }
        }
        TextEdit {
            id: fontClipHelper
            visible: false
            width: 0
            height: 0
        }

        Rectangle {
            id: shell
            anchors.fill: parent
            radius: 14
            color: panel.right
            clip: true

            // The families: macOS 26 flush full-height sidebar (#f2f2f2 / #252525) with 1pt right divider.
            Rectangle {
                id: sidebarCard
                anchors.left: parent.left
                y: 0
                width: 235
                height: parent.height
                topLeftRadius: Theme.isRtl ? 0 : 14
                bottomLeftRadius: Theme.isRtl ? 0 : 14
                topRightRadius: Theme.isRtl ? 14 : 0
                bottomRightRadius: Theme.isRtl ? 14 : 0
                color: panel.left
                clip: true

                Item {
                    width: parent.width
                    height: 38
                    DragHandler {
                        target: null
                        onActiveChanged: if (active) panel.startSystemMove()
                    }
                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        y: 14
                        spacing: 7
                        HoverHandler { id: fontLightsHover }
                        Repeater {
                            model: 3
                            Rectangle {
                                id: fLight
                                required property int index
                                readonly property bool lit: (index === 0 || index === 2) && (panel.active || fontLightsHover.hovered)
                                width: 10
                                height: 10
                                radius: 5
                                color: "transparent"
                                readonly property color _litTop: fLight.index === 0 ? (panel.dark ? "#f8645a" : "#fd6860") : (panel.dark ? "#44c316" : "#59c923")
                                readonly property color _litMid: fLight.index === 0 ? (panel.dark ? "#f65246" : "#fc726a") : (panel.dark ? "#02bc00" : "#6bd241")
                                readonly property color _litBot: fLight.index === 0 ? (panel.dark ? "#ef6a61" : "#f7928c") : (panel.dark ? "#4fc33a" : "#9ee082")
                                readonly property color _litSpecDark: fLight.index === 0 ? "#f7c4bb" : "#b0f690"
                                readonly property color _litSideDark: fLight.index === 0 ? "#c93d33" : "#209400"
                                readonly property color _litRimLight: fLight.index === 0 ? "#dc5047" : "#44ac20"

                                Rectangle {
                                    visible: fLight.lit && panel.dark
                                    anchors.fill: parent
                                    radius: width / 2
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: fLight._litSpecDark }
                                        GradientStop { position: 0.26; color: fLight._litSideDark }
                                        GradientStop { position: 0.74; color: fLight._litSideDark }
                                        GradientStop { position: 1.0; color: fLight._litSpecDark }
                                    }
                                    Rectangle {
                                        anchors.fill: parent
                                        anchors.margins: 0.85
                                        radius: width / 2
                                        gradient: Gradient {
                                            GradientStop { position: 0.0; color: fLight._litTop }
                                            GradientStop { position: 0.45; color: fLight._litMid }
                                            GradientStop { position: 1.0; color: fLight._litBot }
                                        }
                                    }
                                }
                                Rectangle {
                                    visible: fLight.lit && !panel.dark
                                    anchors.fill: parent
                                    radius: width / 2
                                    border.width: 0.75
                                    border.color: fLight._litRimLight
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: fLight._litTop }
                                        GradientStop { position: 0.48; color: fLight._litMid }
                                        GradientStop { position: 1.0; color: fLight._litBot }
                                    }
                                }
                                Rectangle {
                                    visible: !fLight.lit && panel.dark
                                    anchors.fill: parent
                                    radius: width / 2
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: "#a8a7a5" }
                                        GradientStop { position: 0.28; color: "#555451" }
                                        GradientStop { position: 0.72; color: "#52514e" }
                                        GradientStop { position: 1.0; color: "#a4a3a1" }
                                    }
                                    Rectangle {
                                        anchors.fill: parent
                                        anchors.margins: 0.85
                                        radius: width / 2
                                        gradient: Gradient {
                                            GradientStop { position: 0.0; color: "#5b5a58" }
                                            GradientStop { position: 1.0; color: "#504f4c" }
                                        }
                                    }
                                }
                                Rectangle {
                                    visible: !fLight.lit && !panel.dark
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
                                Shape {
                                    anchors.fill: parent
                                    visible: fontLightsHover.hovered && fLight.index === 0
                                    scale: fLight.width / Theme.size.windowControls.diameter
                                    transformOrigin: Item.TopLeft
                                    preferredRendererType: Shape.CurveRenderer
                                    ShapePath {
                                        strokeWidth: -1
                                        fillColor: Theme.windowControls.closeGlyph
                                        PathSvg { path: Theme.windowGlyphs.close }
                                    }
                                }
                                TapHandler { enabled: fLight.index === 0; onTapped: panel.close() }
                            }
                        }
                    }
                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 71
                        y: 7.5
                        width: Math.max(82, allLabel.implicitWidth + 28)
                        height: 22.5
                        radius: height / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: panel.dark ? "#88827b" : "#dedede" }
                            GradientStop { position: 0.25; color: panel.dark ? "#54504c" : "#d4d4d4" }
                            GradientStop { position: 0.75; color: panel.dark ? "#54504c" : "#d4d4d4" }
                            GradientStop { position: 1.0; color: panel.dark ? "#847e77" : "#dcdcdc" }
                        }
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 0.75
                            radius: height / 2
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: panel.dark ? "#564e47" : "#f5f5f4" }
                                GradientStop { position: 0.5; color: panel.dark ? "#534b44" : "#f3f3f2" }
                                GradientStop { position: 1.0; color: panel.dark ? "#554d46" : "#f5f5f4" }
                            }
                        }
                        Words {
                            id: allLabel
                            anchors.left: parent.left
                            anchors.leftMargin: 7.5
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: 0.5
                            text: panel.collectionTitle
                            px: 11
                            font.weight: 400
                            color: panel.ink
                        }
                        Shape {
                            anchors.right: parent.right
                            anchors.rightMargin: 5
                            anchors.verticalCenter: parent.verticalCenter
                            width: 9
                            height: 9
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                strokeColor: panel.ink
                                strokeWidth: 1.45
                                fillColor: "transparent"
                                capStyle: ShapePath.RoundCap
                                joinStyle: ShapePath.RoundJoin
                                PathSvg { path: "M1.8 3.2L4.5 5.9L7.2 3.2" }
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: collectionMenu.open()
                        }
                        Platform.Menu {
                            id: collectionMenu
                            Platform.MenuItem { text: qsTr("All Fonts"); checkable: true; checked: panel.collection === "all"; onTriggered: panel.collection = "all" }
                            Platform.MenuItem { text: qsTr("Preferred Languages"); checkable: true; checked: panel.collection === "preferred"; onTriggered: panel.collection = "preferred" }
                            Platform.MenuItem { text: qsTr("Favorites"); checkable: true; checked: panel.collection === "favorites"; onTriggered: panel.collection = "favorites" }
                            Platform.MenuItem { text: qsTr("Recently Used"); checkable: true; checked: panel.collection === "recent"; onTriggered: panel.collection = "recent" }
                            Platform.MenuItem { text: qsTr("Fixed Width"); checkable: true; checked: panel.collection === "mono"; onTriggered: panel.collection = "mono" }
                            Platform.MenuSeparator { visible: panel.family !== "" }
                            Platform.MenuItem {
                                visible: panel.family !== ""
                                text: (panel.favoriteFamilies.includes(panel.family) ? qsTr("Remove “%1” from Favorites") : qsTr("Add “%1” to Favorites")).arg(String(panel.family).replace(/&/g, "&&"))
                                onTriggered: panel.toggleFavoriteFamily(panel.family)
                            }
                        }
                    }
                }
                ListView {
                    id: names
                    y: 33.5
                    topMargin: 0
                width: parent.width
                height: parent.height - y
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: panel.listed
                            ScrollKeeper { scopeKey: panel.collection + "|" + panel.wanted }
                Accessible.role: Accessible.List
                Accessible.name: qsTr("Families")
                Controls.ScrollBar.vertical: Controls.ScrollBar {
                    id: thumb
                    anchors.right: parent.right
                    anchors.rightMargin: 3
                    y: 4
                    width: 11.5
                    height: parent.height - 8
                    policy: Controls.ScrollBar.AlwaysOn
                    minimumSize: Math.min(1, 20 / Math.max(1, height))
                    background: Rectangle {
                        radius: width / 2
                        color: panel.dark ? "#433b35" : "#dedddc"
                    }
                    contentItem: Rectangle {
                        implicitWidth: 7.5
                        radius: 3.75
                        color: panel.dark ? "#6c655f" : "#a8a7a6"
                        opacity: thumb.active ? 1 : 0.92
                    }
                }
                delegate: Item {
                    id: row
                    required property var modelData
                    readonly property bool heading: modelData.family === ""
                    readonly property bool chosen: !heading && modelData.family === panel.family
                    width: names.width
                    height: heading ? 44 : 32
                    Accessible.role: heading ? Accessible.Heading : Accessible.ListItem
                    Accessible.name: heading ? modelData.letter : modelData.family

                    Words {
                        visible: row.heading
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        y: 22
                        text: row.modelData.letter
                        px: 11
                        font.weight: 700
                        color: panel.faint
                    }
                    Rectangle {
                        visible: row.chosen
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.right: parent.right
                        anchors.rightMargin: 27
                        y: 0.5
                        height: 30.5
                        radius: 10
                        color: panel.active ? panel.chosenFamilyActive : panel.chosenFamily
                    }
                    Rectangle {
                        visible: !row.heading
                        anchors.left: parent.left
                        anchors.leftMargin: 13
                        y: 3
                        width: 26
                        height: 26
                        radius: 6
                        color: panel.tile
                        border.width: panel.dark ? 0 : 0.5
                        border.color: "#10000000"
                        Text {
                            anchors.centerIn: parent
                            text: panel.sampleGlyph(row.modelData.family)
                            font.family: row.heading ? Theme.uiFont : row.modelData.family
                            font.pixelSize: 13
                            color: row.chosen ? Theme.accent.bg : panel.ink
                            renderType: Text.NativeRendering
                        }
                    }
                    Words {
                        visible: !row.heading
                        anchors.left: parent.left
                        anchors.leftMargin: 45
                        anchors.right: parent.right
                        anchors.rightMargin: 11
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: row.modelData.family
                        font.weight: row.chosen ? 700 : 400
                        color: row.chosen && panel.active ? "#ffffff" : panel.ink
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: !row.heading
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                familyContextMenu.targetFamily = row.modelData.family;
                                familyContextMenu.open();
                            } else {
                                panel.chooseFamily(row.modelData.family);
                            }
                        }
                    }
                }
                Platform.Menu {
                    id: familyContextMenu
                    property string targetFamily: ""
                    Platform.MenuItem {
                        text: (panel.favoriteFamilies.includes(familyContextMenu.targetFamily)
                            ? qsTr("Remove “%1” from Favorites")
                            : qsTr("Add “%1” to Favorites")).arg(String(familyContextMenu.targetFamily).replace(/&/g, "&&"))
                        enabled: familyContextMenu.targetFamily !== ""
                        onTriggered: panel.toggleFavoriteFamily(familyContextMenu.targetFamily)
                    }
                    Platform.MenuItem {
                        text: qsTr("Copy Font Name")
                        enabled: familyContextMenu.targetFamily !== ""
                        onTriggered: panel.copyText(familyContextMenu.targetFamily)
                    }
                }
            }
        }

        Rectangle {
            anchors.left: sidebarCard.right
            y: 0
            width: 0.5
            height: parent.height
            color: panel.divider
        }

        // The bar: the size, and the search.
        Rectangle {
            anchors.left: sidebarCard.right
            anchors.leftMargin: 1
            anchors.right: parent.right
            height: 38
            topRightRadius: Theme.isRtl ? 0 : 14
            topLeftRadius: Theme.isRtl ? 14 : 0
            color: panel.barFill
            Rectangle {
                visible: Theme.increaseContrast || Theme.showBorders
                y: parent.height - 0.5
                width: parent.width
                height: 0.5
                color: panel.divider
            }
            DragHandler {
                target: null
                onActiveChanged: if (active) panel.startSystemMove()
            }

            Rectangle {
                id: sizeField
                anchors.left: parent.left
                anchors.leftMargin: 2
                y: 8
                width: 56
                height: 22
                radius: 6
                color: panel.field
                border.width: 1
                border.color: sizeInput.activeFocus ? "transparent" : panel.fieldRim
                Rectangle {
                    visible: sizeInput.activeFocus
                    anchors.fill: parent
                    anchors.margins: -2.5
                    radius: parent.radius + 2.5
                    color: "transparent"
                    border.width: 2.5
                    border.color: Theme.accentName === "blue" ? (panel.dark ? "#296c99" : "#97b7fb") : Qt.alpha(Theme.accent.bg, panel.dark ? 0.55 : 0.42)
                }
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Size")
                readonly property string shownSize: String(Math.round(panel.size * 10) / 10)
                onShownSizeChanged: if (!sizeInput.activeFocus) sizeInput.text = shownSize
                Component.onCompleted: sizeInput.text = shownSize
                TextInput {
                    Keys.onShortcutOverride: (event) => event.accepted = panel.claims(event)
                    id: sizeInput
                    anchors.left: parent.left
                    anchors.leftMargin: 7
                    width: 24
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 1
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: 400
                    font.variableAxes: Theme.axesFor(12, panel.dark)
                    color: panel.ink
                    selectionColor: Theme.textHighlight
                    selectedTextColor: panel.ink
                    renderType: Text.NativeRendering
                    selectByMouse: true
                    clip: true
                    maximumLength: 5
                    activeFocusOnTab: true
                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("Size")
                    function commit() {
                        const typed = parseFloat(text);
                        if (Number.isFinite(typed) && typed !== panel.size)
                            panel.chooseSize(typed);
                        text = sizeField.shownSize;
                    }
                    onActiveFocusChanged: {
                        if (activeFocus)
                            selectAll();
                        else
                            commit();
                    }
                    Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } commit(); selectAll(); }
                    Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } commit(); selectAll(); }
                    Keys.onUpPressed: { commit(); panel.chooseSize(panel.size + 1); text = sizeField.shownSize; selectAll(); }
                    Keys.onDownPressed: { commit(); panel.chooseSize(panel.size - 1); text = sizeField.shownSize; selectAll(); }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                mouse.accepted = true;
                                sizeInput.forceActiveFocus();
                                sizeCtxMenu.open();
                            }
                        }
                    }
                    Platform.Menu {
                        id: sizeCtxMenu
                        Platform.MenuItem { text: qsTr("Undo"); enabled: sizeInput.canUndo; onTriggered: sizeInput.undo() }
                        Platform.MenuItem { text: qsTr("Redo"); enabled: sizeInput.canRedo; onTriggered: sizeInput.redo() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Cut"); enabled: sizeInput.selectedText.length > 0; onTriggered: sizeInput.cut() }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: sizeInput.selectedText.length > 0; onTriggered: sizeInput.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: sizeInput.canPaste; onTriggered: sizeInput.paste() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: sizeInput.text.length > 0; onTriggered: sizeInput.selectAll() }
                    }
                }
                // The usual sizes, under a chevron.
                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 3.5
                    y: 3.5
                    width: 20
                    height: 15
                    radius: 5
                    color: panel.dark ? "#393939" : "#e7e7e7"
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Sizes")
                    Shape {
                        anchors.centerIn: parent
                        width: 10
                        height: 10
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: panel.ink
                            strokeWidth: 1.6
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin
                            PathSvg { path: "M2 3.6L5 6.6L8 3.6" }
                        }
                    }
                    Item {
                        id: underSizes
                        anchors.left: parent.left
                        anchors.leftMargin: -32
                        y: parent.height + 5
                        width: 1
                        height: 1
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: sizes.open(underSizes)
                    }
                }
                Platform.Menu {
                    id: sizes
                    Instantiator {
                        model: [9, 10, 11, 12, 13, 14, 18, 24, 36, 48, 64, 72, 96, 144, 288]
                        delegate: Platform.MenuItem {
                            required property int modelData
                            text: String(modelData)
                            checkable: true
                            checked: modelData === panel.size
                            onTriggered: panel.chooseSize(modelData)
                        }
                        onObjectAdded: (index, object) => sizes.insertItem(index, object)
                        onObjectRemoved: (index, object) => sizes.removeItem(object)
                    }
                }
            }

            // macOS 26 Font Preview ("Aa") pill button right of size combobox.
            Rectangle {
                id: effectsBtn
                visible: !panel.searching
                anchors.left: parent.left
                anchors.leftMargin: 67
                y: 7.5
                width: 24.5
                height: 22.5
                radius: height / 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: panel.previewShown ? panel.chosenFamilyActive : (panel.dark ? "#7d7976" : "#dedede") }
                    GradientStop { position: 0.28; color: panel.previewShown ? panel.chosenFamilyActive : (panel.dark ? "#524f4c" : "#dcdcdc") }
                    GradientStop { position: 0.72; color: panel.previewShown ? panel.chosenFamilyActive : (panel.dark ? "#524f4c" : "#dcdcdc") }
                    GradientStop { position: 1.0; color: panel.previewShown ? panel.chosenFamilyActive : (panel.dark ? "#7b7672" : "#dcdcdc") }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 0.75
                    radius: height / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: panel.previewShown ? panel.chosenFamilyActive : (panel.dark ? "#53504d" : "#fcfcfc") }
                        GradientStop { position: 0.5; color: panel.previewShown ? panel.chosenFamilyActive : (panel.dark ? "#494743" : "#fafafa") }
                        GradientStop { position: 1.0; color: panel.previewShown ? panel.chosenFamilyActive : (panel.dark ? "#524f4b" : "#fcfcfc") }
                    }
                }
                Accessible.role: Accessible.Button
                Accessible.name: panel.previewShown ? qsTr("Hide Preview") : qsTr("Show Preview")
                Words {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 1
                    text: "Aa"
                    px: 12
                    font.weight: 400
                    color: panel.previewShown ? "#ffffff" : panel.ink
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        panel.previewShown = !panel.previewShown;
                        fontKept.showPreview = panel.previewShown;
                    }
                }
            }

            // macOS 26 overflow / typography menu ("»") pill button left of Search.
            Rectangle {
                id: moreBtn
                visible: !panel.searching
                anchors.left: parent.left
                anchors.leftMargin: 159.5
                y: 8
                width: 24
                height: 22
                radius: height / 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: panel.dark ? "#7d7976" : "#dedede" }
                    GradientStop { position: 0.28; color: panel.dark ? "#524f4c" : "#dcdcdc" }
                    GradientStop { position: 0.72; color: panel.dark ? "#524f4c" : "#dcdcdc" }
                    GradientStop { position: 1.0; color: panel.dark ? "#7b7672" : "#dcdcdc" }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 0.75
                    radius: height / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: panel.dark ? "#53504d" : "#fcfcfc" }
                        GradientStop { position: 0.5; color: panel.dark ? "#494743" : "#fafafa" }
                        GradientStop { position: 1.0; color: panel.dark ? "#524f4b" : "#fcfcfc" }
                    }
                }
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Font Actions")
                Shape {
                    id: moreChevron
                    anchors.centerIn: parent
                    width: 14
                    height: 12
                    preferredRendererType: Shape.CurveRenderer
                    transform: Scale { origin.x: moreChevron.width / 2; xScale: Theme.isRtl ? -1 : 1 }
                    ShapePath {
                        strokeColor: panel.ink
                        strokeWidth: 1.45
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: "M2.0 1.8L6.2 6.0L2.0 10.2M7.2 1.8L11.4 6.0L7.2 10.2" }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: fontActionsMenu.open(moreBtn)
                }
                Platform.Menu {
                    id: fontActionsMenu
                    Platform.MenuItem {
                        text: panel.previewShown ? qsTr("Hide Preview") : qsTr("Show Preview")
                        onTriggered: {
                            panel.previewShown = !panel.previewShown;
                            fontKept.showPreview = panel.previewShown;
                        }
                    }
                    Platform.MenuSeparator {}
                    Platform.MenuItem {
                        text: (panel.favoriteFamilies.includes(panel.family)
                            ? qsTr("Remove “%1” from Favorites")
                            : qsTr("Add “%1” to Favorites")).arg(String(panel.family).replace(/&/g, "&&"))
                        enabled: panel.family !== ""
                        onTriggered: panel.toggleFavoriteFamily(panel.family)
                    }
                    Platform.MenuItem {
                        text: qsTr("Copy Font Name")
                        enabled: panel.family !== ""
                        onTriggered: panel.copyText(panel.family + (panel.face ? " " + panel.face : ""))
                    }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Bigger"); onTriggered: panel.chooseSize(panel.size + 1) }
                    Platform.MenuItem { text: qsTr("Smaller"); onTriggered: panel.chooseSize(panel.size - 1) }
                    Platform.MenuSeparator { visible: panel.recentFamilies.length > 0 }
                    Platform.MenuItem {
                        text: qsTr("Clear Recently Used")
                        visible: panel.recentFamilies.length > 0
                        onTriggered: panel.clearRecentFamilies()
                    }
                }
            }

            // The search: a round button that opens into a field.
            Rectangle {
                id: search
                anchors.left: parent.left
                anchors.leftMargin: panel.searching ? 66 : 189.5
                y: 8
                width: panel.searching ? parent.width - 66 - 22.5 : 22
                height: 22
                radius: height / 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: panel.dark ? "#7d7976" : "#dedede" }
                    GradientStop { position: 0.28; color: panel.dark ? "#524f4c" : "#dcdcdc" }
                    GradientStop { position: 0.72; color: panel.dark ? "#524f4c" : "#dcdcdc" }
                    GradientStop { position: 1.0; color: panel.dark ? "#7b7672" : "#dcdcdc" }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 0.75
                    radius: height / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: panel.dark ? "#53504d" : "#fcfcfc" }
                        GradientStop { position: 0.5; color: panel.dark ? "#494743" : "#fafafa" }
                        GradientStop { position: 1.0; color: panel.dark ? "#524f4b" : "#fcfcfc" }
                    }
                }
                Accessible.role: panel.searching ? Accessible.EditableText : Accessible.Button
                Accessible.name: qsTr("Search")
                Shape {
                    anchors.left: parent.left
                    anchors.leftMargin: 4.5
                    y: 4.5
                    width: 13
                    height: 13
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: panel.ink
                        strokeWidth: 1.35
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        PathSvg { path: "M1.8 5.8a4 4 0 1 0 8 0a4 4 0 1 0-8 0M8.8 8.8L11.6 11.6" }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: !panel.searching
                    onClicked: {
                        panel.searching = true;
                        asked.forceActiveFocus();
                    }
                }
                TextInput {
                    Keys.onShortcutOverride: (event) => event.accepted = panel.claims(event)
                    id: asked
                    visible: panel.searching
                    anchors.left: parent.left
                    anchors.leftMargin: 22
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 400
                    font.variableAxes: ({ "opsz": 13 })
                    color: panel.ink
                    selectionColor: Theme.textHighlight
                    selectedTextColor: panel.ink
                    renderType: Text.NativeRendering
                    selectByMouse: true
                    clip: true
                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("Search Fonts")
                    onTextChanged: panel.wanted = text
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                        text = "";
                        panel.searching = false;
                        keys.forceActiveFocus();
                        Qt.callLater(panel.reveal);
                    }
                    onActiveFocusChanged: {
                        if (!activeFocus && text === "")
                            panel.searching = false;
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                mouse.accepted = true;
                                asked.forceActiveFocus();
                                searchCtxMenu.open();
                            }
                        }
                    }
                    Platform.Menu {
                        id: searchCtxMenu
                        Platform.MenuItem { text: qsTr("Undo"); enabled: asked.canUndo; onTriggered: asked.undo() }
                        Platform.MenuItem { text: qsTr("Redo"); enabled: asked.canRedo; onTriggered: asked.redo() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Cut"); enabled: asked.selectedText.length > 0; onTriggered: asked.cut() }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: asked.selectedText.length > 0; onTriggered: asked.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: asked.canPaste; onTriggered: asked.paste() }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: asked.text.length > 0; onTriggered: asked.selectAll() }
                    }
                }
            }
        }

        // The family's typefaces (or centered empty prompt matching macOS 26).
        Words {
            visible: panel.faces.length === 0
            anchors.left: sidebarCard.right
            anchors.leftMargin: 1
            anchors.right: parent.right
            y: 0
            height: parent.height
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Please select a font.")
            px: 14
            color: panel.faint
        }
        // Live Font Preview specimen card (toggled via the "Aa" pill button).
        Rectangle {
            id: previewBox
            visible: panel.previewShown && panel.family !== ""
            anchors.left: sidebarCard.right
            anchors.leftMargin: 1
            anchors.right: parent.right
            y: 38
            height: 64
            color: panel.dark ? "#201e1d" : "#f7f7f7"
            clip: true

            Text {
                anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: 14; rightMargin: 14; topMargin: 6 }
                height: 36
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                text: panel.family + (panel.face ? " " + panel.face : "")
                font.family: panel.family
                font.weight: panel.weight
                font.italic: panel.italic
                font.pixelSize: Math.max(11, Math.min(28, Math.round(panel.size)))
                color: panel.ink
            }
            Words {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: 5 }
                horizontalAlignment: Text.AlignHCenter
                text: Math.round(panel.size * 10) / 10 + " pt · AaBbCc 0123456789"
                px: 10
                color: panel.faint
            }
            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 0.5
                color: panel.divider
            }
        }

        ListView {
            id: styles
            anchors.left: sidebarCard.right
            anchors.leftMargin: 1
            anchors.right: parent.right
            y: previewBox.visible ? previewBox.y + previewBox.height : 38
            height: parent.height - y
            topMargin: 10
            bottomMargin: 10
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: panel.faces
                            ScrollKeeper { scopeKey: panel.family }
            Accessible.role: Accessible.List
            Accessible.name: qsTr("Typefaces")
            Controls.ScrollBar.vertical: Controls.ScrollBar {
                id: faceThumb
                anchors.right: parent.right
                anchors.rightMargin: 4
                y: 8
                width: 9.5
                height: parent.height - 16
                policy: Controls.ScrollBar.AlwaysOn
                background: Rectangle {
                    radius: width / 2
                    color: panel.dark ? "#33312f" : "#f5f5f5"
                }
                contentItem: Rectangle {
                    visible: faceThumb.size < 0.99
                    implicitWidth: 6
                    radius: 3
                    color: panel.dark ? "#7a7774" : "#b8b8b8"
                }
            }
            delegate: Item {
                id: faceRow
                required property string modelData
                readonly property bool chosen: modelData === panel.face
                readonly property bool isFav: panel.favoriteFamilies.includes(panel.family)
                width: styles.width
                height: 30
                Accessible.role: Accessible.ListItem
                Accessible.name: modelData
                Rectangle {
                    visible: faceRow.chosen
                    anchors.left: parent.left
                    anchors.leftMargin: 9
                    anchors.right: parent.right
                    anchors.rightMargin: 27
                    y: 0
                    height: 30
                    radius: 8
                    color: panel.chosenFace
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    anchors.right: parent.right
                    anchors.rightMargin: 62
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    text: faceRow.modelData
                    textFormat: Text.PlainText
                    readonly property var faceInfo: panel.source ? panel.source.style(panel.family, faceRow.modelData) : null
                    font.family: panel.family
                    font.styleName: faceRow.modelData
                    font.weight: faceInfo ? faceInfo.weight : 400
                    font.italic: faceInfo ? Boolean(faceInfo.italic) : false
                    font.hintingPreference: (faceInfo && faceInfo.weight < 400) ? Font.PreferFullHinting : Font.PreferNoHinting
                    font.pixelSize: 13
                    color: panel.ink
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: faceMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: panel.chooseFace(faceRow.modelData)
                }
                // macOS 27.3 favorite star on selected, starred, or hovered typeface row.
                Item {
                    visible: faceRow.chosen || panel.favoriteFaces.includes(faceRow.modelData) || faceMouse.containsMouse || starMouse.containsMouse
                    anchors.right: parent.right
                    anchors.rightMargin: 37.0
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    width: 21
                    height: 21
                    Accessible.role: Accessible.Button
                    Accessible.name: faceRow.isFav ? qsTr("Remove from Favorites") : qsTr("Add to Favorites")
                    Shape {
                        anchors.centerIn: parent
                        width: 17
                        height: 17
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: faceRow.isFav ? Theme.accent.bg : (panel.dark ? "#b8b7b6" : "#6c6c6e")
                            strokeWidth: 1.05
                            fillColor: faceRow.isFav ? Theme.accent.bg : "transparent"
                            joinStyle: ShapePath.RoundJoin
                            PathSvg { path: "M8.5 1.3L10.56 5.48L15.17 6.15L11.84 9.40L12.62 13.99L8.5 11.82L4.38 13.99L5.16 9.40L1.83 6.15L6.44 5.48Z" }
                        }
                    }
                    MouseArea {
                        id: starMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: panel.toggleFavoriteFamily(panel.family)
                    }
                }
            }
        }
        }
    }

    FocusTrap {
        active: panel.visible
        target: panel.contentItem
        returnFocusOnClose: false
    }
}
