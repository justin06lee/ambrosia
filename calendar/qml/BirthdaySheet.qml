import QtQuick
import QtQuick.Effects
import Ambrosia
import Calendar

// Birthdays Calendar Info sheet, pixel-matched to macOS 26 Calendar's
// BirthdayCalendarInspector.nib (525×145 pt sheet: 64×64 app icon, bold 14 pt
// title, contacts description, Ignore alerts checkbox, Open Contacts… and OK).
Item {
    id: sheet

    required property var window
    property bool activeControls: true
    property bool useAppIcon: true
    property alias cardItem: card
    property string heading: "“Birthdays” Info"
    property bool ignoreAlerts: true
    signal openContactsRequested()

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color chkUnchecked: Theme.dark ? "#343434" : "#e6e6e6"
    readonly property color chkChecked: activeControls
        ? "#017aff"
        : (Theme.dark ? "#3e3e3e" : "#dbdbdb")
    readonly property color chkTick: activeControls
        ? "#ffffff"
        : (Theme.dark ? "#e5e5e5" : "#262626")
    readonly property color btnFace: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color btnPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color ink: Theme.dark ? "#ffffff" : "#000000"
    readonly property color bodyInk: Theme.dark ? "#e5e5e5" : "#262626"

    function open(titleText, ignore) {
        heading = titleText || "“Birthdays” Info";
        ignoreAlerts = ignore === undefined ? true : !!ignore;
        visible = true;
    }

    function dismiss() {
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 525
        height: 145
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // 64×64 Calendar app icon (x=20, y=17)
        Image {
            visible: sheet.useAppIcon
            x: 20; y: 17; width: 64; height: 64
            sourceSize: Qt.size(128, 128)
            source: "file:///usr/share/icons/Ambrosia/apps/scalable/org.ambrosia.calendar.svg"
        }

        // Bold 14 pt title (x=91, y=16.5)
        Text {
            x: 91; y: 16.5; width: 414
            elide: Text.ElideRight
            text: sheet.heading
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: 700
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Description (x=104, y=42.5, 11 pt Regular)
        Text {
            x: 104; y: 42.5; width: 405
            text: "This calendar automatically displays birthdays listed in your contacts."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Ignore alerts checkbox (x=104, y=62)
        Item {
            x: 104; y: 62; width: 200; height: 16
            Rectangle {
                x: 0; y: 0; width: 16; height: 16; radius: 4.5
                color: sheet.ignoreAlerts ? sheet.chkChecked : sheet.chkUnchecked
                Canvas {
                    visible: sheet.ignoreAlerts
                    anchors.fill: parent
                    property color tickColor: sheet.chkTick
                    onTickColorChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = tickColor;
                        ctx.lineWidth = 1.85;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.0, 8.2);
                        ctx.lineTo(6.8, 11.4);
                        ctx.lineTo(12.2, 4.6);
                        ctx.stroke();
                    }
                }
            }
            Text {
                x: 22.5
                anchors.verticalCenter: parent.verticalCenter
                text: "Ignore alerts"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                anchors.fill: parent
                onClicked: sheet.ignoreAlerts = !sheet.ignoreAlerts
            }
        }

        // Open Contacts... button (x=20, y=101, w=125.5, h=24, r=6.5)
        Rectangle {
            x: 20; y: 101; width: 125.5; height: 24; radius: 6.5
            color: contactsMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "Open Contacts..."
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: contactsMa
                anchors.fill: parent
                onClicked: {
                    sheet.dismiss();
                    sheet.openContactsRequested();
                }
            }
        }

        // OK button (x=433, y=101, w=72, h=24, r=6.5)
        Rectangle {
            x: 433; y: 101; width: 72; height: 24; radius: 6.5
            color: !sheet.activeControls ? sheet.btnFace
                : okMa.pressed ? "#0066d6" : "#017aff"
            Text {
                anchors.centerIn: parent
                text: "OK"
                font.family: Theme.uiFont; font.pixelSize: 13
                font.weight: sheet.activeControls ? 500 : 400
                color: sheet.activeControls ? "#ffffff" : sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }
    }
}
