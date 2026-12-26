import QtQuick
import Ambrosia

// Notes Smart Folder Date filter row (mode pop-up, start/end date pickers,
// "In the Past" count + unit pop-up), pixel-matched to macOS 27.3 Notes'
// SmartFolderDateFilterView.nib (668×24 pt).
Rectangle {
    id: root

    implicitWidth: 668
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"
    clip: true

    property string rangeMode: "Today"
    property string startDate: "11/19/2026"
    property string endDate: "11/19/2026"
    property string countText: ""
    property string unitMode: "Hours"

    signal rangeModeClicked()
    signal unitModeClicked()

    readonly property color popFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color popInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color dateInk: dark ? "#e5e5e5" : "#262626"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"

    component FilterPopup: Rectangle {
        property string label: ""
        signal clicked()
        y: 0; height: 22; radius: 6
        color: root.popFill

        Text {
            x: 12; y: -0.5; width: parent.width - 30; height: parent.height
            text: parent.label
            color: root.popInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20; y: 3.5; width: 12; height: 15
            property color ink: root.popInk
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.popInk;
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0);
                ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4);
                ctx.stroke();
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    FilterPopup { x: 0; width: 139.5; label: root.rangeMode; onClicked: root.rangeModeClicked() }

    // Start date field (x=145.5, y=-1, w=82, h=24, r=6)
    Rectangle {
        x: 145.5; y: -1; width: 82; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 6; anchors.topMargin: 2
            text: root.startDate; color: root.dateInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); font.features: ({ "tnum": 1 })
            verticalAlignment: TextInput.AlignVCenter; selectByMouse: true; clip: true
            onTextEdited: root.startDate = text
        }
    }

    Text { x: 233.5; y: 0.5; height: 16; text: "to"; color: root.labelInk; renderType: Text.NativeRendering; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); verticalAlignment: Text.AlignVCenter }

    // End date field (x=252, y=-1, w=82, h=24, r=6)
    Rectangle {
        x: 252; y: -1; width: 82; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 6; anchors.topMargin: 2
            text: root.endDate; color: root.dateInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); font.features: ({ "tnum": 1 })
            verticalAlignment: TextInput.AlignVCenter; selectByMouse: true; clip: true
            onTextEdited: root.endDate = text
        }
    }

    Text { x: 340; y: 0.5; height: 16; text: "In the Past"; color: root.labelInk; renderType: Text.NativeRendering; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); verticalAlignment: Text.AlignVCenter }

    // Numeric count field (x=411, y=-1, w=52, h=24, r=6)
    Rectangle {
        x: 411; y: -1; width: 52; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            text: root.countText; color: root.labelInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); font.features: ({ "tnum": 1 })
            verticalAlignment: TextInput.AlignVCenter; selectByMouse: true; clip: true
            onTextEdited: root.countText = text
        }
    }

    FilterPopup { x: 470; width: 198; label: root.unitMode; onClicked: root.unitModeClicked() }
}
