// macOS 27.3 Golden Gate Mail POP Account Information pane — pixel-matched to
// Mail.app PreferencesWindow.storyboardc POPAccountInformationController (336x300) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 336
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool accountEnabled: true
    property bool enableControlActive: true
    property string descriptionText: ""
    property string emailAddress: "Edit Email Addresses..."
    property bool removeCopyFromServer: true
    property string removeSchedule: "When moved from Inbox"
    property string skipOverKb: ""

    signal editEmailAddresses()
    signal removeNowClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color disabledLabel: dark ? "#616060" : "#b8b8b8"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color cbFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbDisFill: dark ? "#2f2d2d" : "#f2f2f2"
    readonly property color cbCheckedFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbCheckColor: dark ? "#e3e2e2" : "#212121"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlDisFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Enable this account checkbox (105.5,20 210x14, disabled by default)
    Item {
        x: 105.5
        y: 20
        width: 210
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: root.enableControlActive
                ? (root.accountEnabled ? root.cbCheckedFill : root.cbFill)
                : root.cbDisFill

            Canvas {
                id: popEnCheck
                anchors.fill: parent
                visible: root.enableControlActive && root.accountEnabled
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbCheckColor
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.7)
                    ctx.lineTo(10.5, 4.3)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { popEnCheck.requestPaint() }
                    function onAccountEnabledChanged() { popEnCheck.requestPaint() }
                }
            }
        }

        Text {
            x: 19
            y: 0
            height: 14
            text: "Enable this account"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.enableControlActive ? root.labelColor : root.disabledLabel
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.enableControlActive
            onClicked: root.accountEnabled = !root.accountEnabled
        }
    }

    // Status:
    Text {
        x: 18
        y: 43
        width: 79.5
        height: 14
        text: "Status:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Description:
    Text {
        x: 18
        y: 70
        width: 79.5
        height: 14
        text: "Description:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Description text field (105.5,66 210x22 -> outer 1pt border 104.5,65 212x24, r: 6)
    Rectangle {
        x: 104.5
        y: 65
        width: 212
        height: 24
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 4
            width: parent.width - 12
            height: 16
            text: root.descriptionText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.descriptionText = text
        }
    }

    // Email Address:
    Text {
        x: 18
        y: 99
        width: 79.5
        height: 14
        text: "Email Address:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Email Address popup (105.5,96 210x20, r: 5)
    Rectangle {
        x: 105.5
        y: 96
        width: 210
        height: 20
        radius: 5
        color: popEmailMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 8
            y: 0
            width: parent.width - 26
            height: parent.height
            text: root.emailAddress
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.ctrlText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: popEmailChev
            x: parent.width - 15
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.6, 4.4)
                ctx.lineTo(5.0, 2.0)
                ctx.lineTo(7.4, 4.4)
                ctx.moveTo(2.6, 7.6)
                ctx.lineTo(5.0, 10.0)
                ctx.lineTo(7.4, 7.6)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { popEmailChev.requestPaint() }
            }
        }

        MouseArea {
            id: popEmailMa
            anchors.fill: parent
            onClicked: root.editEmailAddresses()
        }
    }

    // Horizontal separator (12,123.5 311.5x1)
    Rectangle {
        x: 12
        y: 123.5
        width: 311.5
        height: 1
        color: root.sepColor
    }

    // Remove copy from server checkbox (20,133 295.5x14)
    Item {
        x: 20
        y: 133
        width: 295.5
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: root.removeCopyFromServer ? root.cbCheckedFill : root.cbFill

            Canvas {
                id: popRemCheck
                anchors.fill: parent
                visible: root.removeCopyFromServer
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbCheckColor
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.7)
                    ctx.lineTo(10.5, 4.3)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { popRemCheck.requestPaint() }
                    function onRemoveCopyFromServerChanged() { popRemCheck.requestPaint() }
                }
            }
        }

        Text {
            x: 19
            y: 0
            height: 14
            text: "Remove copy from server after retrieving a message:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.removeCopyFromServer = !root.removeCopyFromServer
        }
    }

    // Schedule popup (37,155 167x20, disabled when unchecked)
    Rectangle {
        x: 37
        y: 155
        width: 167
        height: 20
        radius: 5
        color: root.removeCopyFromServer ? root.ctrlFill : root.ctrlDisFill

        Text {
            x: 8
            y: 0
            width: parent.width - 26
            height: parent.height
            text: root.removeSchedule
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.removeCopyFromServer ? root.ctrlText : root.disabledLabel
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            id: popSchedChev
            x: parent.width - 15
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.removeCopyFromServer ? root.ctrlText : root.disabledLabel
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.6, 4.4)
                ctx.lineTo(5.0, 2.0)
                ctx.lineTo(7.4, 4.4)
                ctx.moveTo(2.6, 7.6)
                ctx.lineTo(5.0, 10.0)
                ctx.lineTo(7.4, 7.6)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { popSchedChev.requestPaint() }
                function onRemoveCopyFromServerChanged() { popSchedChev.requestPaint() }
            }
        }
    }

    // Remove now button (212,155 86.5x20, r: 5)
    Rectangle {
        x: 212
        y: 155
        width: 86.5
        height: 20
        radius: 5
        color: remNowMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Remove now"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.ctrlText
        }

        MouseArea {
            id: remNowMa
            anchors.fill: parent
            onClicked: root.removeNowClicked()
        }
    }

    // Prompt me to skip messages over [    ] KB
    Text {
        x: 20
        y: 187
        width: 180
        height: 14
        text: "Prompt me to skip messages over"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // KB text field (205.5,183 87x22 -> outer 1pt border 204.5,182 89x24, r: 6)
    Rectangle {
        x: 204.5
        y: 182
        width: 89
        height: 24
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 4
            width: parent.width - 12
            height: 16
            text: root.skipOverKb
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.skipOverKb = text
        }
    }

    Text {
        x: 300.5
        y: 187
        width: 24
        height: 14
        text: "KB"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }
}
