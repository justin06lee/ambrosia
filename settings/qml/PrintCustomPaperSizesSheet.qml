import QtQuick
import Ambrosia

// Page Setup Manage Custom Paper Sizes sheet (PMCustomPaperSizes, 698x412).
// Pixel-matched against macOS 26 PrintingPrivate.framework (PMCustomPaperSizes.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 698
    implicitHeight: 412
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property var paperSizes: []
    property int selectedIndex: -1
    property string paperWidth: ""
    property string paperHeight: ""
    property var marginModes: ["User Defined"]
    property int marginModeIndex: 0
    property string marginTop: ""
    property string marginBottom: ""
    property string marginLeft: ""
    property string marginRight: ""

    signal addClicked()
    signal removeClicked(int selectedIndex)
    signal duplicateClicked(int selectedIndex)
    signal helpClicked()
    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color tableBase: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableAlt: dark ? "#292929" : "#f4f5f5"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color placeholderText: dark ? "#9e9e9e" : "#767676"
    readonly property color sepColor: dark ? "#393939" : "#dddddd"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"
    readonly property color sqBorder: dark ? "#565656" : "#afafaf"
    readonly property color sqBorderGear: dark ? "#565656" : "#b4b4b4"
    readonly property color sqGlyph: dark ? "#e2e2e2" : "#252525"

    component NumField: Rectangle {
        id: nf
        property string value: ""
        signal edited(string v)
        width: 152
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: nf.value.length === 0
            x: 6
            anchors.verticalCenter: parent.verticalCenter
            text: "0"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderText
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: nf.value
            onTextEdited: nf.edited(text)
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Left striped custom sizes table (20, 20, 351x296)
    Rectangle {
        x: 20
        y: 20
        width: 351
        height: 296
        color: root.tableBase
        border.width: 1
        border.color: root.tableBorder

        Item {
            x: 1
            y: 1
            width: 349
            height: 294
            clip: true

            Repeater {
                model: 15
                Rectangle {
                    required property int index
                    x: 0
                    y: index * 20
                    width: 349
                    height: 20
                    color: (index % 2 === 1) ? root.tableAlt : root.tableBase
                }
            }

            ListView {
                anchors.fill: parent
                clip: true
                model: root.paperSizes
                delegate: Rectangle {
                    required property int index
                    required property var modelData
                    width: ListView.view.width
                    height: 20
                    color: root.selectedIndex === index ? Theme.accent : "transparent"
                    Text {
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(modelData)
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        color: root.selectedIndex === index ? "#ffffff" : root.labelText
                    }
                    MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                }
            }
        }
    }

    // SmallSquare + / - / Action buttons below table (20, 324, 26x23; 46, 324, 26x23; 72, 324, 34x23)
    Rectangle {
        x: 20; y: 324; width: 26; height: 23
        color: root.sqBorder
        Rectangle {
            x: 1; y: 1; width: 24; height: 21
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.dark ? "#363636" : "#e3e3e3" }
                GradientStop { position: 0.25; color: root.dark ? "#383838" : "#eaeaea" }
                GradientStop { position: 0.72; color: root.dark ? "#3d3d3d" : "#f3f3f3" }
                GradientStop { position: 1.0; color: root.dark ? "#404040" : "#f7f7f7" }
            }
        }
        Rectangle { x: 8; y: 11; width: 10; height: 1; color: root.sqGlyph }
        Rectangle { x: 12.5; y: 6.5; width: 1; height: 10; color: root.sqGlyph }
        MouseArea { anchors.fill: parent; onClicked: root.addClicked() }
    }
    Rectangle {
        x: 46; y: 324; width: 26; height: 23
        color: root.sqBorder
        Rectangle {
            x: 1; y: 1; width: 24; height: 21
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.dark ? "#363636" : "#e3e3e3" }
                GradientStop { position: 0.25; color: root.dark ? "#383838" : "#eaeaea" }
                GradientStop { position: 0.72; color: root.dark ? "#3d3d3d" : "#f3f3f3" }
                GradientStop { position: 1.0; color: root.dark ? "#404040" : "#f7f7f7" }
            }
        }
        Rectangle { x: 8; y: 11; width: 10; height: 1; color: root.sqGlyph }
        MouseArea { anchors.fill: parent; onClicked: root.removeClicked(root.selectedIndex) }
    }
    Rectangle {
        x: 72; y: 324; width: 34; height: 23
        color: root.sqBorderGear
        Rectangle {
            x: 1; y: 1; width: 32; height: 21
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.dark ? "#404040" : "#fafafa" }
                GradientStop { position: 1.0; color: root.dark ? "#393939" : "#f5f5f5" }
            }
        }
        Canvas {
            id: gear
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.strokeStyle = root.sqGlyph;
                ctx.lineWidth = 1.25;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                var cx = 11.5, cy = 11.5;
                ctx.beginPath();
                ctx.arc(cx, cy, 3.6, 0, Math.PI * 2);
                ctx.stroke();
                for (var i = 0; i < 8; i++) {
                    var a = i * Math.PI / 4;
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(a) * 3.8, cy + Math.sin(a) * 3.8);
                    ctx.lineTo(cx + Math.cos(a) * 5.8, cy + Math.sin(a) * 5.8);
                    ctx.stroke();
                }
                ctx.beginPath();
                ctx.moveTo(23.5, 10.2); ctx.lineTo(26.5, 13.2); ctx.lineTo(29.5, 10.2);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { gear.requestPaint(); }
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.duplicateClicked(root.selectedIndex) }
    }

    // Right form labels & fields
    Text { x: 377; y: 24; width: 56.5; horizontalAlignment: Text.AlignRight; text: "Width:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    NumField { x: 438.5; y: 19; value: root.paperWidth; onEdited: function(v) { root.paperWidth = v; } }

    Text { x: 377; y: 58; width: 56.5; horizontalAlignment: Text.AlignRight; text: "Height:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    NumField { x: 438.5; y: 53; value: root.paperHeight; onEdited: function(v) { root.paperHeight = v; } }

    Text { x: 377; y: 107; width: 56.5; horizontalAlignment: Text.AlignRight; text: "Margins:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle {
        x: 439.5; y: 103; width: 238.5; height: 24; radius: 6; color: root.btnFill
        Text {
            x: 10; width: parent.width - 30; anchors.verticalCenter: parent.verticalCenter
            text: root.marginModeIndex >= 0 && root.marginModeIndex < root.marginModes.length ? root.marginModes[root.marginModeIndex] : ""
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText; elide: Text.ElideRight
        }
        Canvas {
            id: chev
            x: parent.width - 19; y: 5; width: 14; height: 14
            onPaint: {
                var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = root.btnText;
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { chev.requestPaint(); } }
        }
        MouseArea { anchors.fill: parent; onClicked: if (root.marginModes.length > 0) root.marginModeIndex = (root.marginModeIndex + 1) % root.marginModes.length }
    }

    Text { x: 377; y: 139; width: 56.5; horizontalAlignment: Text.AlignRight; text: "Top:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    NumField { x: 438.5; y: 134; value: root.marginTop; onEdited: function(v) { root.marginTop = v; } }

    Text { x: 377; y: 173; width: 56.5; horizontalAlignment: Text.AlignRight; text: "Bottom:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    NumField { x: 438.5; y: 168; value: root.marginBottom; onEdited: function(v) { root.marginBottom = v; } }

    Text { x: 377; y: 212; width: 56.5; horizontalAlignment: Text.AlignRight; text: "Left:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    NumField { x: 438.5; y: 207; value: root.marginLeft; onEdited: function(v) { root.marginLeft = v; } }

    Text { x: 377; y: 246; width: 56.5; horizontalAlignment: Text.AlignRight; text: "Right:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    NumField { x: 438.5; y: 241; value: root.marginRight; onEdited: function(v) { root.marginRight = v; } }

    // Bottom horizontal separator
    Rectangle { x: 20; y: 354.5; width: 658; height: 1; color: root.sepColor }

    // Help ? button
    Rectangle {
        x: 20; y: 368; width: 24; height: 24; radius: 12; color: root.btnFill
        Text { anchors.centerIn: parent; text: "?"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 534; y: 368; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 612; y: 368; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.accepted() }
    }
}
