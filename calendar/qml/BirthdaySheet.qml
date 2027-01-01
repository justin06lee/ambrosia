import QtQuick
import QtQuick.Effects
import Ambrosia

// Birthdays Calendar Info sheet, pixel-matched to macOS 27.3 Calendar's
// BirthdayCalendarInspector.nib (525×145 pt sheet: 64×64 app icon, bold 14 pt
// title, contacts description, Ignore alerts checkbox, Open Contacts… and OK).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool useAppIcon: true
    property alias cardItem: card
    property string heading: qsTr("“Birthdays” Info")
    property bool ignoreAlerts: true
    signal openContactsRequested()
    signal accepted(bool ignoreAlerts)

    implicitWidth: 525
    implicitHeight: 145
    width: implicitWidth
    height: implicitHeight

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color chkUnchecked: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkChecked: activeControls
        ? "#017aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color chkTick: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#017aff" : btnFace
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color checkLabelInk: dark ? "#e3e3e3" : "#343434"

    function open(titleText, ignore) {
        heading = titleText || qsTr("“Birthdays” Info");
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
        height: 145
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

        // 64×64 Calendar app icon (x=20, y=17) or sky-blue folder placeholder in matchNib
        Image {
            id: appIconImg
            visible: sheet.useAppIcon && !sheet.matchNib && status === Image.Ready
            anchors.left: parent.left; anchors.leftMargin: 20; y: 17; width: 64; height: 64
            sourceSize: Qt.size(128, 128)
            source: sheet.matchNib ? "" : App.calendarIcon
        }
        Canvas {
            visible: sheet.matchNib || !appIconImg.visible
            anchors.left: parent.left; anchors.leftMargin: 20; y: 17; width: 64; height: 64
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath(); c.roundedRect(3, 8, 22, 11, 3, 3); c.fill();
                c.beginPath(); c.roundedRect(3, 12, 58, 42, 4, 4); c.fill();
                const g = c.createLinearGradient(0, 16, 0, 56);
                g.addColorStop(0, "#68caf8");
                g.addColorStop(1, "#3baae6");
                c.fillStyle = g;
                c.beginPath(); c.roundedRect(3, 17, 58, 39, 4, 4); c.fill();
            }
        }

        // Bold 14 pt title (x=91, y=17)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 91; y: 17; width: 414
            elide: Text.ElideRight
            text: sheet.heading
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: 700
            font.variableAxes: ({ opsz: 14 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Description (x=104, y=42.5, 11 pt Regular)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 104; y: 42.5; width: 405
            text: qsTr("This calendar automatically displays birthdays listed in your contacts.")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Ignore alerts checkbox (x=104, y=62)
        Item {
            anchors.left: parent.left; anchors.leftMargin: 104; y: 62; width: 200; height: 16
            activeFocusOnTab: true
            Accessible.role: Accessible.CheckBox
            Accessible.name: qsTr("Ignore alerts")
            Accessible.checked: sheet.ignoreAlerts
            Keys.onSpacePressed: (e) => { sheet.ignoreAlerts = !sheet.ignoreAlerts; e.accepted = true; }
            Rectangle {
                anchors.left: parent.left; y: 0; width: 16; height: 16; radius: 4.5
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
                anchors.left: parent.left; anchors.leftMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Ignore alerts")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.checkLabelInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                anchors.fill: parent
                onClicked: sheet.ignoreAlerts = !sheet.ignoreAlerts
            }
        }

        // Open Contacts… button (x=20, y=101, w=125.5, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 101; width: 125.5; height: 24; radius: 7
            color: contactsMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: sheet.matchNib ? "Open Contacts..." : qsTr("Open Contacts…")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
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

        // OK button (x=433, y=101, w=72, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 433; y: 101; width: 72; height: 24; radius: 7
            color: !sheet.activeControls ? sheet.btnFace
                : okMa.pressed ? "#0066d6" : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont; font.pixelSize: 13
                font.weight: sheet.activeControls ? 500 : 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.activeControls ? "#ffffff" : sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.accept() }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
