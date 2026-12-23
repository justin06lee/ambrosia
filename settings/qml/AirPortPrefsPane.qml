import QtQuick
import Ambrosia

// AirPort Utility Preferences pane (AUPreferences, 595x180).
// Pixel-matched against macOS 27.3 Golden Gate AirPort Utility.app (AUPreferences.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 595
    implicitHeight: 180
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool checkOnOpen: true
    property bool checkAutomatically: true
    property int frequencyIndex: 1
    property bool monitorProblems: true
    property bool onlyConfigured: false
    property bool monitorBonjour: true

    readonly property var frequencies: ["Daily", "Weekly", "Monthly"]

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"
    readonly property color checkFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkActiveFill: dark ? "#424141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"

    component CheckRow: Item {
        id: cb
        property bool checked: false
        property string label: ""
        signal toggled()
        width: 400
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: cb.checked ? root.checkActiveFill : root.checkFill

            Canvas {
                id: tick
                visible: cb.checked
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = root.checkGlyph;
                    ctx.lineWidth = 1.8;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.4, 8.4);
                    ctx.lineTo(6.9, 11.1);
                    ctx.lineTo(11.6, 4.9);
                    ctx.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { tick.requestPaint(); }
                }
            }
        }
        Text {
            x: 22
            y: 0
            text: cb.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: cb.toggled() }
    }

    CheckRow {
        x: 20; y: 20; width: 310
        checked: root.checkOnOpen
        label: "Check for updates when opening AirPort Utility"
        onToggled: root.checkOnOpen = !root.checkOnOpen
    }

    CheckRow {
        x: 20; y: 42; width: 225
        checked: root.checkAutomatically
        label: "Check for updates automatically:"
        onToggled: root.checkAutomatically = !root.checkAutomatically
    }

    Rectangle {
        x: 249.5
        y: 38
        width: 96.5
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.frequencies[root.frequencyIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        Canvas {
            id: chev
            x: 77.5
            y: 5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.btnText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { chev.requestPaint(); }
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.frequencyIndex = (root.frequencyIndex + 1) % root.frequencies.length }
    }

    CheckRow {
        x: 20; y: 64; width: 285
        checked: root.monitorProblems
        label: "Monitor AirPort base stations for problems"
        onToggled: root.monitorProblems = !root.monitorProblems
    }

    CheckRow {
        x: 40; y: 86; width: 370
        checked: root.onlyConfigured
        label: "Only monitor AirPort base stations that I have configured"
        onToggled: root.onlyConfigured = !root.onlyConfigured
    }

    CheckRow {
        x: 40; y: 108; width: 395
        checked: root.monitorBonjour
        label: "Monitor AirPort base stations over the Internet using Bonjour"
        onToggled: root.monitorBonjour = !root.monitorBonjour
    }

    Text {
        x: 18
        y: 132
        width: 559
        wrapMode: Text.WordWrap
        text: "Selecting \"Monitor AirPort base stations for problems\" opens AirPort Utility when a supported AirPort\nbase station's status light blinks amber"
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.labelText
    }
}
