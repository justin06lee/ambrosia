import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia
import FontBook
import "fontbook.mjs" as Book

// The typefaces as a list under three headings (Typeface, Styles, Format):
// rows 27 apart, every other one on a rounded band; a typeface opens to
// its styles by the mark before its name. The columns are shares of the
// width (52, 23 and 25 of a hundred); a row's are the scroller's 17
// narrower than the headings', as a Mac's.
Item {
    id: pane

    required property var window
    property bool listFocused: true
    readonly property int size: Book.listSize(window.sizes.list)
    readonly property real row: Math.round(Look.listRow * size / 13)
    readonly property var rows: Book.rows(window.listedFamilies, window.expanded)
    readonly property int perRow: 1
    readonly property int pageRows: Math.max(1, Math.floor((height - Look.header) / row) - 1)
    readonly property real stylesX: Math.round(width * 0.516)
    readonly property real formatX: Math.round(width * 0.745)
    readonly property color ink: window.looksActive ? Look.text : Look.textInactive

    // The row of a typeface's own line.
    function reveal(index) {
        const family = window.listedFamilies[index]?.family;
        const at = rows.findIndex(row => row.kind === "family" && row.family === family);
        if (at >= 0)
            list.positionViewAtIndex(at, ListView.Contain);
    }

    clip: true

    Rectangle {
        y: Look.header
        width: parent.width
        height: parent.height - y
        color: Look.listGround
    }

    ListView {
        id: list
        y: Look.header
        width: parent.width
        height: parent.height - y
        topMargin: Look.listTop
        bottomMargin: 10
        model: pane.rows
        ScrollKeeper { scopeKey: pane.window.section + "|" + pane.window.filterSource + "|" + pane.window.filterFormat + "|" + pane.window.filterStatus + "|" + (pane.window.filterMono ? "m1" : "m0"); keyRole: "family" }
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: ScrollThumb {}
        Accessible.role: Accessible.List
        Accessible.name: qsTr("Fonts")

        delegate: Item {
            id: line
            required property var modelData
            required property int index
            readonly property bool family: modelData.kind === "family"
            readonly property bool chosen: pane.window.selected === modelData.family
            readonly property bool accentRow: chosen && pane.window.looksActive && pane.listFocused
            readonly property color ink: accentRow ? Theme.accent.fg : pane.ink
            width: list.width
            height: pane.row
            Accessible.role: Accessible.ListItem
            Accessible.name: family ? modelData.family : modelData.style

            Rectangle {
                visible: line.chosen || line.index % 2 === 1
                anchors.left: parent.left
                anchors.leftMargin: Look.listInset
                y: 0.5
                width: parent.width - Look.listInset - 27
                height: parent.height - 1
                radius: 5
                color: line.chosen ? Look.chosen(pane.window.looksActive && pane.listFocused) : Look.band
            }
            Glyph {
                visible: line.family
                anchors.left: parent.left
                anchors.leftMargin: 15
                anchors.verticalCenter: parent.verticalCenter
                name: line.modelData.open ? "chevronDown" : "chevronRight"
                size: 11
                color: line.ink
                Accessible.role: Accessible.Button
                Accessible.name: line.modelData.open ? qsTr("Collapse %1").arg(line.modelData.family) : qsTr("Expand %1").arg(line.modelData.family)
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -7
                    onClicked: pane.window.toggleExpanded(line.modelData.family)
                }
            }
            Label {
                readonly property real startX: line.family ? 32 : 50
                anchors.left: parent.left
                anchors.leftMargin: startX
                width: Math.max(0, pane.stylesX - 17 - startX - 40)
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: line.family ? (line.modelData.disabled ? (line.modelData.family || "") + "  " + qsTr("(Off)") : (line.modelData.family || "")) : (line.modelData.style || "")
                font.pixelSize: pane.size
                color: line.ink
                opacity: line.modelData.disabled ? 0.5 : 1.0
            }
            Glyph {
                visible: line.family && !line.modelData.user
                anchors.left: parent.left
                anchors.leftMargin: pane.stylesX - 17 - 21
                anchors.verticalCenter: parent.verticalCenter
                name: "lock"
                size: 11
                color: line.accentRow ? Theme.accent.fg : Look.heading
            }
            Label {
                visible: line.family
                anchors.left: parent.left
                anchors.leftMargin: pane.stylesX - 7
                width: Math.max(0, pane.formatX - pane.stylesX - 20)
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: line.family ? (pane.window?.formatStyles ? pane.window.formatStyles(line.modelData.styles) : Book.stylesText(line.modelData.styles)) : ""
                font.pixelSize: pane.size
                color: line.accentRow ? Theme.accent.fg : Look.listSecondary
            }
            Label {
                visible: line.family
                readonly property real fmtStart: pane.formatX - 6
                anchors.left: parent.left
                anchors.leftMargin: fmtStart
                width: Math.max(0, parent.width - fmtStart - 34)
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: line.family ? (line.modelData.format ?? "") : ""
                font.pixelSize: pane.size
                color: line.accentRow ? Theme.accent.fg : Look.listSecondary
            }
            MouseArea {
                id: rowMouse
                anchors.fill: parent
                anchors.leftMargin: line.family ? 28 : 0
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                property point pressPt: Qt.point(0, 0)
                property bool draggingFamily: false
                onPressed: (mouse) => {
                    pressPt = Qt.point(mouse.x, mouse.y);
                    draggingFamily = false;
                    pane.window.select(line.modelData.family);
                    if (mouse.button === Qt.RightButton)
                        pane.window.menuFor(line.modelData.family);
                }
                onPositionChanged: (mouse) => {
                    if (!(mouse.buttons & Qt.LeftButton))
                        return;
                    if (!draggingFamily && Math.hypot(mouse.x - pressPt.x, mouse.y - pressPt.y) > 8) {
                        draggingFamily = true;
                        pane.window.beginFamilyDrag(line.modelData.family, rowMouse.mapToItem(null, mouse.x, mouse.y));
                    } else if (draggingFamily) {
                        pane.window.updateFamilyDrag(rowMouse.mapToItem(null, mouse.x, mouse.y));
                    }
                }
                onReleased: {
                    if (draggingFamily) {
                        draggingFamily = false;
                        pane.window.endFamilyDrag();
                    }
                }
                onCanceled: {
                    if (draggingFamily) {
                        draggingFamily = false;
                        pane.window.endFamilyDrag();
                    }
                }
                onDoubleClicked: (mouse) => {
                    if (mouse.button !== Qt.LeftButton)
                        return;
                    if (line.family)
                        pane.window.open(line.modelData.family);
                    else
                        pane.window.openStyle(line.modelData.family, line.modelData.style);
                }
            }
        }
    }
    MouseArea {
        anchors.fill: list
        z: -1
        onPressed: pane.window.select("")
    }

    // The headings stand on the list header's surface between top and bottom rules.
    Rectangle {
        width: parent.width
        height: Look.header
        color: Look.listHeaderFill
        Rectangle {
            y: 0
            width: parent.width
            height: 0.5
            color: Look.listHeaderTopRule
        }
        Rectangle {
            y: parent.height - 1
            width: parent.width
            height: 1
            color: Look.headerRule
        }
        Repeater {
            model: [{ text: qsTr("Typeface"), x: 32 }, { text: qsTr("Styles"), x: pane.stylesX + 10, rule: pane.stylesX }, { text: qsTr("Format"), x: pane.formatX + 10, rule: pane.formatX }]
            Item {
                required property var modelData
                anchors.fill: parent
                Rectangle {
                    visible: modelData.rule !== undefined
                    anchors.left: parent.left
                    anchors.leftMargin: modelData.rule ?? 0
                    y: 4.5
                    width: 1
                    height: Look.header - 9
                    color: Look.headerRule
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: modelData.x
                    y: (Look.header - height) / 2 - 0.5
                    horizontalAlignment: Text.AlignLeft
                    text: modelData.text
                    font.pixelSize: 11
                    weight: 500
                    color: Look.note
                }
            }
        }
    }
}
