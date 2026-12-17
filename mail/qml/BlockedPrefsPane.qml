import QtQuick
import Ambrosia

// Mail Settings > Junk Mail > Blocked pane, pixel-matched to macOS 26's
// PreferencesWindow.storyboardc/BlockedList (529×407 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool filteringEnabled: false
    property int actionIndex: 0   // 0 = leave in Inbox, 1 = move to Trash

    signal manageBlockedContacts()
    signal helpClicked()

    width: 529
    height: 407
    color: dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color inkPrimary: dark ? "#e0e0e0" : "#222222"
    readonly property color inkDisabled: dark ? "#666666" : "#a0a0a0"
    readonly property color ctrlFill: dark ? "#303030" : "#e3e3e3"

    // Enable blocked mail filtering checkbox
    Item {
        x: 20
        y: 20
        width: 240
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.filteringEnabled
                 ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                 : (root.dark ? "#343434" : "#dedede")
            Canvas {
                visible: root.filteringEnabled
                anchors.fill: parent
                onPaint: {
                    const c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = root.dark ? "#e1e1e1" : "#1f1f1f";
                    c.lineWidth = 1.9;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(4.0, 8.5);
                    c.lineTo(6.8, 11.4);
                    c.lineTo(12.2, 4.8);
                    c.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint(); }
                }
            }
        }

        Text {
            x: 22
            y: 0
            text: "Enable blocked mail filtering"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.filteringEnabled = !root.filteringEnabled
        }
    }

    Text {
        x: 20
        y: 56
        text: "When email from blocked address arrives:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    component RadioRow: Item {
        id: rr
        property bool chosen: false
        property bool enabledRow: true
        property string label: ""
        signal picked()
        height: 16
        width: 340

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: !rr.enabledRow
                 ? (rr.chosen ? (root.dark ? "#2e2e2e" : "#e4e4e4") : (root.dark ? "#292929" : "#e9e9e9"))
                 : (rr.chosen ? (root.dark ? "#3e3e3e" : "#d4d4d4") : (root.dark ? "#343434" : "#dedede"))

            Rectangle {
                visible: rr.chosen
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: !rr.enabledRow
                     ? (root.dark ? "#626262" : "#a9a9a9")
                     : (root.dark ? "#e1e1e1" : "#202020")
            }
        }

        Text {
            x: 22
            y: 0
            text: rr.label
            color: rr.enabledRow ? root.inkPrimary : root.inkDisabled
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: rr.enabledRow
            onClicked: rr.picked()
        }
    }

    RadioRow {
        x: 32
        y: 80
        enabledRow: root.filteringEnabled
        chosen: root.actionIndex === 0
        label: "Mark as blocked mail, but leave it in my Inbox"
        onPicked: root.actionIndex = 0
    }

    RadioRow {
        x: 32
        y: 102
        enabledRow: root.filteringEnabled
        chosen: root.actionIndex === 1
        label: "Move it to the Trash"
        onPicked: root.actionIndex = 1
    }

    Rectangle {
        x: 20
        y: 138
        width: 182.5
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Manage Blocked Contacts"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.manageBlockedContacts()
        }
    }

    Rectangle {
        x: 485
        y: 369
        width: 24
        height: 24
        radius: 12
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }
}
