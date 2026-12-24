import QtQuick
import QtQuick.Effects
import Ambrosia

// Birthdays Calendar Info sheet, pixel-matched to macOS 27.3 Calendar's
// BirthdayCalendarInspector.nib (525×145 pt sheet: 64×64 app icon, bold 14 pt
// title, contacts description, Ignore alerts checkbox, Open Contacts… and OK).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool useAppIcon: true
    property alias cardItem: card
    property string heading: "“Birthdays” Info"
    property bool ignoreAlerts: true
    signal openContactsRequested()
    signal accepted(bool ignoreAlerts)

    implicitWidth: 525
    implicitHeight: 148
    width: implicitWidth
    height: implicitHeight

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color chkUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color chkChecked: activeControls
        ? (dark ? "#0d7eff" : "#0078fb")
        : (dark ? "#434141" : "#dbdbdb")
    readonly property color chkTick: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")
    readonly property color btnFace: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color bodyInk: dark ? "#e0e0e0" : "#242424"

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

    function accept() {
        const val = ignoreAlerts;
        dismiss();
        accepted(val);
    }

    anchors.fill: parent
    visible: false
    z: 45

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }
    Shortcut {
        sequences: ["Return", "Enter"]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.accept()
    }

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
        visible: !sheet.matchNib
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
        height: 148
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // 64×64 Calendar app icon (x=20, y=20)
        Image {
            visible: sheet.useAppIcon
            x: 20; y: 20; width: 64; height: 64
            sourceSize: Qt.size(128, 128)
            source: "file:///usr/share/icons/Ambrosia/apps/scalable/org.ambrosia.calendar.svg"
        }

        // Bold 14 pt title (x=91, y=19.5)
        Text {
            x: 91; y: 19.5; width: 414
            elide: Text.ElideRight
            text: sheet.heading
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: 700
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Description (x=104, y=45.5, 11 pt Regular)
        Text {
            x: 104; y: 45.5; width: 405
            text: "This calendar automatically displays birthdays listed in your contacts."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Ignore alerts checkbox (x=104, y=65)
        Item {
            x: 104; y: 65; width: 200; height: 16
            activeFocusOnTab: true
            Accessible.role: Accessible.CheckBox
            Accessible.name: "Ignore alerts"
            Accessible.checked: sheet.ignoreAlerts
            Keys.onSpacePressed: (e) => { sheet.ignoreAlerts = !sheet.ignoreAlerts; e.accepted = true; }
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
                        if (!ctx) return;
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

        // Open Contacts… button (x=20, y=104, w=125.5, h=24, r=7)
        Rectangle {
            x: 20; y: 104; width: 125.5; height: 24; radius: 7
            color: contactsMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "Open Contacts…"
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

        // OK button (x=433, y=104, w=72, h=24, r=7)
        Rectangle {
            x: 433; y: 104; width: 72; height: 24; radius: 7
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
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.accept() }
        }
    }
}
