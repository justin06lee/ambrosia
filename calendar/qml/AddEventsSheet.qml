import QtQuick
import QtQuick.Effects
import Ambrosia

// Calendar iTIP "Adding new events" destination picker sheet, pixel-matched to
// macOS 27.3 Calendar's iTIPelements.nib (347×192 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 347
    implicitHeight: 192

    property string titleText: "Adding new events"
    property string messageText: "This calendar contains new events. Please select a destination calendar:"
    property var calendars: ["Item1", "Item2", "Item3"]
    property int selectedIndex: 0
    property var onAccept: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color accentBlue: dark ? "#0d7eff" : "#0078fb"
    readonly property color accentPressed: "#0066d6"
    readonly property color headingInk: dark ? "#fbfbfb" : "#242424"
    readonly property color bodyInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    function open(calendarList, cb) {
        if (calendarList && calendarList.length > 0)
            calendars = calendarList;
        selectedIndex = 0;
        onAccept = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onAccept = null;
    }

    function submit() {
        const cb = onAccept;
        const chosen = calendars[selectedIndex] || "";
        dismiss();
        if (cb)
            cb(chosen);
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 347
        height: 192
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Bold 13pt title (18, 20, 311×16)
        Text {
            x: 20
            y: 20
            width: 307
            height: 16
            text: sheet.titleText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // 11pt description (20, 56, 304×28)
        Text {
            x: 20
            y: 56
            width: 304
            height: 30
            text: sheet.messageText
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            wrapMode: Text.WordWrap
            lineHeight: 1.04
            renderType: Text.NativeRendering
        }

        // Destination calendar popup (20, 104, 307×24, r=7)
        Rectangle {
            x: 20
            y: 104
            width: 307
            height: 24
            radius: 7
            color: popMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                x: 12
                y: 0
                width: parent.width - 34
                height: parent.height
                text: sheet.calendars[sheet.selectedIndex] || ""
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                renderType: Text.NativeRendering
            }

            Canvas {
                x: parent.width - 20
                y: 6
                width: 12
                height: 12
                property color ink: sheet.btnInk
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink;
                    c.lineWidth = 1.35;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(3.2, 4.5);
                    c.lineTo(6.0, 1.8);
                    c.lineTo(8.8, 4.5);
                    c.moveTo(3.2, 7.5);
                    c.lineTo(6.0, 10.2);
                    c.lineTo(8.8, 7.5);
                    c.stroke();
                }
            }

            MouseArea {
                id: popMa
                objectName: "addEventsCalPopup"
                anchors.fill: parent
                onClicked: sheet.selectedIndex = (sheet.selectedIndex + 1) % sheet.calendars.length
            }
        }

        // Cancel button (159, 148, 78×24, r=7)
        Rectangle {
            x: 159
            y: 148
            width: 78
            height: 24
            radius: 7
            color: canMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: canMa; objectName: "addEventsCancelBtn"; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (249, 148, 78×24, r=7)
        Rectangle {
            x: 249
            y: 148
            width: 78
            height: 24
            radius: 7
            color: okMa.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)
            Text {
                anchors.centerIn: parent
                text: "OK"
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; objectName: "addEventsOkBtn"; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }
    Shortcut {
        sequences: ["Return", "Enter"]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.submit()
    }

    Keys.onEscapePressed: dismiss()
}
