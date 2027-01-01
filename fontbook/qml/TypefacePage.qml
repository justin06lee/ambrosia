import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia
import FontBook
import "fontbook.mjs" as Book

// A typeface's page. As a specimen: the style chosen on the toolbar, its
// alphabet under "Preview" and every character it draws under
// "Repertoire", each in a box (44 at the slider's usual place, at least 20
// apart, the row filling the width). As samples: a card for each of its
// styles. Either heading folds what is under it away.
Item {
    id: page

    required property var window
    readonly property var family: window.openedFamily
    readonly property var style: family?.styles[window.openedStyle] ?? null
    readonly property int size: Math.max(12, Book.specimenSize(window.sizes.page) - 2)
    readonly property int box: Book.glyphBox(window.sizes.page) + 3
    readonly property real avail: Math.max(box, width - 50 - 67)
    readonly property var fit: Book.columns(avail, box, 24)
    readonly property color ink: window.looksActive ? Look.text : Look.textInactive
    property bool previewOpen: true
    property bool repertoireOpen: true
    property string chosenGlyph: ""
    property bool glyphCopied: false

    Timer {
        id: copiedTimer
        interval: 1200
        onTriggered: page.glyphCopied = false
    }
    function copyGlyph(ch) {
        if (!ch)
            return;
        App.copyText(ch);
        glyphCopied = true;
        copiedTimer.restart();
    }

    Platform.Menu {
        id: sampleEditMenu
        property var edit: null
        onAboutToShow: page.window.menusOpen++
        onAboutToHide: page.window.menusOpen = Math.max(0, page.window.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Cut")
            enabled: sampleEditMenu.edit !== null && sampleEditMenu.edit.selectedText.length > 0
            onTriggered: if (sampleEditMenu.edit) sampleEditMenu.edit.cut()
        }
        Platform.MenuItem {
            text: qsTr("Copy")
            enabled: sampleEditMenu.edit !== null && sampleEditMenu.edit.selectedText.length > 0
            onTriggered: if (sampleEditMenu.edit) sampleEditMenu.edit.copy()
        }
        Platform.MenuItem {
            text: qsTr("Paste")
            enabled: sampleEditMenu.edit !== null && sampleEditMenu.edit.canPaste
            onTriggered: if (sampleEditMenu.edit) sampleEditMenu.edit.paste()
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Select All")
            enabled: sampleEditMenu.edit !== null && sampleEditMenu.edit.text.length > 0
            onTriggered: if (sampleEditMenu.edit) sampleEditMenu.edit.selectAll()
        }
        Platform.MenuItem {
            text: qsTr("Reset Sample Text")
            enabled: page.window.customSample !== ""
            onTriggered: page.window.customSample = ""
        }
    }
    Platform.Menu {
        id: glyphMenu
        property string glyph: ""
        onAboutToShow: page.window.menusOpen++
        onAboutToHide: page.window.menusOpen = Math.max(0, page.window.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Copy Character")
            enabled: glyphMenu.glyph !== ""
            onTriggered: page.copyGlyph(glyphMenu.glyph)
        }
        Platform.MenuItem {
            text: glyphMenu.glyph !== "" ? qsTr("Copy %1").arg(Book.glyphCodepoint(glyphMenu.glyph)) : qsTr("Copy Unicode Scalar")
            enabled: glyphMenu.glyph !== ""
            onTriggered: App.copyText(Book.glyphCodepoint(glyphMenu.glyph))
        }
    }

    clip: true

    Repertoire {
        id: repertoire
        file: page.style?.file ?? ""
        index: page.style?.index ?? 0
    }

    component Heading: Item {
        id: heading
        property string text
        property bool open: true
        signal toggled()
        width: page.width
        height: 44
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: heading.open ? qsTr("Collapse %1").arg(heading.text) : qsTr("Expand %1").arg(heading.text)
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                heading.toggled();
                event.accepted = true;
            }
        }
        Rectangle {
            visible: heading.activeFocus && heading.focusReason === Qt.TabFocusReason
            anchors.left: parent.left
            anchors.leftMargin: 46
            y: 6
            width: parent.width - 114
            height: parent.height - 12
            radius: 6
            color: "transparent"
            border.width: 2
            border.color: Theme.accent.bg
        }
        Label {
            anchors.left: parent.left
            anchors.leftMargin: 50
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignLeft
            text: heading.text
            style: Theme.text.headline
            font.pixelSize: 15
            font.weight: 700
            color: Look.pageHeading
        }
        Glyph {
            anchors.right: parent.right
            anchors.rightMargin: 79 - width / 2
            anchors.verticalCenter: parent.verticalCenter
            name: heading.open ? "chevronDown" : "chevronRight"
            size: 12
            weight: 1.75
            color: Look.pageHeading
        }
        MouseArea { anchors.fill: parent; onClicked: heading.toggled() }
    }

    GridView {
        id: grid
        visible: page.window.pageMode === "specimen"
        anchors.left: parent.left
        anchors.leftMargin: 50
        width: page.fit.count * cellWidth + 1
        height: parent.height
        bottomMargin: 24
        cellWidth: page.box + page.fit.gap
        cellHeight: page.box + 25
        model: page.repertoireOpen ? repertoire : null
        boundsBehavior: Flickable.StopAtBounds
        // What is over the boxes grows and shrinks (a fold, a new width,
        // another style): a page that stood at its top stays there.
        property real origin: 0
        property bool userScrolled: false
        onMovementStarted: userScrolled = true
        Component.onCompleted: Qt.callLater(() => positionViewAtBeginning())
        onCountChanged: if (!userScrolled) Qt.callLater(() => positionViewAtBeginning())
        onOriginYChanged: {
            if (!userScrolled || Math.abs(contentY - origin) < 2)
                contentY = originY;
            origin = originY;
        }
        Controls.ScrollBar.vertical: ScrollThumb {
            parent: page
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.bottom: parent.bottom
        }

        header: Item {
            width: grid.width
            height: top.height
            Column {
            id: top
            anchors.left: parent.left
            anchors.leftMargin: -50
            width: page.width
            Item { width: 1; height: 39 }
            Heading {
                text: qsTr("Preview")
                open: page.previewOpen
                onToggled: page.previewOpen = !page.previewOpen
            }
            Item { width: 1; height: 18; visible: page.previewOpen }
            TextEdit {
                id: previewEdit
                visible: page.previewOpen
                anchors.left: parent.left
                anchors.leftMargin: 50
                width: page.width - 50 - 67
                horizontalAlignment: TextEdit.AlignLeft
                wrapMode: TextEdit.Wrap
                text: page.family ? Book.customSpecimen(page.family, page.window.customSample) : ""
                font.family: page.family?.family ?? ""
                font.styleName: page.style?.name ?? ""
                font.pixelSize: page.size
                font.hintingPreference: Font.PreferNoHinting
                color: page.ink
                renderType: Text.NativeRendering
                selectionColor: Theme.textHighlight
                selectedTextColor: page.ink
                selectByMouse: true
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Font preview")
                onTextChanged: {
                    if (activeFocus && page.family) {
                        const nativeText = Book.specimen(page.family);
                        page.window.customSample = text === nativeText ? "" : text;
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        mouse.accepted = true;
                        sampleEditMenu.edit = previewEdit;
                        sampleEditMenu.open();
                    }
                }
            }
            Item { width: 1; height: page.previewOpen ? 37 : 8 }
            Heading {
                text: qsTr("Repertoire")
                open: page.repertoireOpen
                onToggled: page.repertoireOpen = !page.repertoireOpen
            }
            Item { width: 1; height: 36 }
            }
        }

        delegate: Item {
            id: cell
            required property string glyph
            readonly property bool picked: page.chosenGlyph === glyph
            width: grid.cellWidth
            height: grid.cellHeight
            Rectangle {
                width: page.box
                height: page.box
                radius: 7
                color: cell.picked ? Qt.alpha(Theme.accent.bg, Look.dark ? 0.28 : 0.14) : Look.cardFill
                border.width: cell.picked ? 1.5 : 1
                border.color: cell.picked ? Theme.accent.bg : Look.glyphBoxRim
                readonly property bool isControlGlyph: cell.glyph.length === 1 && cell.glyph.charCodeAt(0) < 0x20
                Rectangle {
                    visible: parent.isControlGlyph
                    anchors.centerIn: parent
                    width: 6
                    height: Math.round(page.box * 0.56)
                    radius: 1.5
                    color: Look.dark ? "#383838" : "#f3f3f3"
                }
                Text {
                    visible: !parent.isControlGlyph
                    anchors.centerIn: parent
                    text: cell.glyph
                    font.family: page.family?.family ?? ""
                    font.styleName: page.style?.name ?? ""
                    font.pixelSize: Math.max(12, Math.round(page.box * 0.56))
                    color: page.ink
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: (mouse) => {
                        page.chosenGlyph = cell.glyph;
                        if (mouse.button === Qt.RightButton) {
                            glyphMenu.glyph = cell.glyph;
                            glyphMenu.open();
                        }
                    }
                    onDoubleClicked: {
                        page.chosenGlyph = cell.glyph;
                        page.copyGlyph(cell.glyph);
                    }
                }
            }
        }
    }

    // Floating Unicode scalar & Copy pill when a Repertoire glyph is clicked
    Rectangle {
        visible: page.window.pageMode === "specimen" && page.chosenGlyph !== ""
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 14
        width: glyphBar.implicitWidth + 24
        height: 32
        radius: 16
        color: Look.dark ? "#323130" : "#ffffff"
        border.width: 0.5
        border.color: Look.hairline
        z: 3

        Row {
            id: glyphBar
            anchors.centerIn: parent
            spacing: 10
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: page.chosenGlyph
                font.family: page.family?.family ?? ""
                font.styleName: page.style?.name ?? ""
                font.pixelSize: 16
                color: page.ink
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: Book.glyphCodepoint(page.chosenGlyph)
                font.family: Theme.monoFont
                font.pixelSize: 12
                color: Look.note
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: copyBtnLbl.implicitWidth + 14
                height: 20
                radius: 10
                color: page.glyphCopied ? "#30d158" : Theme.accent.bg
                Label {
                    id: copyBtnLbl
                    anchors.centerIn: parent
                    text: page.glyphCopied ? qsTr("Copied") : qsTr("Copy")
                    font.pixelSize: 11
                    font.weight: 600
                    color: "#ffffff"
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: page.copyGlyph(page.chosenGlyph)
                }
            }
        }
    }

    ListView {
        id: list
        visible: page.window.pageMode === "samples"
        anchors.fill: parent
        topMargin: Look.pad
        bottomMargin: 18
        spacing: 9
        model: visible ? (page.family?.styles ?? []) : []
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: ScrollThumb {}

        delegate: Item {
            id: styleCell
            required property var modelData
            required property int index
            width: list.width
            height: card.height
            SampleCard {
                id: card
                anchors.left: parent.left
                anchors.leftMargin: Look.pad
                anchors.right: parent.right
                anchors.rightMargin: Look.padRight
                window: page.window
                styleCard: true
                footer: styleCell.modelData.name
                sample: page.family ? Book.customLine(page.family, page.window.customSample) : ""
                family: page.family?.family ?? ""
                styleName: styleCell.modelData.name
                size: Book.sampleSize(page.window.sizes.page + 0.12)
                locked: !styleCell.modelData.user
                chosen: page.window.openedStyle === styleCell.index
            }
            MouseArea {
                anchors.fill: card
                onPressed: page.window.openedStyle = styleCell.index
            }
        }
    }
}
