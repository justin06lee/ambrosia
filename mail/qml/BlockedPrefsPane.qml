import QtQuick
import Ambrosia

// Mail Settings > Junk Mail > Blocked pane, pixel-matched to macOS 27.3's
// PreferencesWindow.storyboardc/BlockedList (529×411 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: false
    property bool filteringEnabled: true
    property int actionIndex: 0   // 0 = leave in Inbox, 1 = move to Trash

    signal manageBlockedContacts()
    signal helpClicked()

    implicitWidth: 529
    implicitHeight: 411
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color inkDisabled: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"

    // Enable blocked mail filtering checkbox
    Item {
        x: 20
        y: 20
        width: 240
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: root.filteringEnabled
                 ? (root.activeControls ? "#017aff" : (root.dark ? "#4c4b4b" : "#e2e2e2"))
                 : (root.dark ? "#403f3f" : "#ebebeb")
            Canvas {
                visible: root.filteringEnabled
                anchors.fill: parent
                property color ink: root.activeControls ? "#ffffff" : (root.dark ? "#e3e2e2" : "#212121")
                onInkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink;
                    c.lineWidth = 1.9;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(4.0, 8.5);
                    c.lineTo(6.8, 11.4);
                    c.lineTo(12.2, 4.8);
                    c.stroke();
                }
            }
        }

        Text {
            x: 22
            y: 0.5
            text: "Enable blocked mail filtering"
            color: root.checkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.filteringEnabled = !root.filteringEnabled
        }
    }

    Text {
        x: 20
        y: 56.5
        text: "When email from blocked address arrives:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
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
                 ? (rr.chosen ? (root.dark ? "#343232" : "#ececec") : (root.dark ? "#343232" : "#f5f5f5"))
                 : (rr.chosen
                    ? (root.activeControls ? "#017aff" : (root.dark ? "#4c4b4b" : "#e2e2e2"))
                    : (root.dark ? "#403f3f" : "#ebebeb"))

            Rectangle {
                visible: rr.chosen
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: !rr.enabledRow
                     ? (root.dark ? "#737272" : "#bdbdbd")
                     : (root.activeControls ? "#ffffff" : (root.dark ? "#e3e2e2" : "#212121"))
            }
        }

        Text {
            x: 22
            y: 0.5
            text: rr.label
            color: rr.enabledRow ? root.checkInk : root.inkDisabled
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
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
        radius: 7
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Manage Blocked Contacts"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.manageBlockedContacts()
        }
    }

    Rectangle {
        x: 485
        y: 371
        width: 24
        height: 24
        radius: 12
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 15 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }
}
