import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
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
        ScrollKeeper { scopeKey: pane.window.section + "|" + pane.window.filterSource + "|" + pane.window.filterFormat + "|" + pane.window.filterStatus + "|" + (pane.window.filterMono ? "m1" : "m0"); keyRole: "family" }
        boundsBehavior: Flickable.StopAtBounds
        cacheBuffer: 400
        Controls.ScrollBar.vertical: ScrollThumb {}
        Accessible.role: Accessible.List
        Accessible.name: qsTr("Font samples")

        Platform.Menu {
            id: customSampleMenu
            property var edit: null
            onAboutToShow: pane.window.menusOpen++
            onAboutToHide: pane.window.menusOpen = Math.max(0, pane.window.menusOpen - 1)
            Platform.MenuItem {
                text: qsTr("Cut")
                enabled: customSampleMenu.edit !== null && customSampleMenu.edit.selectedText.length > 0
                onTriggered: if (customSampleMenu.edit) customSampleMenu.edit.cut()
            }
            Platform.MenuItem {
                text: qsTr("Copy")
                enabled: customSampleMenu.edit !== null && customSampleMenu.edit.selectedText.length > 0
                onTriggered: if (customSampleMenu.edit) customSampleMenu.edit.copy()
            }
            Platform.MenuItem {
                text: qsTr("Paste")
                enabled: customSampleMenu.edit !== null && customSampleMenu.edit.canPaste
                onTriggered: if (customSampleMenu.edit) customSampleMenu.edit.paste()
            }
            Platform.MenuSeparator {}
            Platform.MenuItem {
                text: qsTr("Select All")
                enabled: customSampleMenu.edit !== null && customSampleMenu.edit.text.length > 0
                onTriggered: if (customSampleMenu.edit) customSampleMenu.edit.selectAll()
            }
            Platform.MenuItem {
                text: qsTr("Clear")
                enabled: pane.window.customSample !== ""
                onTriggered: pane.window.customSample = ""
            }
        }

        header: Item {
            readonly property bool shown: pane.window.customSample !== "" || customInput.activeFocus
            width: list.width
            height: shown ? 36 : 0
            visible: shown
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: Look.pad
                anchors.right: parent.right
                anchors.rightMargin: Look.padRight
                y: 0
                height: 28
                radius: 7
                color: Look.dark ? "#262524" : "#f5f5f5"
                border.width: 0.5
                border.color: Look.sampleRim
                TextInput {
                    id: customInput
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.right: pane.window.customSample !== "" ? resetLbl.left : parent.right
                    anchors.rightMargin: pane.window.customSample !== "" ? 8 : 10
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
                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("Custom sample text")
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                        if (text !== "")
                            pane.window.customSample = "";
                        else
                            focus = false;
                    }
                    Keys.onPressed: (event) => {
                        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                            if (text !== "")
                                pane.window.customSample = "";
                            else
                                focus = false;
                            event.accepted = true;
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => {
                            customInput.forceActiveFocus();
                            customSampleMenu.edit = customInput;
                            customSampleMenu.open();
                            mouse.accepted = true;
                        }
                    }
                    Label {
                        visible: customInput.text === ""
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Type custom sample text…")
                        font.pixelSize: 12
                        color: Look.note
                    }
                }
                Label {
                    id: resetLbl
                    visible: pane.window.customSample !== ""
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Reset")
                    font.pixelSize: 11
                    font.weight: 500
                    color: Theme.accent.bg
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Reset sample text")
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
            Accessible.role: Accessible.ListItem
            Accessible.name: modelData.family

            SampleCard {
                id: card
                anchors.left: parent.left
                anchors.leftMargin: Look.pad
                anchors.right: parent.right
                anchors.rightMargin: Look.padRight
                window: pane.window
                title: cell.modelData.family
                subtitle: pane.window?.formatStyles ? pane.window.formatStyles(cell.modelData.styles.length) : Book.stylesText(cell.modelData.styles.length)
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
