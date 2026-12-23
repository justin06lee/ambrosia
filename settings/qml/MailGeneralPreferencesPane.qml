import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string emailReader: ""
    property string checkFrequency: "Automatically"
    property string messageSound: ""
    property bool playOtherSounds: false
    property string unreadCount: ""
    property string notifications: ""
    property string downloadsFolder: ""
    property string removeDownloads: "Never"
    property string remindMeBehavior: "Keep in Inbox"
    property bool followUpSuggestions: true
    property bool archiveMuted: false
    property bool sendLaterUnavailable: false
    property bool preferSplitView: true
    property bool searchTrash: true
    property bool searchJunk: false
    property bool searchEncrypted: false

    signal managePluginsClicked()
    signal helpClicked()

    implicitWidth: 500
    implicitHeight: 589
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: root.dark ? "#474545" : "#dadada"
    readonly property color cbOnFill: root.dark ? "#434141" : "#dbdbdb"
    readonly property color cbOffFill: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e3e2e2" : "#212121"
    readonly property color textPrimary: root.dark ? "#fafafa" : "#060606"
    readonly property color controlText: root.dark ? "#e3e3e3" : "#242424"
    readonly property color chevronInk: root.dark ? "#dedede" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component MailPopup: Rectangle {
        property string currentText: ""
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -0.5
            width: parent.width - 30
            text: currentText
            color: root.controlText
            font.family: Theme.uiFont
            font.pixelSize: 13
            elide: Text.ElideRight
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 14
            property color ink: root.chevronInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.2, 5.2);
                ctx.lineTo(5.0, 2.4);
                ctx.lineTo(7.8, 5.2);
                ctx.moveTo(2.2, 8.8);
                ctx.lineTo(5.0, 11.6);
                ctx.lineTo(7.8, 8.8);
                ctx.stroke();
            }
        }
    }

    component MailCheckBox: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        width: 420
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: checked ? root.cbOnFill : root.cbOffFill

            Canvas {
                anchors.fill: parent
                visible: checked
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.75;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.3);
                    ctx.lineTo(6.7, 11.2);
                    ctx.lineTo(12.0, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22
            y: -0.5
            text: label
            color: root.controlText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: toggled()
        }
    }

    // PopUp rows
    Text { x: 58; y: 24; width: 169; horizontalAlignment: Text.AlignRight; text: "Default email reader:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    MailPopup { x: 235; y: 20; width: 227; currentText: root.emailReader }

    Text { x: 58; y: 58; width: 169; horizontalAlignment: Text.AlignRight; text: "Check for new messages:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    MailPopup { x: 235; y: 54; width: 227; currentText: root.checkFrequency }

    Text { x: 58; y: 92; width: 169; horizontalAlignment: Text.AlignRight; text: "New messages sound:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    MailPopup { x: 235; y: 88; width: 227; currentText: root.messageSound }

    MailCheckBox {
        x: 235; y: 120; width: 240
        checked: root.playOtherSounds
        label: "Play sounds for other mail actions"
        onToggled: root.playOtherSounds = !root.playOtherSounds
    }

    Text { x: 58; y: 160; width: 169; horizontalAlignment: Text.AlignRight; text: "Unread count:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    MailPopup { x: 235; y: 156; width: 227; currentText: root.unreadCount }

    Text { x: 58; y: 194; width: 169; horizontalAlignment: Text.AlignRight; text: "New message notifications:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    MailPopup { x: 235; y: 190; width: 227; currentText: root.notifications }

    Text { x: 58; y: 228; width: 169; horizontalAlignment: Text.AlignRight; text: "Downloads folder:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    MailPopup { x: 235; y: 224; width: 91.5; currentText: root.downloadsFolder }

    Text { x: 47; y: 262; width: 180; horizontalAlignment: Text.AlignRight; text: "Remove unedited downloads:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    MailPopup { x: 235; y: 258; width: 227; currentText: root.removeDownloads }

    Text { x: 97.5; y: 296; width: 129.5; horizontalAlignment: Text.AlignRight; text: "Remind Me behavior:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    MailPopup { x: 235; y: 292; width: 227; currentText: root.remindMeBehavior }

    // Checkboxes section
    MailCheckBox {
        x: 40; y: 324
        checked: root.followUpSuggestions
        label: "Follow Up Suggestions"
        onToggled: root.followUpSuggestions = !root.followUpSuggestions
    }

    Text {
        x: 61
        y: 344
        text: "Mail will remind you about messages that haven’t received responses."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    MailCheckBox {
        x: 40; y: 368
        checked: root.archiveMuted
        label: "Archive or delete muted messages"
        onToggled: root.archiveMuted = !root.archiveMuted
    }

    MailCheckBox {
        x: 40; y: 390
        checked: root.sendLaterUnavailable
        label: "Automatically try sending later if outgoing server is unavailable"
        onToggled: root.sendLaterUnavailable = !root.sendLaterUnavailable
    }

    MailCheckBox {
        x: 40; y: 412
        checked: root.preferSplitView
        label: "Prefer opening messages in split view when in full screen"
        onToggled: root.preferSplitView = !root.preferSplitView
    }

    Text {
        x: 40
        y: 444
        text: "When searching all mailboxes, include results from:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    MailCheckBox { x: 58; y: 468; checked: root.searchTrash; label: "Trash"; onToggled: root.searchTrash = !root.searchTrash }
    MailCheckBox { x: 58; y: 490; checked: root.searchJunk; label: "Junk"; onToggled: root.searchJunk = !root.searchJunk }
    MailCheckBox { x: 58; y: 512; checked: root.searchEncrypted; label: "Encrypted Messages"; onToggled: root.searchEncrypted = !root.searchEncrypted }

    // Bottom buttons
    Rectangle {
        x: 40
        y: 545
        width: 136.5
        height: 24
        radius: 6
        color: plgArea.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -0.5
            text: "Manage Plug-ins…"
            color: root.controlText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: plgArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.managePluginsClicked()
        }
    }

    Rectangle {
        x: 460
        y: 549
        width: 24
        height: 24
        radius: 12
        color: hlpArea.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -0.5
            text: "?"
            color: root.controlText
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
        }

        MouseArea {
            id: hlpArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }
}
