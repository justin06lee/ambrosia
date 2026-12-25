import QtQuick
import Ambrosia

// Messages ▸ Settings ▸ iMessage details pane, pixel-matched to macOS 27.3
// Messages.app (MessagesAppKitBridge.bundle/CKiMessageDetailsView.nib, 655×662 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 655
    implicitHeight: 662
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string appleAccount: "<<Do Not Localize>>"
    property var reachableAddresses: []
    property bool sendReadReceipts: false
    property string startFromAddress: ""

    signal updateAccountClicked()
    signal signOutClicked()
    signal openSystemSettingsClicked()
    signal startFromClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"

    // Row 1: Apple Account + Update Apple Account Settings + Sign Out
    Text {
        x: 8; y: 12; width: 101; height: 16
        text: "Apple Account:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    Text {
        x: 111; y: 12; width: 217; height: 16
        text: root.appleAccount
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    Rectangle {
        x: 352; y: 12; width: 214.5; height: 24; radius: 7
        color: updArea.pressed ? root.ctrlPressed : root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Update Apple Account Settings"
            color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea { id: updArea; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.updateAccountClicked() }
    }
    Rectangle {
        x: 570.5; y: 12; width: 76.5; height: 24; radius: 7
        color: outArea.pressed ? root.ctrlPressed : root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Sign Out"
            color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea { id: outArea; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.signOutClicked() }
    }

    // Row 2: Messages in iCloud + Open System Settings…
    Text {
        x: 8; y: 48; width: 463; height: 16
        text: "Messages in iCloud"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    Rectangle {
        x: 477.5; y: 44; width: 169.5; height: 24; radius: 7
        color: sysArea.pressed ? root.ctrlPressed : root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Open System Settings..."
            color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea { id: sysArea; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.openSystemSettingsClicked() }
    }

    // Separator 1 (y=75.5)
    Rectangle { x: 8; y: 75.5; width: 639; height: 1; color: root.sepColor }

    // Reachable addresses heading + white well table (20,109 627×439)
    Text {
        x: 8; y: 85; width: 230; height: 16
        text: "You can be reached for messages at:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    Rectangle {
        x: 20; y: 109; width: 627; height: 439
        color: "#ffffff"
        border.width: 1; border.color: root.tableBorder
        clip: true

        ListView {
            anchors.fill: parent; anchors.margins: 1
            model: root.reachableAddresses
            delegate: Item {
                width: ListView.view.width; height: 22
                Text {
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: "#050505"; font.family: Theme.uiFont; font.pixelSize: 13
                    renderType: Text.NativeRendering
                    font.variableAxes: ({ "opsz": 13 })
                }
            }
        }
    }

    // Separator 2 (y=555.5)
    Rectangle { x: 8; y: 555.5; width: 639; height: 1; color: root.sepColor }

    // Send read receipts checkbox (8,567 14×14)
    Rectangle {
        x: 8; y: 567; width: 14; height: 14; radius: 3.5
        color: root.sendReadReceipts ? root.chkOn : root.chkOff
        Canvas {
            anchors.fill: parent; visible: root.sendReadReceipts
            property color ink: root.chkGlyph
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.7; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.4, 7.3); ctx.lineTo(5.9, 10.1); ctx.lineTo(10.6, 4.0); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.sendReadReceipts = !root.sendReadReceipts }
    }
    Text {
        x: 28; y: 566; height: 16
        text: "Send read receipts"
        color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    Text {
        x: 25; y: 589; width: 590; height: 13
        text: "When this is on, people are notified when you have read their messages. This enables read receipts for all conversations."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 10 })
    }

    // Start new conversations from popup (8,630 200×24)
    Text {
        x: 8; y: 610; width: 190; height: 16
        text: "Start new conversations from:"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    Rectangle {
        x: 8; y: 630; width: 200; height: 24; radius: 7
        color: popArea.pressed ? root.ctrlPressed : root.ctrlFill
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: root.startFromAddress
            color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        Canvas {
            x: parent.width - 20; y: 5; width: 14; height: 14
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2)
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8)
                ctx.stroke()
            }
        }
        MouseArea { id: popArea; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.startFromClicked() }
    }
}
