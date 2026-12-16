import QtQuick
import Ambrosia
import TextEditor

// The Find bar, between the bars and the text: what's typed is looked for
// as it is typed, Return goes to the next place (Shift the one before),
// the arrows do the same, Done or Escape puts it away. With Replace
// checked a second row replaces the one found, or all.
Rectangle {
    id: bar

    required property var window
    property alias text: search.value
    property alias replacement: replace.value
    property bool replacing: false
    // How many there are of it; -1 before anything is looked for.
    property int matches: -1
    readonly property bool editing: search.input.activeFocus || replace.input.activeFocus
    signal next(int direction)
    signal replaceOne()
    signal replaceEvery()
    signal done()

    function focusField() {
        search.input.forceActiveFocus();
        search.input.selectAll();
    }

    height: replacing ? 58 : 32
    color: Look.dark ? "#211f1f" : "#ffffff"

    readonly property color btnFill: Look.dark ? "#383736" : "#eaeaea"
    readonly property color btnPress: Look.dark ? "#464544" : "#dcdcdc"
    readonly property color btnRule: Look.dark ? "#656464" : "#b5b5b5"
    readonly property color btnText: Look.dark ? "#dfdfdf" : "#242424"
    readonly property color fieldFill: Look.dark ? "#181717" : "#ffffff"
    readonly property color fieldRim: Look.dark ? "#2b2a2a" : "#dcdcdc"

    Rectangle { y: parent.height - 0.5; width: parent.width; height: 0.5; color: Look.dark ? "#3f3e3d" : "#dddddd" }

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
        border.width: entry.activeFocus ? 0 : 0.5
        border.color: bar.fieldRim
        // macOS 26 outer focus ring around the field.
        Rectangle {
            visible: entry.activeFocus
            anchors.fill: parent
            anchors.margins: -2.5
            radius: parent.radius + 2.5
            color: "transparent"
            border.width: 2.5
            border.color: Look.dark ? "#2f6490" : "#90aef5"
        }
        Glyph {
            visible: field.glyph !== ""
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            name: field.glyph
            size: 13
            color: Look.titleNote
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
            x: field.glyph !== "" ? 24 : 8
            width: parent.width - x - 8 - (clearBtn.visible ? 18 : 0) - (count.visible ? count.width + 6 : 0)
            anchors.verticalCenter: parent.verticalCenter
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: Look.dark ? "#dcdcdc" : "#262626"
            selectionColor: Theme.accent.highlight
            selectedTextColor: Look.controlText
            renderType: Text.NativeRendering
            selectByMouse: true
            clip: true
            Keys.onEscapePressed: bar.done()
            Keys.onReturnPressed: (event) => field.accepted(event.modifiers & Qt.ShiftModifier ? -1 : 1)
            Keys.onEnterPressed: (event) => field.accepted(event.modifiers & Qt.ShiftModifier ? -1 : 1)
        }
        Label {
            x: entry.x
            anchors.verticalCenter: parent.verticalCenter
            visible: entry.text === ""
            text: field.hint
            font.pixelSize: 12
            color: Look.titleNote
        }
        Label {
            id: count
            visible: field.note !== ""
            x: parent.width - width - (clearBtn.visible ? 24 : 8)
            anchors.verticalCenter: parent.verticalCenter
            text: field.note
            style: Theme.text.footnote
            color: Look.titleNote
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
            color: Look.dark ? "#8d8d8d" : "#7f7f7f"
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
        x: 8
        y: 5
        width: bar.width - 16 - arrows.width - 8 - doneButton.width - 8 - replaceCheck.width - 8
        hint: "Find"
        glyph: "search"
        clearable: true
        pill: true
        note: value === "" || bar.matches < 0 ? "" : bar.matches === 0 ? "Not found" : bar.matches + " found"
        onAccepted: (direction) => bar.next(direction)
    }
    Rectangle {
        id: arrows
        x: search.x + search.width + 8
        y: 5
        width: 33
        height: 22
        radius: 6
        color: bar.btnFill
        Rectangle {
            anchors.left: parent.left
            width: parent.width / 2
            height: parent.height
            topLeftRadius: 6; bottomLeftRadius: 6
            color: backArea.pressed ? bar.btnPress : "transparent"
            Glyph {
                anchors.centerIn: parent
                name: "chevronLeft"
                size: 13
                color: bar.btnText
            }
            MouseArea {
                id: backArea
                anchors.fill: parent
                onClicked: bar.next(-1)
            }
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 5
            width: 1
            height: 12
            color: bar.btnRule
        }
        Rectangle {
            anchors.right: parent.right
            width: parent.width / 2
            height: parent.height
            topRightRadius: 6; bottomRightRadius: 6
            color: fwdArea.pressed ? bar.btnPress : "transparent"
            Glyph {
                anchors.centerIn: parent
                name: "chevronRight"
                size: 13
                color: bar.btnText
            }
            MouseArea {
                id: fwdArea
                anchors.fill: parent
                onClicked: bar.next(1)
            }
        }
    }
    Rectangle {
        id: doneButton
        x: arrows.x + arrows.width + 8
        y: 5
        width: 48
        height: 22
        radius: 6
        color: doneArea.pressed ? bar.btnPress : bar.btnFill
        Label {
            anchors.centerIn: parent
            text: "Done"
            font.pixelSize: 12
            color: bar.btnText
        }
        MouseArea {
            id: doneArea
            anchors.fill: parent
            onClicked: bar.done()
        }
    }
    // The Replace check box.
    Item {
        id: replaceCheck
        x: doneButton.x + doneButton.width + 8
        y: 5
        width: box.width + 5 + replaceLabel.implicitWidth
        height: 22
        Rectangle {
            id: box
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 14
            radius: 4
            color: bar.replacing ? Theme.accent.bg : (Look.dark ? "#373635" : "#e6e6e6")
            Glyph {
                visible: bar.replacing
                anchors.centerIn: parent
                name: "check"
                size: 11
                color: "#ffffff"
            }
        }
        Label {
            id: replaceLabel
            x: box.width + 5
            anchors.verticalCenter: parent.verticalCenter
            text: "Replace"
            font.pixelSize: 12
            color: Look.dark ? "#dddddd" : "#272727"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: bar.replacing = !bar.replacing
        }
    }

    Field {
        id: replace
        visible: bar.replacing
        x: 8
        y: 31
        width: search.width
        hint: "Replace"
        onAccepted: bar.replaceOne()
    }
    // macOS 26 joined segmented pill: Replace | All.
    Rectangle {
        id: replaceGroup
        visible: bar.replacing
        x: replace.x + replace.width + 8
        y: 31
        width: 95
        height: 22
        radius: 6
        color: bar.btnFill
        readonly property bool canReplace: bar.matches > 0
        Rectangle {
            anchors.left: parent.left
            width: 62
            height: parent.height
            topLeftRadius: 6; bottomLeftRadius: 6
            color: repOneArea.pressed && replaceGroup.canReplace ? bar.btnPress : "transparent"
            Label {
                anchors.centerIn: parent
                text: "Replace"
                font.pixelSize: 12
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
            x: 62
            y: 5
            width: 1
            height: 12
            color: bar.btnRule
        }
        Rectangle {
            anchors.right: parent.right
            width: 32
            height: parent.height
            topRightRadius: 6; bottomRightRadius: 6
            color: repAllArea.pressed && replaceGroup.canReplace ? bar.btnPress : "transparent"
            Label {
                anchors.centerIn: parent
                text: "All"
                font.pixelSize: 12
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
