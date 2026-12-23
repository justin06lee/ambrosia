import QtQuick
import Ambrosia

// Notes Smart Folder Date filter row (mode pop-up, start/end date pickers,
// "In the Past" count + unit pop-up), pixel-matched to macOS 27.3 Notes'
// SmartFolderDateFilterView.nib (668×24 pt).
Rectangle {
    id: root

    implicitWidth: 668
    implicitHeight: 24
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

    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color dateInk: dark ? "#e0e0e0" : "#242424"
    readonly property color labelInk: dark ? "#fafafa" : "#060606"

    component FilterPopup: Rectangle {
        property string label: ""
        signal clicked()
        y: 0; height: 24; radius: 6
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
            property color ink: root.popInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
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

    // Start date field (x=145.5, y=-1, w=82, h=25, r=6)
    Rectangle {
        x: 145.5; y: -1; width: 82; height: 25; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 6; anchors.topMargin: 1
            text: root.startDate; color: root.dateInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter; selectByMouse: true; clip: true
            onTextEdited: root.startDate = text
        }
    }

    Text { x: 233.5; y: 3; height: 16; text: "to"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    // End date field (x=252, y=-1.5, w=82, h=25, r=6)
    Rectangle {
        x: 252; y: -1.5; width: 82; height: 25; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 6; anchors.topMargin: 1
            text: root.endDate; color: root.dateInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter; selectByMouse: true; clip: true
            onTextEdited: root.endDate = text
        }
    }

    Text { x: 340; y: 3; height: 16; text: "In the Past"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    // Numeric count field (x=411, y=-1, w=52, h=25, r=6)
    Rectangle {
        x: 411; y: -1; width: 52; height: 25; radius: 6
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
