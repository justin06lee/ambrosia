import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia
import FontBook
import "fontbook.mjs" as Book

// The typefaces as cards: each 115 square (the size slider's middle) with
// the letters that stand for it in its own plain style, how many styles it
// has, and its name underneath. As many across as fit at least 18 apart,
// the row filling the width. A click chooses one; two open its page.
Item {
    id: pane

    required property var window
    property bool gridFocused: true
    readonly property int card: Book.cardSize(window.sizes.grid)
    readonly property real avail: Math.max(card, width - Look.pad - Look.padRight)
    readonly property var fit: Book.columns(avail, card, Look.cardGap)
    readonly property int perRow: fit.count
    readonly property int pageRows: Math.max(1, Math.floor(height / grid.cellHeight))

    function reveal(index) {
        grid.positionViewAtIndex(index, GridView.Contain);
    }

    clip: true

    GridView {
        id: grid
        anchors.left: parent.left
        anchors.leftMargin: Look.pad
        width: pane.perRow * cellWidth + 1
        height: parent.height
        topMargin: Look.pad
        bottomMargin: 12
        cellWidth: pane.card + pane.fit.gap
        cellHeight: pane.card + Look.cardLabel
        model: pane.window.listedFamilies
        ScrollKeeper { scopeKey: pane.window.section + "|" + pane.window.filterSource + "|" + pane.window.filterFormat + "|" + pane.window.filterStatus + "|" + (pane.window.filterMono ? "m1" : "m0"); keyRole: "family" }
        boundsBehavior: Flickable.StopAtBounds
        cacheBuffer: 400
        Accessible.role: Accessible.List
        Accessible.name: qsTr("Fonts")
        Controls.ScrollBar.vertical: ScrollThumb {
            parent: pane
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.bottom: parent.bottom
        }

        delegate: Item {
            id: cell
            required property var modelData
            required property int index
            readonly property bool chosen: pane.window.selected === modelData.family
            width: grid.cellWidth
            height: grid.cellHeight
            Accessible.role: Accessible.ListItem
            Accessible.name: modelData.family

            // Soft ambient shadow under Light-mode specimen cards (as macOS 27.3 Font Book).
            Repeater {
                model: Look.dark ? [] : [
                    { pad: 3.5, dy: 0.5, col: "#02000000" },
                    { pad: 2.5, dy: 0.5, col: "#03000000" },
                    { pad: 1.5, dy: 0.5, col: "#04000000" },
                    { pad: 0.75, dy: 0.25, col: "#05000000" },
                ]
                Rectangle {
                    required property var modelData
                    anchors.left: parent.left
                    anchors.leftMargin: -modelData.pad
                    y: -modelData.pad + modelData.dy
                    width: pane.card + modelData.pad * 2
                    height: pane.card + modelData.pad * 2
                    radius: Look.cardRadius * pane.card / Look.card + modelData.pad
                    color: modelData.col
                }
            }
            Rectangle {
                id: face
                anchors.left: parent.left
                readonly property bool focusedSelection: cell.chosen && pane.window.looksActive && pane.gridFocused
                width: pane.card
                height: pane.card
                radius: Look.cardRadius * pane.card / Look.card
                color: focusedSelection ? Look.cardSelectedFocusedFill
                    : (cell.chosen ? (pane.window.looksActive ? Look.cardSelectedFill : Look.chosenInactive) : Look.cardFill)
                border.width: Look.dark ? 1 : (focusedSelection || Theme.increaseContrast ? 0.75 : 0)
                border.color: focusedSelection ? Look.cardSelectedFocusedRim
                    : (cell.chosen ? (pane.window.looksActive ? Look.cardSelectedRim : Look.cardRim) : Look.cardRim)

                Glyph {
                    visible: cell.chosen && !cell.modelData.user
                    anchors.right: parent.right
                    anchors.rightMargin: 7.5
                    y: 8
                    name: "lock"
                    size: 12
                    color: face.focusedSelection && Look.dark ? "#8da3ba" : Look.cardLock
                }
                TextMetrics {
                    id: sampleMetrics
                    font: sampleGlyph.font
                    text: sampleGlyph.text
                }
                Item {
                    anchors.fill: parent
                    anchors.bottomMargin: 24
                    clip: true
                    Text {
                        id: sampleGlyph
                        anchors.left: parent.left
                        anchors.leftMargin: 6
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        readonly property real tightH: sampleMetrics.tightBoundingRect.height
                        readonly property real tightMid: sampleMetrics.tightBoundingRect.y + tightH / 2
                        y: tightH > 0
                            ? Math.round((pane.card * 0.445 - tightMid + sampleMetrics.boundingRect.y) * 2) / 2
                            : pane.card * 0.08
                        height: tightH > 0 ? implicitHeight : pane.card * 0.72
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: tightH > 0 ? Text.AlignTop : Text.AlignVCenter
                        text: Book.sample(cell.modelData)
                        textFormat: Text.PlainText
                        font.family: cell.modelData.family
                        font.styleName: pane.window.plain(cell.modelData).name
                        font.pixelSize: Math.max(1, Math.round(pane.card * 0.47))
                        color: pane.window.looksActive ? Look.text : Look.textInactive
                        opacity: cell.modelData.disabled ? 0.38 : 1.0
                        renderType: Text.NativeRendering
                    }
                }
                Rectangle {
                    visible: Boolean(cell.modelData.disabled)
                    anchors.left: parent.left
                    anchors.leftMargin: 7
                    y: 7
                    width: offBadge.implicitWidth + 10
                    height: 16
                    radius: 8
                    color: Look.dark ? "#3c3b3b" : "#e5e5ea"
                    Label {
                        id: offBadge
                        anchors.centerIn: parent
                        text: qsTr("Off")
                        font.pixelSize: 10
                        weight: 600
                        color: Look.note
                    }
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height - 15.5 - height / 2
                    text: pane.window?.formatStyles ? pane.window.formatStyles(cell.modelData.styles.length) : Book.stylesText(cell.modelData.styles.length)
                    style: Theme.text.footnote
                    color: face.focusedSelection && Look.dark ? "#b4c1d0" : Look.note
                }
            }
            Label {
                id: name
                y: pane.card + 8
                width: pane.card
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                text: cell.modelData.family
                style: Theme.text.caption
                font.pixelSize: 11
                weight: 500
                lineHeight: 14
                lineHeightMode: Text.FixedHeight
                color: pane.window.looksActive ? Look.text : Look.textInactive
                opacity: cell.modelData.disabled ? 0.5 : 1.0
            }
            MouseArea {
                id: cardMouse
                width: pane.card
                height: parent.height - 6
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                property point pressPt: Qt.point(0, 0)
                property bool draggingFamily: false
                onPressed: (mouse) => {
                    pressPt = Qt.point(mouse.x, mouse.y);
                    draggingFamily = false;
                    pane.window.select(cell.modelData.family);
                    if (mouse.button === Qt.RightButton)
                        pane.window.menuFor(cell.modelData.family);
                }
                onPositionChanged: (mouse) => {
                    if (!(mouse.buttons & Qt.LeftButton))
                        return;
                    if (!draggingFamily && Math.hypot(mouse.x - pressPt.x, mouse.y - pressPt.y) > 8) {
                        draggingFamily = true;
                        pane.window.beginFamilyDrag(cell.modelData.family, cardMouse.mapToItem(null, mouse.x, mouse.y));
                    } else if (draggingFamily) {
                        pane.window.updateFamilyDrag(cardMouse.mapToItem(null, mouse.x, mouse.y));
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
                onDoubleClicked: (mouse) => { if (mouse.button === Qt.LeftButton) pane.window.open(cell.modelData.family); }
            }
        }
    }
    // A click on the ground chooses nothing.
    MouseArea {
        anchors.fill: parent
        z: -1
        onPressed: pane.window.select("")
    }
}
