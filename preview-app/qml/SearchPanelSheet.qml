import QtQuick
import QtQuick.Effects
import Ambrosia

// Search dialog sheet, pixel-matched to macOS 27.3 Preview's
// PVSearchPanel.nib (249×87 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string query: ""
    property var onSearch: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4c4b4b" : "#dcdcdc"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color placeholderInk: dark ? "#8e8d8d" : "#787878"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(initial, cb) {
        query = initial || "";
        onSearch = cb || null;
        visible = true;
        queryInput.forceActiveFocus();
        queryInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onSearch = null;
    }

    function submit() {
        const cb = onSearch;
        const q = query;
        dismiss();
        if (cb)
            cb(q);
    }

    implicitWidth: 249
    implicitHeight: 87
    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        visible: !sheet.matchNib
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 249
        height: 87
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // "Search:" right-aligned label (17, 24, 42×14, 11pt)
        Text {
            x: 17
            y: 24
            width: 42
            height: 14
            text: "Search:"
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        // Small outer-rim text field (65, 19, 165×24, r=6)
        Rectangle {
            x: 65
            y: 19
            width: 165
            height: 24
            radius: 6
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            Text {
                x: 6
                y: 0
                width: parent.width - 12
                height: parent.height
                visible: sheet.query === ""
                text: sheet.matchNib ? "No Selection" : "Search"
                color: sheet.placeholderInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }

            TextInput {
                id: queryInput
                x: 6
                y: 0
                width: parent.width - 12
                height: parent.height
                text: sheet.query
                onTextEdited: sheet.query = text
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                Keys.onReturnPressed: sheet.submit()
                Keys.onEnterPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Small Cancel button (101, 55, 60×20, r=5)
        Rectangle {
            x: 101
            y: 55
            width: 60
            height: 20
            radius: 5
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Small OK button (169, 55, 60×20, r=5)
        Rectangle {
            x: 169
            y: 55
            width: 60
            height: 20
            radius: 5
            color: okArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "OK"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: dismiss()
}
