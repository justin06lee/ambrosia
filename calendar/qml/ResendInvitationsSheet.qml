import QtQuick
import QtQuick.Effects
import Ambrosia

// Resend Invitations sheet, pixel-matched to macOS 26 Calendar's
// ResendInvitations.nib (480×226 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property var invitees: []
    property var onResend: null
    property var onSharingSettings: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color tableFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color headerTick: Theme.dark ? "#424242" : "#e5e5e5"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    function open(people, cb, onShare) {
        invitees = (people || []).map(p => ({ name: p.name || String(p), checked: true }));
        onResend = cb || null;
        onSharingSettings = onShare || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onResend = null;
        onSharingSettings = null;
    }

    function submit() {
        const cb = onResend;
        const chosen = invitees.filter(i => i.checked).map(i => i.name);
        dismiss();
        if (cb)
            cb(chosen);
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 480
        height: 226
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Bold 18pt heading (NSTextField x=17 + 2pt = 19, y=13, h=21)
        Text {
            x: 19
            y: 13
            height: 21
            text: "Resend Invitations"
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 18
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
        }

        // Subtitle (NSTextField x=17 + 2pt = 19, y=42, h=15)
        Text {
            x: 19
            y: 42
            height: 15
            text: "Send new calendar invitations to:"
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        // Table well (x=20, y=65, w=440, h=98)
        Rectangle {
            x: 20
            y: 65
            width: 440
            height: 98
            color: sheet.tableFill
            clip: true

            // Header column divider tick (57 - 20 = 37, y=6, w=1, h=16)
            Rectangle {
                x: 37
                y: 6
                width: 1
                height: 16
                color: sheet.headerTick
            }

            // Header bottom hairline (92 - 65 = 27, h=1.5)
            Rectangle {
                x: 0
                y: 27
                width: parent.width
                height: 1.5
                color: sheet.headerLine
            }

            ListView {
                x: 0
                y: 28
                width: parent.width
                height: parent.height - 28
                clip: true
                model: sheet.invitees
                delegate: Item {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 24

                    Rectangle {
                        x: 10
                        y: 4
                        width: 16
                        height: 16
                        radius: 4
                        color: modelData.checked ? (Theme.dark ? "#067eff" : "#0078f9") : (Theme.dark ? "#343434" : "#d5d5d5")
                    }

                    Text {
                        x: 44
                        width: parent.width - 52
                        height: parent.height
                        text: modelData.name
                        color: sheet.labelInk
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            const copy = sheet.invitees.slice();
                            copy[index] = { name: modelData.name, checked: !modelData.checked };
                            sheet.invitees = copy;
                        }
                    }
                }
            }
        }

        // Sharing Settings… button (x=20, y=183, w=134.5, h=24)
        Rectangle {
            x: 20
            y: 183
            width: 134.5
            height: 24
            radius: 6
            color: shareArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Sharing Settings…"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: shareArea
                anchors.fill: parent
                onClicked: {
                    const cb = sheet.onSharingSettings;
                    sheet.dismiss();
                    if (cb)
                        cb();
                }
            }
        }

        // Cancel button (x=280, y=183, w=84, h=24)
        Rectangle {
            x: 280
            y: 183
            width: 84
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK button (x=376, y=183, w=84, h=24)
        Rectangle {
            x: 376
            y: 183
            width: 84
            height: 24
            radius: 6
            color: okArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "OK"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: dismiss()
}
