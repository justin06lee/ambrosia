import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia
import FontBook
import "fontbook.mjs" as Book

// The info pane, 250 wide beside the views: the chosen typeface's name and
// how many styles it has, its alphabet, and four parts that open by their
// headings (what it can write; its names; its copyright and what it lets
// be done with it; its file). With nothing chosen it says so.
Item {
    id: pane

    required property var window
    readonly property var family: window.infoFamily
    readonly property bool onTypefacePage: (window.opened ?? "") !== ""
    readonly property var details: family ? Library.details(family.family) : null
    readonly property var told: family ? Book.info(family, details) : null
    // Which parts are open, by key: kept while the window is.
    property var open: ({})
    readonly property real inner: width - 2 * Look.infoPad
    readonly property color ink: window.looksActive ? Look.text : Look.textInactive

    width: Look.infoWidth
    Accessible.role: Accessible.Pane
    Accessible.name: qsTr("Font Info")

    Rectangle { anchors.fill: parent; color: Look.infoFill }
    Rectangle { anchors.left: parent.left; width: 0.5; height: parent.height; color: Look.infoLeftRule }
    Rectangle { width: parent.width; height: 0.5; color: Look.infoTopRule }
    // Nothing under it takes the wheel or a click meant for it.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onWheel: (wheel) => wheel.accepted = true }

    Platform.Menu {
        id: infoMenu
        property string valueText: ""
        onAboutToShow: pane.window.menusOpen++
        onAboutToHide: pane.window.menusOpen = Math.max(0, pane.window.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Copy")
            enabled: infoMenu.valueText !== ""
            onTriggered: App.copyText(infoMenu.valueText)
        }
        Platform.MenuItem {
            text: qsTr("Copy Family Name")
            enabled: pane.family !== null
            onTriggered: if (pane.family) App.copyText(pane.family.family)
        }
        Platform.MenuSeparator { visible: pane.family !== null }
        Platform.MenuItem {
            text: qsTr("Reveal in Files")
            visible: pane.family !== null
            onTriggered: pane.window.revealSelected()
        }
    }

    Column {
        visible: pane.family === null
        anchors.centerIn: parent
        width: pane.inner
        spacing: 6
        Glyph {
            anchors.horizontalCenter: parent.horizontalCenter
            name: "infoRing"
            size: 56
            color: Look.heading
        }
        Item { width: 1; height: 2 }
        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("No Fonts Selected")
            font.weight: 700
            color: pane.ink
        }
        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: qsTr("Select a font to view its detailed information.")
            style: Theme.text.footnote
            color: Look.note
        }
    }

    component Part: Column {
        id: part
        property string key
        property string title
        property bool topRule: true
        readonly property bool isOpen: pane.open[key] === true
        default property alias body: content.data
        width: pane.inner
        Rectangle { visible: part.topRule; width: parent.width; height: 1; color: Look.infoRule }
        Item {
            id: partHead
            width: parent.width
            height: 52
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: part.isOpen ? qsTr("Collapse %1").arg(part.title) : qsTr("Expand %1").arg(part.title)
            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    const open = Object.assign({}, pane.open);
                    open[part.key] = !part.isOpen;
                    pane.open = open;
                    event.accepted = true;
                }
            }
            Rectangle {
                visible: partHead.activeFocus && partHead.focusReason === Qt.TabFocusReason
                anchors.fill: parent
                anchors.topMargin: 8; anchors.bottomMargin: 8
                anchors.leftMargin: -4; anchors.rightMargin: -4
                radius: 6
                color: "transparent"
                border.width: 2
                border.color: Theme.accent.bg
            }
            Label {
                anchors.left: parent.left
                anchors.right: partChevron.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: part.title
                font.pixelSize: 15
                weight: 700
                color: Look.infoHeading
            }
            Glyph {
                id: partChevron
                anchors.right: parent.right
                anchors.rightMargin: 5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 1
                name: part.isOpen ? "chevronDown" : "chevronRight"
                size: 11
                weight: 2.2
                color: Look.infoHeading
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    const open = Object.assign({}, pane.open);
                    open[part.key] = !part.isOpen;
                    pane.open = open;
                }
            }
        }
        Column {
            id: content
            visible: part.isOpen
            width: parent.width
            spacing: 12
            bottomPadding: 16
        }
    }
    // A name over what the font says for it; several sayings, each with
    // how many styles say it.
    component Rows: Repeater {
        delegate: Column {
            id: entry
            required property var modelData
            width: pane.inner
            spacing: 2
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignLeft
                text: qsTr(entry.modelData.label)
                style: Theme.text.footnote
                font.weight: 600
                color: Look.note
            }
            Repeater {
                model: entry.modelData.values
                Column {
                    required property var modelData
                    width: pane.inner
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        wrapMode: Text.Wrap
                        text: modelData.text === "Yes" || modelData.text === "No" ? qsTr(modelData.text) : modelData.text
                        color: pane.ink
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onClicked: {
                                infoMenu.valueText = modelData.text;
                                infoMenu.open();
                            }
                        }
                    }
                    Label {
                        visible: modelData.note !== ""
                        text: {
                            const m = /^(\d+) styles?$/.exec(String(modelData.note ?? ""));
                            return m && pane.window?.formatStyles ? pane.window.formatStyles(Number(m[1])) : modelData.note;
                        }
                        style: Theme.text.footnote
                        color: Look.note
                        bottomPadding: 4
                    }
                }
            }
        }
    }

    Flickable {
        visible: pane.family !== null
        anchors.fill: parent
        contentHeight: column.height + 20
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: ScrollThumb {}

        Column {
            id: column
            x: Look.infoPad
            y: pane.onTypefacePage ? 15 : 15.5
            width: pane.inner

            Label {
                width: parent.width
                height: pane.onTypefacePage ? 21 : implicitHeight
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.Wrap
                text: pane.family?.family ?? ""
                font.pixelSize: 17
                weight: 700
                font.letterSpacing: 0
                color: pane.window.looksActive ? (Theme.dark ? "#ffffff" : "#000000") : Look.textInactive
            }
            Item { width: 1; height: 3.5 }
            Label {
                width: parent.width
                height: pane.onTypefacePage ? 19 : implicitHeight
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                text: pane.onTypefacePage
                    ? ((pane.family?.styles?.[pane.window.openedStyle ?? 0]?.name) ?? qsTr("Regular"))
                    : (pane.window?.formatStyles ? pane.window.formatStyles(pane.family?.styles.length ?? 0) : Book.stylesText(pane.family?.styles.length ?? 0))
                font.pixelSize: 15
                weight: 400
                color: pane.window.looksActive ? (Theme.dark ? "#ffffff" : "#000000") : Look.textInactive
            }
            Item { visible: pane.onTypefacePage; width: 1; height: 2 }
            Item { visible: !pane.onTypefacePage; width: 1; height: 22.5 }
            Text {
                visible: !pane.onTypefacePage
                width: parent.width
                wrapMode: Text.WrapAnywhere
                text: pane.family ? Book.specimen(pane.family) : ""
                textFormat: Text.PlainText
                font.family: pane.family?.family ?? ""
                font.styleName: pane.family ? pane.window.plain(pane.family).name : ""
                font.pixelSize: 20
                lineHeightMode: Text.FixedHeight
                lineHeight: 23
                color: pane.ink
                renderType: Text.NativeRendering
            }
            Item { visible: !pane.onTypefacePage; width: 1; height: 15 }

            Part {
                key: "language"
                title: qsTr("Language Support")
                topRule: !pane.onTypefacePage
                Repeater {
                    model: pane.told?.language ?? []
                    Label {
                        required property var modelData
                        function esc(s) {
                            return String(s ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
                        }
                        width: pane.inner
                        horizontalAlignment: Text.AlignLeft
                        wrapMode: Text.Wrap
                        textFormat: Text.StyledText
                        text: "<b>" + esc(qsTr(modelData.label)) + ":</b> " + esc(modelData.text)
                        color: pane.ink
                    }
                }
            }
            Part {
                key: "identifiers"
                title: qsTr("Identifiers")
                Rows { model: pane.told?.identifiers ?? [] }
            }
            Part {
                key: "usage"
                title: qsTr("Usage")
                Rows { model: pane.told?.usage ?? [] }
            }
            Part {
                key: "details"
                title: qsTr("Details")
                Rows { model: pane.told?.details ?? [] }
            }
            Rectangle { width: parent.width; height: 1; color: Look.infoRule }
        }
    }
}
