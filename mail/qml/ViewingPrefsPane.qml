import QtQuick
import Ambrosia

// Mail Settings Viewing preference pane, pixel-matched to macOS 27.3 Mail's
// ViewerPreferences.nib (543×412 pt).
Rectangle {
    id: root

    property bool showSummarize: false
    readonly property int sumOffset: showSummarize ? 22 : 0
    implicitWidth: 543
    implicitHeight: showSummarize ? 434 : 412
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    property bool activeControls: true
    color: root.dark ? "#242222" : "#ffffff"

    property string listPreview: "2 Lines"
    property string discardDestination: "Trash"
    property bool autoViewNext: true
    property string messageHeaders: "Default"
    property bool boldUnread: false
    property bool summarizePreviews: false
    property bool useSmartAddresses: false
    property bool darkMessageBackgrounds: true
    property bool highlightUngrouped: false
    property color highlightColor: "#1537ff"
    property bool includeRelated: true
    property bool mostRecentOnTop: false
    property string markAsReadBehavior: "Default"

    signal highlightColorClicked()
    signal helpClicked()

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: root.dark ? "#e3e3e3" : "#343434"
    readonly property color subInk: root.dark ? "#dadada" : "#515151"
    readonly property color ctrlFill: root.dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: root.dark ? "#e5e5e5" : "#262626"
    readonly property color checkOffFill: root.dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: root.activeControls ? "#017aff" : (root.dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOnTick: root.activeControls ? "#ffffff" : (root.dark ? "#e5e5e5" : "#262626")
    readonly property color wellOuter: root.dark ? "#403f3f" : "#ebebeb"
    readonly property color wellInnerBorder: root.dark ? "#455cff" : "#000be3"

    component ViewPopup: Rectangle {
        property string label: ""
        signal clicked()
        height: 24; radius: 7
        color: root.ctrlFill

        Text {
            x: 12; y: 0.5; width: parent.width - 30; height: 24
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 19.5; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4)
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
                    if (!ctx) return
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
            x: 22; y: 0.5; height: 16
            text: parent.label
            color: root.checkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    Text { x: 43; y: 20.5; text: "List preview:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
    ViewPopup { x: 127.5; y: 16; width: 95; label: root.listPreview }

    Text { x: 43; y: 54.5; text: "Move discarded messages into:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
    ViewPopup { x: 242; y: 50; width: 95; label: root.discardDestination }

    ViewCheck {
        x: 43; y: 82; width: 470
        checked: root.autoViewNext
        label: "Automatically view next message after discarding or archiving a message"
        onToggled: root.autoViewNext = !root.autoViewNext
    }

    Text { x: 43; y: 122.5; text: "Show message headers:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
    ViewPopup { x: 198.5; y: 118; width: 115; label: root.messageHeaders }

    ViewCheck {
        x: 56; y: 150; width: 320
        checked: root.boldUnread
        label: "Display unread messages with bold font"
        onToggled: root.boldUnread = !root.boldUnread
    }

    ViewCheck {
        visible: root.showSummarize
        x: 56; y: 172; width: 240
        checked: root.summarizePreviews
        label: "Summarize Message Previews"
        onToggled: root.summarizePreviews = !root.summarizePreviews
    }

    ViewCheck {
        x: 56; y: 172 + root.sumOffset; width: 220
        checked: root.useSmartAddresses
        label: "Use Smart Addresses"
        onToggled: root.useSmartAddresses = !root.useSmartAddresses
    }
    Text {
        x: 77; y: 188.5 + root.sumOffset
        text: "Turn this off to always display names and addresses."
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    ViewCheck {
        x: 56; y: 208 + root.sumOffset; width: 300
        checked: root.darkMessageBackgrounds
        label: "Use dark backgrounds for messages"
        onToggled: root.darkMessageBackgrounds = !root.darkMessageBackgrounds
    }

    Text { x: 43; y: 236.5 + root.sumOffset; text: "View conversations:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

    ViewCheck {
        x: 56; y: 260 + root.sumOffset; width: 315
        checked: root.highlightUngrouped
        label: "Highlight messages with color when not grouped"
        onToggled: root.highlightUngrouped = !root.highlightUngrouped
    }
    Text {
        x: 75; y: 279.5 + root.sumOffset
        text: "Use the View menu to group messages by conversation."
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    // Color well pill (x=382, y=260, w=53, h=28, r=14; inner 47×22, r=11)
    Rectangle {
        x: 382; y: 260 + root.sumOffset; width: 53; height: 28; radius: 14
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
        x: 56; y: 301 + root.sumOffset; width: 250
        checked: root.includeRelated
        label: "Include related messages"
        onToggled: root.includeRelated = !root.includeRelated
    }

    ViewCheck {
        x: 56; y: 323 + root.sumOffset; width: 280
        checked: root.mostRecentOnTop
        label: "Show most recent message at the top"
        onToggled: root.mostRecentOnTop = !root.mostRecentOnTop
    }

    Text { x: 43; y: 355.5 + root.sumOffset; text: "Mark as Read Behavior:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
    ViewPopup { x: 193; y: 351 + root.sumOffset; width: 127.5; label: root.markAsReadBehavior }

    Text {
        x: 43; y: 378.5 + root.sumOffset
        text: "Visible messages are marked as read when opening a conversation."
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    // Help button (x=503, y=372, 24×24, r=12)
    Rectangle {
        x: 503; y: 372 + root.sumOffset; width: 24; height: 24; radius: 12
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
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }
}
