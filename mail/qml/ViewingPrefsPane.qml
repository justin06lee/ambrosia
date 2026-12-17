import QtQuick
import Ambrosia

// Mail Settings Viewing preference pane, pixel-matched to macOS 26 Mail's
// ViewerPreferences.nib (543×412 pt).
Rectangle {
    id: root

    implicitWidth: 543
    implicitHeight: 412
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string listPreview: "2 Lines"
    property string discardDestination: "Trash"
    property bool autoViewNext: false
    property string messageHeaders: "Default"
    property bool boldUnread: false
    property bool useSmartAddresses: false
    property bool darkMessageBackgrounds: false
    property bool highlightUngrouped: false
    property color highlightColor: "#1537ff"
    property bool includeRelated: true
    property bool mostRecentOnTop: false
    property string markAsReadBehavior: "Default"

    signal highlightColorClicked()
    signal helpClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color subInk: Theme.dark ? "#d8d8d8" : "#2f2f2f"
    readonly property color ctrlFill: Theme.dark ? "#363636" : "#e8e8e8"
    readonly property color ctrlInk: Theme.dark ? "#e4e4e4" : "#2f2f2f"
    readonly property color checkOffFill: Theme.dark ? "#3d3d3d" : "#e3e3e3"
    readonly property color checkOnFill: Theme.dark ? "#484848" : "#dbdbdb"
    readonly property color checkOnTick: Theme.dark ? "#dedede" : "#3a3a3a"
    readonly property color wellOuter: Theme.dark ? "#3d3d3d" : "#e3e3e3"
    readonly property color wellInnerBorder: Theme.dark ? "#3d4eff" : "#032ce6"

    component ViewPopup: Rectangle {
        property string label: ""
        signal clicked()
        height: 24; radius: 6
        color: root.ctrlFill

        Text {
            x: 12; y: 0; width: parent.width - 30; height: 24
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    component ViewCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.checkOnFill : root.checkOffFill

            Canvas {
                visible: parent.parent.checked
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0; height: 16
            text: parent.label
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    Text { x: 43; y: 20; text: "List preview:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
    ViewPopup { x: 127.5; y: 16; width: 95; label: root.listPreview }

    Text { x: 43; y: 54; text: "Move discarded messages into:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
    ViewPopup { x: 242; y: 50; width: 95; label: root.discardDestination }

    ViewCheck {
        x: 43; y: 82; width: 470
        checked: root.autoViewNext
        label: "Automatically view next message after discarding or archiving a message"
        onToggled: root.autoViewNext = !root.autoViewNext
    }

    Text { x: 43; y: 122; text: "Show message headers:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
    ViewPopup { x: 198.5; y: 118; width: 115; label: root.messageHeaders }

    ViewCheck {
        x: 56; y: 150; width: 320
        checked: root.boldUnread
        label: "Display unread messages with bold font"
        onToggled: root.boldUnread = !root.boldUnread
    }

    ViewCheck {
        x: 56; y: 172; width: 220
        checked: root.useSmartAddresses
        label: "Use Smart Addresses"
        onToggled: root.useSmartAddresses = !root.useSmartAddresses
    }
    Text {
        x: 77; y: 189
        text: "Turn this off to always display names and addresses."
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    ViewCheck {
        x: 56; y: 208; width: 300
        checked: root.darkMessageBackgrounds
        label: "Use dark backgrounds for messages"
        onToggled: root.darkMessageBackgrounds = !root.darkMessageBackgrounds
    }

    Text { x: 43; y: 236; text: "View conversations:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }

    ViewCheck {
        x: 56; y: 260; width: 315
        checked: root.highlightUngrouped
        label: "Highlight messages with color when not grouped"
        onToggled: root.highlightUngrouped = !root.highlightUngrouped
    }
    Text {
        x: 75; y: 280
        text: "Use the View menu to group messages by conversation."
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Color well pill (x=382, y=260, w=53, h=28, r=14; inner 47×22, r=11)
    Rectangle {
        x: 382; y: 260; width: 53; height: 28; radius: 14
        color: root.wellOuter

        Rectangle {
            x: 3; y: 3; width: 47; height: 22; radius: 11
            color: root.highlightColor
            border.width: 1
            border.color: root.wellInnerBorder
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.highlightColorClicked()
        }
    }

    ViewCheck {
        x: 56; y: 301; width: 250
        checked: root.includeRelated
        label: "Include related messages"
        onToggled: root.includeRelated = !root.includeRelated
    }

    ViewCheck {
        x: 56; y: 323; width: 280
        checked: root.mostRecentOnTop
        label: "Show most recent message at the top"
        onToggled: root.mostRecentOnTop = !root.mostRecentOnTop
    }

    Text { x: 43; y: 355; text: "Mark as Read Behavior:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
    ViewPopup { x: 193; y: 351; width: 127.5; label: root.markAsReadBehavior }

    Text {
        x: 43; y: 379
        text: "Visible messages are marked as read when opening a conversation."
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Help button (x=503, y=372, 24×24, r=12)
    Rectangle {
        x: 503; y: 372; width: 24; height: 24; radius: 12
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }
}
