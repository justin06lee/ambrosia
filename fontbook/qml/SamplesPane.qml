import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia
import FontBook
import "fontbook.mjs" as Book

// The typefaces as samples: a card each, one under another 8 apart, with a
// line of text in the typeface's plain style at the slider's size.
Item {
    id: pane

    required property var window
    readonly property int size: Book.sampleSize(window.sizes.samples)
    readonly property int perRow: 1
    readonly property int pageRows: Math.max(1, Math.floor(height / (196 + 1.3 * (size - 34) + Look.sampleGap)))

    function reveal(index) {
        list.positionViewAtIndex(index, ListView.Contain);
    }

    clip: true

    ListView {
        id: list
        anchors.fill: parent
        topMargin: Look.pad
        bottomMargin: 18
        spacing: Look.sampleGap
        model: pane.window.listedFamilies
        boundsBehavior: Flickable.StopAtBounds
        cacheBuffer: 400
        Controls.ScrollBar.vertical: ScrollThumb {}

        header: Item {
            width: list.width
            height: 36
            Rectangle {
                x: Look.pad
                y: 0
                width: parent.width - Look.pad - Look.padRight
                height: 28
                radius: 7
                color: Look.dark ? "#262524" : "#f5f5f5"
                border.width: 0.5
                border.color: Look.sampleRim
                TextInput {
                    id: customInput
                    x: 10
                    width: parent.width - (pane.window.customSample !== "" ? 58 : 20)
                    height: parent.height
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    text: pane.window.customSample
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: Look.text
                    selectionColor: Theme.textHighlight
                    selectedTextColor: Look.text
                    selectByMouse: true
                    onTextEdited: pane.window.customSample = text
                    Label {
                        visible: customInput.text === ""
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Type custom sample text…"
                        font.pixelSize: 12
                        color: Look.note
                    }
                }
                Label {
                    visible: pane.window.customSample !== ""
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Reset"
                    font.pixelSize: 11
                    font.weight: 500
                    color: Theme.accent.bg
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -4
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pane.window.customSample = ""
                    }
                }
            }
        }

        delegate: Item {
            id: cell
            required property var modelData
            width: list.width
            height: card.height

            SampleCard {
                id: card
                x: Look.pad
                width: parent.width - Look.pad - Look.padRight
                window: pane.window
                title: cell.modelData.family
                subtitle: Book.stylesText(cell.modelData.styles.length)
                footer: pane.window.plain(cell.modelData).name
                sample: Book.customLine(cell.modelData, pane.window.customSample)
                family: cell.modelData.family
                styleName: pane.window.plain(cell.modelData).name
                size: pane.size
                locked: !cell.modelData.user
                disabled: Boolean(cell.modelData.disabled)
                chosen: pane.window.selected === cell.modelData.family
                multiStyle: cell.modelData.styles.length > 1
            }
            MouseArea {
                id: sampleMouse
                anchors.fill: card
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
                        pane.window.beginFamilyDrag(cell.modelData.family, sampleMouse.mapToItem(null, mouse.x, mouse.y));
                    } else if (draggingFamily) {
                        pane.window.updateFamilyDrag(sampleMouse.mapToItem(null, mouse.x, mouse.y));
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
    MouseArea {
        anchors.fill: parent
        z: -1
        onPressed: pane.window.select("")
    }
}
