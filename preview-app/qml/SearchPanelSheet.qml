import QtQuick
import QtQuick.Effects
import Ambrosia

// Search dialog sheet, pixel-matched to macOS 26 Preview's
// PVSearchPanel.nib (249×87 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string query: ""
    property var onSearch: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#333333" : "#c8c8c8"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color placeholderInk: Theme.dark ? "#9a9a9a" : "#6a6a6a"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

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

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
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
