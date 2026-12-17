import QtQuick
import QtQuick.Effects
import Ambrosia

// Calendar Group Info sheet, pixel-matched to macOS 26 Calendar's
// GroupInspector.nib (496×189 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string groupTitle: "Group"
    property string groupName: ""
    property string groupDescription: ""
    property var onSave: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#333333" : "#c8c8c8"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    function open(name, desc, cb) {
        groupTitle = name || "Group";
        groupName = name || "";
        groupDescription = desc || "";
        onSave = cb || null;
        visible = true;
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }

    function dismiss() {
        visible = false;
        onSave = null;
    }

    function submit() {
        const cb = onSave;
        const n = groupName.trim() || groupTitle;
        const d = groupDescription;
        dismiss();
        if (cb)
            cb(n, d);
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
        width: 496
        height: 189
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 64×64 Ambrosia blue folder glyph at (20, 20)
        Canvas {
            x: 20
            y: 20
            width: 64
            height: 64
            onPaint: {
                const c = getContext("2d");
                c.clearRect(0, 0, width, height);
                // Back tab
                c.fillStyle = "#3ba9ea";
                c.beginPath();
                c.roundedRect(3, 8, 58, 44, 6);
                c.fill();
                // Top-left folder tab
                c.beginPath();
                c.roundedRect(3, 4, 24, 14, 5);
                c.fill();
                // Front plate gradient
                const g = c.createLinearGradient(0, 14, 0, 56);
                g.addColorStop(0, "#75cffb");
                g.addColorStop(1, "#4cb7f1");
                c.fillStyle = g;
                c.beginPath();
                c.roundedRect(3, 14, 58, 42, 6);
                c.fill();
            }
        }

        // Group heading (NSTextField x=98 + 2pt = 100, y=20, w=376, h=17)
        Text {
            x: 100
            y: 20
            width: 376
            height: 17
            text: sheet.groupTitle
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Name: label (x=98, y=49, w=75.5, AlignRight)
        Text {
            x: 98
            y: 49
            width: 75.5
            height: 16
            text: "Name:"
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        // Name outer-rim field: (181.5-1, 45-1, 294.5+2, 24+2)
        Rectangle {
            x: 180.5
            y: 44
            width: 296.5
            height: 26
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            TextInput {
                id: nameInput
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                text: sheet.groupName
                onTextChanged: sheet.groupName = text
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                verticalAlignment: TextInput.AlignVCenter
                clip: true
            }
        }

        // Description: label (x=98, y=79, w=75.5, AlignRight)
        Text {
            x: 98
            y: 79
            width: 75.5
            height: 16
            text: "Description:"
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        // Description outer-rim multi-line field: (181.5-1, 79-1, 294.5+2, 58+2)
        Rectangle {
            x: 180.5
            y: 78
            width: 296.5
            height: 60
            radius: 7
            color: sheet.fieldFill
            border.width: 1
            border.color: sheet.fieldRim

            TextEdit {
                anchors.fill: parent
                anchors.margins: 6
                text: sheet.groupDescription
                onTextChanged: sheet.groupDescription = text
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                wrapMode: TextEdit.Wrap
                clip: true
            }
        }

        // Cancel button (x=320, y=145, w=72, h=24)
        Rectangle {
            x: 320
            y: 145
            width: 72
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK button (x=404, y=145, w=72, h=24)
        Rectangle {
            x: 404
            y: 145
            width: 72
            height: 24
            radius: 6
            color: okArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "OK"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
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
