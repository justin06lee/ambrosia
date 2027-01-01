import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia
import Preview
import "view.mjs" as View

// macOS Preview Contact Sheet (View ▸ Contact Sheet, ⌥⌘6): responsive full-canvas
// thumbnail grid of every page in a PDF or every picture in a multi-image window.
// Click selects; double-click or Return opens that page in the document view.
Item {
    id: sheet

    required property Window window
    readonly property var view: window.view
    readonly property bool pdf: window.pdf
    readonly property int count: pdf ? window.doc.pageCount : window.files.length

    property int tileSize: 164
    property int currentIndex: view?.currentPage ?? 0

    readonly property int cols: Math.max(1, Math.floor((width - 36) / (tileSize + 24)))
    readonly property real cellW: Math.floor((width - 36) / cols)
    readonly property real cellH: tileSize + 44

    function step(dx, dy) {
        if (count <= 0)
            return;
        const next = Math.max(0, Math.min(count - 1, currentIndex + dx + dy * cols));
        currentIndex = next;
        grid.positionViewAtIndex(next, GridView.Contain);
        if (view)
            view.goToPage(next);
    }

    function openSelected() {
        if (currentIndex >= 0 && currentIndex < count && view)
            view.goToPage(currentIndex);
        window.exitContactSheet();
    }

    Rectangle {
        anchors.fill: parent
        color: Prefs.ground !== "" ? Prefs.ground : Look.ground
    }

    GridView {
        id: grid
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 18
        anchors.bottomMargin: 44
        clip: true
        cellWidth: sheet.cellW
        cellHeight: sheet.cellH
        model: sheet.visible ? sheet.count : 0
        currentIndex: sheet.currentIndex
        boundsBehavior: Flickable.StopAtBounds
        Accessible.role: Accessible.List
        Accessible.name: qsTr("Contact sheet")
        Controls.ScrollBar.vertical: ScrollThumb {}

        delegate: Item {
            id: tile
            required property int index
            readonly property bool selected: sheet.currentIndex === index
            readonly property int quarter: sheet.view?.turns[index] ?? 0
            readonly property size natural: sheet.pdf
                ? (sheet.window.doc.pageSizes[index] ?? Qt.size(612, 792))
                : (App.revision >= 0 ? App.imageSize(sheet.window.files[index]) : Qt.size(4, 3))
            readonly property var turned: View.turned(natural, quarter)
            readonly property real aspect: turned.height > 0 ? turned.width / turned.height : 1
            readonly property int imgW: aspect >= 1 ? sheet.tileSize : Math.max(48, Math.round(sheet.tileSize * aspect))
            readonly property int imgH: aspect >= 1 ? Math.max(48, Math.round(sheet.tileSize / aspect)) : sheet.tileSize

            width: grid.cellWidth
            height: grid.cellHeight
            Accessible.role: Accessible.ListItem
            Accessible.name: sheet.pdf ? qsTr("Page %1").arg(index + 1) : (sheet.window.files[index] ? String(sheet.window.files[index]).split("/").pop() : qsTr("Item %1").arg(index + 1))

            // Selection highlight plate
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 4
                width: sheet.tileSize + 16
                height: sheet.tileSize + 14
                radius: 8
                color: tile.selected ? Look.highlight(sheet.window.looksActive) : (tileMouse.containsMouse ? (Look.dark ? "#16ffffff" : "#0e000000") : "transparent")
            }

            // Soft drop shadow behind page card
            Rectangle {
                x: frame.x - 1
                y: frame.y + 1
                width: frame.width + 2
                height: frame.height + 2
                radius: 4
                color: Look.dark ? "#40000000" : "#18000000"
            }

            Item {
                id: frame
                x: Math.round((parent.width - width) / 2)
                y: Math.round(11 + (sheet.tileSize - height) / 2)
                width: tile.imgW
                height: tile.imgH
                clip: true

                Rectangle { anchors.fill: parent; color: "#ffffff"; visible: sheet.pdf }
                Image {
                    anchors.centerIn: parent
                    width: tile.quarter % 2 !== 0 ? parent.height : parent.width
                    height: tile.quarter % 2 !== 0 ? parent.width : parent.height
                    rotation: tile.quarter * 90
                    source: sheet.pdf
                        ? "image://page/" + sheet.window.doc.id + "/" + tile.index
                        : (App.revision >= 0 ? App.shownAs(sheet.window.files[tile.index]) : "")
                    sourceSize.width: Math.round(Math.max(tile.imgW, tile.imgH) * Screen.devicePixelRatio)
                    fillMode: Image.PreserveAspectFit
                    autoTransform: true
                    asynchronous: true
                    mipmap: true
                }
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                y: sheet.tileSize + 22
                width: sheet.tileSize + 10
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideMiddle
                text: sheet.pdf ? qsTr("Page %1").arg(sheet.window.pageLabelFor(tile.index)) : App.name(sheet.window.files[tile.index])
                style: Theme.text.footnote
                font.weight: tile.selected ? 600 : 400
                color: tile.selected ? Theme.accent.fg : Theme.color.label.primary
            }

            MouseArea {
                id: tileMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onPressed: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        sheet.currentIndex = tile.index;
                        sheet.window.openThumbMenu(tile.index);
                    }
                }
                onClicked: (mouse) => {
                    if (mouse.button === Qt.LeftButton) {
                        sheet.currentIndex = tile.index;
                        if (sheet.view)
                            sheet.view.goToPage(tile.index);
                        sheet.window.takeKeys();
                    }
                }
                onDoubleClicked: (mouse) => {
                    if (mouse.button === Qt.LeftButton) {
                        sheet.currentIndex = tile.index;
                        sheet.openSelected();
                    }
                }
            }
        }
    }

    // Bottom floating status & tile-size zoom bar.
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 32
        color: Look.dark ? "#2c2b2b" : "#f4f4f4"
        Rectangle {
            width: parent.width
            height: 0.5
            color: Look.hairline
        }

        Label {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: sheet.pdf
                ? (sheet.count === 1 ? qsTr("1 page") : qsTr("%1 pages").arg(sheet.count))
                : (sheet.count === 1 ? qsTr("1 item") : qsTr("%1 items").arg(sheet.count))
            style: Theme.text.footnote
            color: Theme.color.label.secondary
        }

        Row {
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: "−"
                font.pixelSize: 13
                color: Theme.color.label.secondary
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sheet.tileSize = Math.max(96, sheet.tileSize - 24)
                }
            }
            Item {
                width: 96
                height: 20
                anchors.verticalCenter: parent.verticalCenter
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 3
                    radius: 1.5
                    color: Look.dark ? "#4a4948" : "#d0d0d0"
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: ((sheet.tileSize - 96) / 184) * parent.width
                    height: 3
                    radius: 1.5
                    color: Theme.accent.bg
                }
                Rectangle {
                    x: Math.max(0, Math.min(parent.width - width, ((sheet.tileSize - 96) / 184) * (parent.width - width)))
                    anchors.verticalCenter: parent.verticalCenter
                    width: 12
                    height: 12
                    radius: 6
                    color: "#ffffff"
                    border.width: 0.5
                    border.color: "#40000000"
                }
                MouseArea {
                    anchors.fill: parent
                    function setAt(px) {
                        const f = Math.max(0, Math.min(1, px / Math.max(1, width)));
                        sheet.tileSize = Math.round(96 + f * 184);
                    }
                    onPressed: (mouse) => setAt(mouse.x)
                    onPositionChanged: (mouse) => { if (pressed) setAt(mouse.x); }
                }
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: "+"
                font.pixelSize: 13
                color: Theme.color.label.secondary
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sheet.tileSize = Math.min(280, sheet.tileSize + 24)
                }
            }
        }
    }
}
