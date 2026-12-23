// MailAccountInformationPane.qml — Mail account information settings pane
// Reference: macOS 26 Mail_PreferencesWindow_EWSIMAPAccountInformationController-view-296x300 (opaque 294x300)
import QtQuick
import QtQuick.Controls
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 294
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight

    property bool accountEnabled: true
    property bool enableControlActive: true
    property string statusText: ""
    property string descriptionText: ""
    property string emailAddressLabel: "Edit Email Addresses\u2026"
    property var emailAddressOptions: ["Edit Email Addresses\u2026"]
    property string downloadAttachments: "Recent"
    property var downloadOptions: ["All", "Recent", "None"]
    property bool mailDropEnabled: true

    signal emailAddressSelected(string value)
    signal downloadAttachmentsSelected(string value)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color checkTextColor: dark ? "#fbfbfb" : "#050505"
    readonly property color disabledTextColor: dark ? "#616060" : "#b8b8b8"
    readonly property color disabledBoxColor: dark ? "#2f2d2d" : "#f2f2f2"
    readonly property color uncheckedBoxColor: dark ? "#393838" : "#e6e6e6"
    readonly property color checkedBoxColor: dark ? "#434141" : "#dbdbdb"
    readonly property color checkMarkColor: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color popupBg: dark ? "#353333" : "#ebebeb"
    readonly property color popupTextColor: dark ? "#e0e0e0" : "#242424"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Row 1: Enable this account (disabled by default to match macOS nib)
    Rectangle {
        id: enableBox
        x: 153
        y: 20
        width: 14
        height: 14
        radius: 4
        color: !root.enableControlActive
               ? root.disabledBoxColor
               : (root.accountEnabled ? root.checkedBoxColor : root.uncheckedBoxColor)

        Canvas {
            id: enableCheckCanvas
            anchors.fill: parent
            visible: root.accountEnabled
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.enableControlActive ? root.checkMarkColor : root.disabledTextColor
                ctx.lineWidth = 1.8
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 7.2)
                ctx.lineTo(5.8, 10.0)
                ctx.lineTo(10.8, 4.0)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { enableCheckCanvas.requestPaint() }
                function onAccountEnabledChanged() { enableCheckCanvas.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.enableControlActive
            onClicked: root.accountEnabled = !root.accountEnabled
        }
    }

    Text {
        x: 171.5
        y: 20
        text: "Enable this account"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.enableControlActive ? root.checkTextColor : root.disabledTextColor
    }

    // Row 2: Status:
    Text {
        x: 0
        width: 144
        y: 44
        horizontalAlignment: Text.AlignRight
        text: "Status:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelColor
    }

    Text {
        x: 153
        y: 44
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.checkTextColor
    }

    // Row 3: Description:
    Text {
        x: 0
        width: 144
        y: 70
        horizontalAlignment: Text.AlignRight
        text: "Description:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelColor
    }

    Rectangle {
        x: 152
        y: 65
        width: 123
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.descriptionText
            onTextEdited: root.descriptionText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            clip: true
        }
    }

    // Row 4: Email Address:
    Text {
        x: 0
        width: 144
        y: 99
        horizontalAlignment: Text.AlignRight
        text: "Email Address:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelColor
    }

    Rectangle {
        id: emailPopup
        x: 153
        y: 96
        width: 121
        height: 20
        radius: 5
        color: root.popupBg

        Text {
            x: 7
            width: 97
            anchors.verticalCenter: parent.verticalCenter
            text: root.emailAddressLabel
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popupTextColor
        }

        Canvas {
            id: emailChevron
            x: 106
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.popupTextColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5)
                ctx.lineTo(5.0, 1.5)
                ctx.lineTo(8.0, 4.5)
                ctx.moveTo(2.0, 7.5)
                ctx.lineTo(5.0, 10.5)
                ctx.lineTo(8.0, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { emailChevron.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.emailAddressSelected(root.emailAddressLabel)
        }
    }

    // Horizontal divider
    Rectangle {
        x: 12
        y: 123.5
        width: 270
        height: 1
        color: root.sepColor
    }

    // Row 5: Download Attachments:
    Text {
        x: 0
        width: 144
        y: 136
        horizontalAlignment: Text.AlignRight
        text: "Download Attachments:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelColor
    }

    Rectangle {
        id: downloadPopup
        x: 153
        y: 133
        width: 121
        height: 20
        radius: 5
        color: root.popupBg

        Text {
            x: 7
            width: 97
            anchors.verticalCenter: parent.verticalCenter
            text: root.downloadAttachments
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popupTextColor
        }

        Canvas {
            id: downloadChevron
            x: 106
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.popupTextColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5)
                ctx.lineTo(5.0, 1.5)
                ctx.lineTo(8.0, 4.5)
                ctx.moveTo(2.0, 7.5)
                ctx.lineTo(5.0, 10.5)
                ctx.lineTo(8.0, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { downloadChevron.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                var idx = root.downloadOptions.indexOf(root.downloadAttachments)
                var next = root.downloadOptions[(idx + 1) % root.downloadOptions.length]
                root.downloadAttachments = next
                root.downloadAttachmentsSelected(next)
            }
        }
    }

    // Row 6: Send large attachments with Mail Drop
    Rectangle {
        id: mailDropBox
        x: 20
        y: 161
        width: 14
        height: 14
        radius: 4
        color: root.mailDropEnabled ? root.checkedBoxColor : root.uncheckedBoxColor

        Canvas {
            id: mailDropCheckCanvas
            anchors.fill: parent
            visible: root.mailDropEnabled
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.checkMarkColor
                ctx.lineWidth = 1.8
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 7.2)
                ctx.lineTo(5.8, 10.0)
                ctx.lineTo(10.8, 4.0)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { mailDropCheckCanvas.requestPaint() }
                function onMailDropEnabledChanged() { mailDropCheckCanvas.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.mailDropEnabled = !root.mailDropEnabled
        }
    }

    Text {
        x: 38.5
        y: 161
        text: "Send large attachments with Mail Drop"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.checkTextColor

        MouseArea {
            anchors.fill: parent
            onClicked: root.mailDropEnabled = !root.mailDropEnabled
        }
    }
}
