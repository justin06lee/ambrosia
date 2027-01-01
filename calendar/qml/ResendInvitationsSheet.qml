import QtQuick
import QtQuick.Effects
import Ambrosia

// Resend Invitations sheet, pixel-matched to macOS 27.3 Calendar's
// ResendInvitations.nib (480×226 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 480
    implicitHeight: 226

    property var invitees: []
    property var onResend: null
    property var onSharingSettings: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerLine: dark ? "#383838" : "#e5e5e5"
    readonly property color headerTick: dark ? "#424242" : "#e5e5e5"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color defaultFill: activeControls ? "#017aff" : ctrlFill
    readonly property color defaultPressed: activeControls ? "#0066d6" : ctrlPressed
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color defaultInk: activeControls ? "#ffffff" : btnInk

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
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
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
        width: 480
        height: 226
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Bold 18pt heading (NSTextField x=17 + 2pt = 19, y=13, h=21)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 19
            y: 13
            height: 21
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Resend Invitations")
            color: sheet.headingInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 18
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 18 })
            verticalAlignment: Text.AlignVCenter
        }

        // Subtitle (NSTextField x=17 + 1.5pt = 18.5, y=42, h=15)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 18.5
            y: 42
            height: 15
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Send new calendar invitations to:")
            color: sheet.labelInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            verticalAlignment: Text.AlignVCenter
        }

        // Table well (x=20, y=65, w=440, h=98)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 65
            width: 440
            height: 98
            color: sheet.tableFill
            clip: true

            // Header column divider ticks (57 - 20 = 37 and 449 - 20 = 429, y=6, w=1, h=16)
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 37
                y: 6
                width: 1
                height: 16
                color: sheet.headerTick
            }
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 429
                y: 6
                width: 1
                height: 16
                color: sheet.headerTick
            }

            // Header bottom hairline (92 - 65 = 27)
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                y: 27
                height: 1
                color: sheet.headerLine
            }

            ListView {
                anchors.left: parent.left
                anchors.right: parent.right
                y: 28
                height: parent.height - 28
                clip: true
                model: sheet.invitees
                ScrollKeeper { scopeKey: "invitees" }
                delegate: Item {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 24

                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        y: 4
                        width: 16
                        height: 16
                        radius: 4
                        color: modelData.checked ? "#017aff" : (sheet.dark ? "#393838" : "#e6e6e6")
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 44
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        height: parent.height
                        horizontalAlignment: Text.AlignLeft
                        text: modelData.name
                        textFormat: Text.PlainText
                        color: sheet.labelInk
                        renderType: Text.NativeRendering
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.variableAxes: ({ "opsz": 13 })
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

        // Sharing Settings… button (x=20, y=183, w=134.5, h=24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 183
            width: 134.5
            height: 24
            radius: 7
            color: shareArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: 0.5
                anchors.verticalCenterOffset: 0.5
                text: sheet.matchNib ? "Sharing Settings..." : qsTr("Sharing Settings…")
                color: sheet.btnInk
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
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

        // Cancel button (x=280, y=183, w=84, h=24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 280
            y: 183
            width: 84
            height: 24
            radius: 7
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                color: sheet.btnInk
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // OK button (x=376, y=183, w=84, h=24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 376
            y: 183
            width: 84
            height: 24
            radius: 7
            color: okArea.pressed ? sheet.defaultPressed : sheet.defaultFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                color: sheet.defaultInk
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ "opsz": 13 })
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }


    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
