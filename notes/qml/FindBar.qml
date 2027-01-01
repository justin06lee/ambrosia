import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Notes

// The Find bar, over the note, pixel-matched to macOS 27.3 Golden Gate AppKit
// NSTextFinder (600×32 find-only, 600×58 find+replace) in Dark & Light true
// sRGB: what's typed is looked for as it is typed, Return goes to the next
// place (Shift the one before), the arrows do the same, Done or Escape puts it
// away. With Replace checked a second row replaces the one found, or all.
Rectangle {
    id: bar
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Look.dark
    property bool matchNib: false
    property alias text: search.value
    property alias replacement: replace.value
    property bool replacing: false
    // How many there are of it; -1 before anything is looked for.
    property int matches: -1
    readonly property bool editing: search.input.activeFocus || replace.input.activeFocus
    readonly property bool can: window ? window.editable : true
    signal next(int direction)
    signal replaceOne()
    signal replaceEvery()
    signal done()

    function focusField() {
        search.input.forceActiveFocus();
        search.input.selectAll();
    }

    implicitWidth: 600
    implicitHeight: replacing && can ? 58 : 32
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#454343" : "#dcdcdc"
    readonly property color btnRule: dark ? "#646363" : "#b4b4b4"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#191919" : "#ffffff"
    readonly property color fieldRim: dark ? "#2e2c2c" : "#ebebeb"

    // macOS 27.3 NSTextFinder recessed bottom edge bevel + hairline
    Rectangle {
        y: bar.replacing && bar.can ? parent.height - 6 : parent.height - 5.5
        width: parent.width
        height: bar.replacing && bar.can ? 3 : 1.5
        color: bar.dark ? (bar.replacing && bar.can ? "#272525" : "#252323") : (bar.replacing && bar.can ? "#fcfcfc" : "#fefefe")
    }
    Rectangle {
        y: bar.replacing && bar.can ? parent.height - 3 : parent.height - 4
        width: parent.width
        height: bar.replacing && bar.can ? 0.5 : 2
        color: bar.dark ? "#272525" : "#fcfcfc"
    }
    Rectangle {
        y: bar.replacing && bar.can ? parent.height - 2.5 : parent.height - 2
        width: parent.width
        height: bar.replacing && bar.can ? 1.5 : 1
        color: bar.dark ? "#2a2828" : "#f8f8f8"
    }
    Rectangle { y: parent.height - 1; width: parent.width; height: 0.5; color: bar.dark ? "#312f2f" : "#f0f0f0" }
    Rectangle {
        y: (Theme.increaseContrast || Theme.showBorders) ? parent.height - 1 : parent.height - 0.5
        width: parent.width
        height: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        color: (Theme.increaseContrast || Theme.showBorders) ? (bar.dark ? "#9a9a9a" : "#444444") : (bar.dark ? "#413f3f" : "#dddddd")
    }

    component Field: Rectangle {
        id: field
        property alias input: entry
        property alias value: entry.text
        property string hint
        property string glyph
        property string note
        property bool clearable: false
        property bool pill: false
        signal accepted(int direction)
        height: 22
        radius: pill ? height / 2 : 6
        color: bar.fieldFill
        border.width: entry.activeFocus ? 0 : 1
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (bar.dark ? "#9a9a9a" : "#444444") : bar.fieldRim
        // macOS 26 outer focus ring around the field.
        Rectangle {
            visible: entry.activeFocus
            anchors.fill: parent
            anchors.margins: -2.5
            radius: parent.radius + 2.5
            color: "transparent"
            border.width: 2.5
            border.color: Look.focusRing
        }
        Accessible.role: Accessible.EditableText
        Accessible.name: hint
        Glyph {
            visible: field.glyph !== ""
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            name: field.glyph
            size: 13
            color: Look.note
        }
        Glyph {
            visible: field.glyph === "search"
            anchors.left: parent.left
            anchors.leftMargin: 17.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            name: "chevronDown"
            size: 6.5
            color: Look.note
        }
        // A click anywhere in the field is a click in its text.
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.IBeamCursor
            onPressed: {
                entry.forceActiveFocus();
                entry.cursorPosition = entry.text.length;
            }
        }
        TextInput {
            id: entry
            anchors.left: parent.left
            anchors.leftMargin: field.glyph === "search" ? 24.5 : field.glyph !== "" ? 24 : 8
            anchors.right: parent.right
            anchors.rightMargin: 8 + (clearBtn.visible ? 18 : 0) + (count.visible ? count.width + 6 : 0)
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: TextInput.AlignLeft
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: bar.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 11 })
            color: bar.dark ? "#fafafa" : "#060606"
            selectionColor: Look.selection
            selectedTextColor: Look.text
            renderType: Text.NativeRendering
            selectByMouse: true
            clip: true
            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } bar.done(); }
            Keys.onPressed: (event) => {
                if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                    bar.done();
                    event.accepted = true;
                }
            }
            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } field.accepted(event.modifiers & Qt.ShiftModifier ? -1 : 1); }
            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } field.accepted(event.modifiers & Qt.ShiftModifier ? -1 : 1); }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => { mouse.accepted = true; entryMenu.open(); }
            }
            Platform.Menu {
                id: entryMenu
                onAboutToShow: if (bar.window) bar.window.menusOpen++
                onAboutToHide: if (bar.window) bar.window.menusOpen = Math.max(0, bar.window.menusOpen - 1)
                Platform.MenuItem { text: qsTr("Cut"); enabled: entry.selectedText.length > 0; onTriggered: entry.cut() }
                Platform.MenuItem { text: qsTr("Copy"); enabled: entry.selectedText.length > 0; onTriggered: entry.copy() }
                Platform.MenuItem { text: qsTr("Paste"); enabled: entry.canPaste; onTriggered: entry.paste() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: qsTr("Select All"); enabled: entry.text.length > 0; onTriggered: entry.selectAll() }
                Platform.MenuItem { text: qsTr("Clear"); enabled: entry.text.length > 0; onTriggered: entry.text = "" }
            }
        }
        Label {
            anchors.left: entry.left
            anchors.right: entry.right
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignLeft
            visible: entry.text === ""
            text: field.hint
            font.pixelSize: 11
            font.weight: bar.dark ? 500 : 400
            color: bar.dark ? "#adadad" : "#8a8a8a"
        }
        Label {
            id: count
            visible: field.note !== ""
            anchors.right: parent.right
            anchors.rightMargin: clearBtn.visible ? 24 : 8
            anchors.verticalCenter: parent.verticalCenter
            text: field.note
            style: Theme.text.footnote
            color: Look.note
        }
        // Circular clear ("x") button on non-empty search fields.
        Rectangle {
            id: clearBtn
            visible: field.clearable && entry.text !== ""
            anchors.right: parent.right
            anchors.rightMargin: 5
            anchors.verticalCenter: parent.verticalCenter
            width: 12
            height: 12
            radius: 6
            color: bar.dark ? "#8d8d8d" : "#7f7f7f"
            Item {
                anchors.centerIn: parent
                width: 6
                height: 6
                Rectangle {
                    anchors.centerIn: parent
                    width: 6
                    height: 1.2
                    radius: 0.6
                    rotation: 45
                    color: bar.fieldFill
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 6
                    height: 1.2
                    radius: 0.6
                    rotation: -45
                    color: bar.fieldFill
                }
            }
            MouseArea {
                anchors.fill: parent
                anchors.margins: -3
                onClicked: {
                    entry.text = "";
                    entry.forceActiveFocus();
                }
            }
        }
    }

    Field {
        id: search
        anchors.left: parent.left
        anchors.leftMargin: 7
        anchors.right: arrows.left
        anchors.rightMargin: 7
        y: 5
        height: 22
        hint: qsTr("Find")
        glyph: "search"
        clearable: true
        pill: true
        note: value === "" || bar.matches < 0 ? "" : bar.matches === 0 ? "Not found" : bar.matches > 10000 ? "10,000+ found" : (bar.matches + " found")
        onAccepted: (direction) => bar.next(direction)
    }
    Rectangle {
        id: arrows
        anchors.right: doneButton.left
        anchors.rightMargin: 8
        y: 6
        width: 32
        height: 20
        radius: 5
        color: bar.btnFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: bar.dark ? "#9a9a9a" : "#444444"
        Rectangle {
            id: backBtn
            anchors.left: parent.left
            width: parent.width / 2
            height: parent.height
            topLeftRadius: 5; bottomLeftRadius: 5
            color: backArea.pressed && bar.matches > 0 ? bar.btnPress : "transparent"
            activeFocusOnTab: bar.matches > 0
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Previous")
            Keys.onPressed: (event) => {
                if (bar.matches > 0 && (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
                    bar.next(-1);
                    event.accepted = true;
                }
            }
            Rectangle {
                visible: backBtn.activeFocus && backBtn.focusReason === Qt.TabFocusReason
                anchors.fill: parent; anchors.margins: -2
                radius: 6; color: "transparent"; border.width: 2; border.color: Theme.accent.bg
            }
            Glyph {
                anchors.centerIn: parent
                name: "chevronLeft"
                size: 13
                color: bar.btnText
                opacity: bar.matchNib || bar.matches > 0 ? 1.0 : 0.45
            }
            MouseArea {
                id: backArea
                anchors.fill: parent
                enabled: bar.matches > 0
                onClicked: bar.next(-1)
            }
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 4
            width: 1
            height: 12
            color: bar.btnRule
        }
        Rectangle {
            id: fwdBtn
            anchors.right: parent.right
            width: parent.width / 2
            height: parent.height
            topRightRadius: 5; bottomRightRadius: 5
            color: fwdArea.pressed && bar.matches > 0 ? bar.btnPress : "transparent"
            activeFocusOnTab: bar.matches > 0
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Next")
            Keys.onPressed: (event) => {
                if (bar.matches > 0 && (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
                    bar.next(1);
                    event.accepted = true;
                }
            }
            Rectangle {
                visible: fwdBtn.activeFocus && fwdBtn.focusReason === Qt.TabFocusReason
                anchors.fill: parent; anchors.margins: -2
                radius: 6; color: "transparent"; border.width: 2; border.color: Theme.accent.bg
            }
            Glyph {
                anchors.centerIn: parent
                name: "chevronRight"
                size: 13
                color: bar.btnText
                opacity: bar.matchNib || bar.matches > 0 ? 1.0 : 0.45
            }
            MouseArea {
                id: fwdArea
                anchors.fill: parent
                enabled: bar.matches > 0
                onClicked: bar.next(1)
            }
        }
    }
    Rectangle {
        id: doneButton
        anchors.right: replaceCheck.visible ? replaceCheck.left : parent.right
        anchors.rightMargin: 8
        y: 6
        width: 47.5
        height: 20
        radius: 5
        color: doneArea.pressed ? bar.btnPress : bar.btnFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: bar.dark ? "#9a9a9a" : "#444444"
        Accessible.role: Accessible.Button
        Accessible.name: qsTr("Done")
        Label {
            anchors.centerIn: parent
            text: qsTr("Done")
            font.pixelSize: 11
            font.weight: bar.dark ? 500 : 400
            color: bar.btnText
        }
        MouseArea {
            id: doneArea
            anchors.fill: parent
            onClicked: bar.done()
        }
    }
    // The Replace check box (not over a note that can't be changed).
    Item {
        id: replaceCheck
        visible: bar.can
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: 6
        width: box.width + 5 + replaceLabel.implicitWidth
        height: 20
        Accessible.role: Accessible.CheckBox
        Accessible.name: qsTr("Replace")
        Rectangle {
            id: box
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 14
            radius: 4
            color: bar.replacing ? (bar.matchNib ? (bar.dark ? "#434141" : "#dbdbdb") : (Theme.accentName === "blue" ? (bar.dark ? "#127eff" : "#0078fa") : Theme.accent.bg)) : (bar.dark ? "#393838" : "#e6e6e6")
            Glyph {
                visible: bar.replacing
                anchors.centerIn: parent
                name: "check"
                size: 11
                weight: 2.6
                color: bar.matchNib ? (bar.dark ? "#e3e2e2" : "#212121") : "#ffffff"
            }
        }
        Label {
            id: replaceLabel
            anchors.left: box.right
            anchors.leftMargin: 4.5
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("Replace")
            font.pixelSize: 11
            font.weight: bar.dark ? 500 : 400
            color: bar.dark ? "#dedddd" : "#272727"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: bar.replacing = !bar.replacing
        }
    }

    Field {
        id: replace
        visible: bar.replacing && bar.can
        anchors.left: search.left
        anchors.right: search.right
        y: 30
        height: 22
        hint: qsTr("Replace")
        onAccepted: bar.replaceOne()
    }
    // macOS 27.3 joined segmented pill: Replace | All.
    Rectangle {
        id: replaceGroup
        visible: replace.visible
        anchors.left: arrows.left
        y: 31
        width: 95.5
        height: 20
        radius: 5
        color: bar.btnFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: bar.dark ? "#9a9a9a" : "#444444"
        readonly property bool canReplace: bar.matchNib || bar.matches > 0
        Rectangle {
            anchors.left: parent.left
            width: 62
            height: parent.height
            topLeftRadius: 5; bottomLeftRadius: 5
            color: repOneArea.pressed && replaceGroup.canReplace ? bar.btnPress : "transparent"
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Replace")
            Label {
                anchors.centerIn: parent
                text: qsTr("Replace")
                font.pixelSize: 11
                font.weight: bar.dark ? 500 : 400
                color: bar.btnText
                opacity: replaceGroup.canReplace ? 1.0 : 0.45
            }
            MouseArea {
                id: repOneArea
                anchors.fill: parent
                enabled: replaceGroup.canReplace
                onClicked: bar.replaceOne()
            }
        }
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 62
            y: 4
            width: 1
            height: 12
            color: bar.btnRule
        }
        Rectangle {
            anchors.right: parent.right
            width: 33.5
            height: parent.height
            topRightRadius: 5; bottomRightRadius: 5
            color: repAllArea.pressed && replaceGroup.canReplace ? bar.btnPress : "transparent"
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("All")
            Label {
                anchors.centerIn: parent
                text: qsTr("All")
                font.pixelSize: 11
                font.weight: bar.dark ? 500 : 400
                color: bar.btnText
                opacity: replaceGroup.canReplace ? 1.0 : 0.45
            }
            MouseArea {
                id: repAllArea
                anchors.fill: parent
                enabled: replaceGroup.canReplace
                onClicked: bar.replaceEvery()
            }
        }
    }
}
