import QtQuick
import Ambrosia

// Notes Smart Folder Date filter row (mode pop-up, start/end date pickers,
// "In the Past" count + unit pop-up), pixel-matched to macOS 27.3 Notes'
// SmartFolderDateFilterView.nib (668×22 pt).
Rectangle {
    id: root

    implicitWidth: 668
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"
    clip: true

    property string rangeMode: "Today"
    property string startDate: "11/19/2026"
    property string endDate: "11/19/2026"
    property string countText: ""
    property string unitMode: "Hours"

    signal rangeModeClicked()
    signal unitModeClicked()

    readonly property color popFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color popInk: Theme.dark ? "#e5e5e5" : "#303030"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color dateInk: Theme.dark ? "#e5e5e5" : "#303030"
    readonly property color labelInk: Theme.dark ? "#fbfbfb" : "#050505"

    component FilterPopup: Rectangle {
        property string label: ""
        signal clicked()
        y: -1; height: 24; radius: 6
        color: root.popFill

        Text {
            x: 10; width: parent.width - 30; height: parent.height
            text: parent.label
            color: root.popInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20; y: 4; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.strokeStyle = root.popInk;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.0, 6.2); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.2);
                ctx.moveTo(4.0, 9.8); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.8);
                ctx.stroke();
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    FilterPopup { x: 0; width: 139.5; label: root.rangeMode; onClicked: root.rangeModeClicked() }

    // Start date field (x=145.5, y=-2, w=82, h=24, r=6)
    Rectangle {
        x: 145.5; y: -2; width: 82; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 6; anchors.topMargin: 1
            text: root.startDate; color: root.dateInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter; selectByMouse: true; clip: true
            onTextEdited: root.startDate = text
        }
    }

    Text { x: 233.5; y: 2; height: 16; text: "to"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    // End date field (x=252, y=-2.5, w=82, h=24, r=6)
    Rectangle {
        x: 252; y: -2.5; width: 82; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 6; anchors.topMargin: 1
            text: root.endDate; color: root.dateInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter; selectByMouse: true; clip: true
            onTextEdited: root.endDate = text
        }
    }

    Text { x: 340; y: 2; height: 16; text: "In the Past"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    // Numeric count field (x=411, y=-2, w=52, h=24, r=6)
    Rectangle {
        x: 411; y: -2; width: 52; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            text: root.countText; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter; selectByMouse: true; clip: true
            onTextEdited: root.countText = text
        }
    }

    FilterPopup { x: 470; width: 198; label: root.unitMode; onClicked: root.unitModeClicked() }
}
