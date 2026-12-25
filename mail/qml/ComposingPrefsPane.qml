import QtQuick
import Ambrosia

// Mail Settings Composing preference pane, pixel-matched to macOS 27.3 Mail's
// ComposingPreferences.nib (774×612 pt).
Rectangle {
    id: root

    implicitWidth: 774
    implicitHeight: 612
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: false
    property string messageFormat: "Rich Text"
    property string checkSpelling: "As I Type"
    property bool autoCopySelf: false
    property string copyMode: "Cc:"
    property bool addLinkPreviews: false
    property bool showAllGroupMembers: false
    property bool markAddresses: false
    property string markDomains: ""
    onMarkDomainsChanged: if (markDomainsInput.text !== markDomains) markDomainsInput.text = markDomains
    property string sendFromAccount: "Automatically select best account"
    property string undoSendDelay: "Off"
    property bool personalizeSmartReplies: false
    property bool useSameFormat: false
    property bool quoteOriginal: false
    property bool increaseQuoteLevel: false
    property bool includeAllOriginal: true

    signal helpClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color subInk: dark ? "#dadada" : "#515151"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color checkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color radioOnFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color radioOnDot: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color phInk: dark ? "#adadad" : "#898989"

    component MailPopup: Rectangle {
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
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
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

    component MailCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.checkOnFill : root.checkFill

            Canvas {
                visible: parent.parent.checked
                anchors.fill: parent
                property color ink: root.activeControls ? "#ffffff" : (root.dark ? "#e3e2e2" : "#212121")
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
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

    component MailRadio: Item {
        property bool selected: false
        property string label: ""
        signal clicked()
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: parent.selected ? root.radioOnFill : root.checkFill

            Rectangle {
                visible: parent.parent.selected
                anchors.centerIn: parent
                width: 5; height: 5; radius: 2.5
                color: root.radioOnDot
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
            onClicked: parent.clicked()
        }
    }

    // Section: Composing
    Text { x: 40.5; y: 16.5; text: "Composing:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

    Text { x: 74; y: 46.5; text: "Message format:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
    MailPopup { x: 187; y: 42; width: 163; label: root.messageFormat }

    Text { x: 74; y: 80.5; text: "Check spelling:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
    MailPopup { x: 187; y: 76; width: 163; label: root.checkSpelling }

    MailCheck {
        x: 75; y: 114; width: 108
        checked: root.autoCopySelf
        label: "Automatically"
        onToggled: root.autoCopySelf = !root.autoCopySelf
    }
    MailPopup { x: 187; y: 110; width: 109; label: root.copyMode }
    Text { x: 306; y: 114.5; text: "myself"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

    MailCheck {
        x: 75; y: 144; width: 180
        checked: root.addLinkPreviews
        label: "Add link previews"
        onToggled: root.addLinkPreviews = !root.addLinkPreviews
    }

    // Section: Addressing
    Text { x: 40; y: 174.5; text: "Addressing:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

    MailCheck {
        x: 75; y: 204; width: 390
        checked: root.showAllGroupMembers
        label: "When sending to a group, show all member addresses"
        onToggled: root.showAllGroupMembers = !root.showAllGroupMembers
    }

    MailCheck {
        x: 75; y: 234; width: 220
        checked: root.markAddresses
        label: "Mark addresses not ending with"
        onToggled: root.markAddresses = !root.markAddresses
    }

    // Domain text field (x=297.5, y=229, w=209, h=26, r=7)
    Rectangle {
        x: 297.5; y: 229; width: 209; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: markDomainsInput
            x: 7; y: 0.5; width: parent.width - 14; height: parent.height
            text: root.markDomains
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: TextInput.NativeRendering
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextChanged: root.markDomains = text
        }

        Text {
            visible: root.markDomains.length === 0
            x: 7; y: 0.5; width: parent.width - 14; height: parent.height
            text: "@example.com, @example.org"
            color: root.phInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
    }

    Text { x: 74.5; y: 264.5; text: "Send new messages from:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
    MailPopup { x: 240.5; y: 260; width: 252.5; label: root.sendFromAccount }

    // Section: Sending
    Text { x: 40; y: 294.5; text: "Sending:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

    Text { x: 75; y: 324.5; text: "Undo send delay:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
    MailPopup { x: 188.5; y: 320; width: 120; label: root.undoSendDelay }

    // Section: Responding
    Text { x: 40; y: 354.5; text: "Responding:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

    MailCheck {
        x: 75; y: 384; width: 240
        checked: root.personalizeSmartReplies
        label: "Personalize Smart Replies"
        onToggled: root.personalizeSmartReplies = !root.personalizeSmartReplies
    }

    MailCheck {
        x: 75; y: 414; width: 390
        checked: root.useSameFormat
        label: "Use the same message format as the original message"
        onToggled: root.useSameFormat = !root.useSameFormat
    }
    Text {
        x: 94; y: 434.5
        text: "Respond using Rich or Plain Text"
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    MailCheck {
        x: 75; y: 456; width: 300
        checked: root.quoteOriginal
        label: "Quote the text of the original message"
        onToggled: root.quoteOriginal = !root.quoteOriginal
    }

    MailCheck {
        x: 75; y: 486; width: 200
        checked: root.increaseQuoteLevel
        label: "Increase quote level"
        onToggled: root.increaseQuoteLevel = !root.increaseQuoteLevel
    }

    Text {
        x: 74; y: 516.5
        text: "When quoting text in replies or forwards:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    MailRadio {
        x: 73; y: 546; width: 300
        selected: root.includeAllOriginal
        label: "Include all of the original message text"
        onClicked: root.includeAllOriginal = true
    }

    MailRadio {
        x: 73; y: 576; width: 390
        selected: !root.includeAllOriginal
        label: "Include selected text, if any; otherwise include all text"
        onClicked: root.includeAllOriginal = false
    }

    // Help button (x=731, y=568, 24×24, r=12)
    Rectangle {
        x: 731; y: 568; width: 24; height: 24; radius: 12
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
