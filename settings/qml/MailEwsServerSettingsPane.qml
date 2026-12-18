// macOS 26 Mail Exchange (EWS) Server Settings pane — pixel-matched to
// Mail_PreferencesWindow_EWSServerSettingsController-view-362x300 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 362
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string userName: ""
    property string password: ""
    property bool autoManageConnection: true
    property string internalUrl: ""
    property string externalUrl: ""
    property string outgoingAccount: ""

    signal advancedExchangeClicked()

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color cbFill: dark ? "#343434" : "#dedede"
    readonly property color cbCheckedFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbCheckColor: dark ? "#dddddd" : "#262626"
    readonly property color ctrlFill: dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlPressed: dark ? "#3d3d3d" : "#d4d4d4"
    readonly property color ctrlText: dark ? "#dfdfdf" : "#232323"
    readonly property color sepColor: dark ? "#393939" : "#dddddd"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component EwsLabel: Text {
        x: 18
        width: 73
        height: 14
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    component EwsField: Rectangle {
        property alias text: efInput.text
        property alias echoMode: efInput.echoMode
        x: 98
        width: 242.5
        height: 24
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: efInput
            x: 6
            y: 4
            width: parent.width - 12
            height: 16
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
        }
    }

    EwsLabel { y: 24; text: "User Name:" }
    EwsField {
        y: 19
        text: root.userName
    }

    EwsLabel { y: 54; text: "Password:" }
    EwsField {
        y: 49
        text: root.password
        echoMode: TextInput.Password
    }

    // Automatically manage connection settings checkbox (99,80 240.5x14, checked)
    Item {
        x: 99
        y: 80
        width: 240.5
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: root.autoManageConnection ? root.cbCheckedFill : root.cbFill

            Canvas {
                id: ewsAutoCheck
                anchors.fill: parent
                visible: root.autoManageConnection
                onPaint: {
                    var ctx = getContext("2d")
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
                    function onDarkChanged() { ewsAutoCheck.requestPaint() }
                    function onAutoManageConnectionChanged() { ewsAutoCheck.requestPaint() }
                }
            }
        }

        Text {
            x: 19
            y: 0
            height: 14
            text: "Automatically manage connection settings"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.autoManageConnection = !root.autoManageConnection
        }
    }

    EwsLabel { y: 106; text: "Internal URL:" }
    EwsField {
        y: 101
        text: root.internalUrl
    }

    EwsLabel { y: 136; text: "External URL:" }
    EwsField {
        y: 131
        text: root.externalUrl
    }

    // Advanced Exchange Settings button (99,162 172.5x20, r: 5)
    Rectangle {
        x: 99
        y: 162
        width: 172.5
        height: 20
        radius: 5
        color: advExMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Advanced Exchange Settings"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.ctrlText
        }

        MouseArea {
            id: advExMa
            anchors.fill: parent
            onClicked: root.advancedExchangeClicked()
        }
    }

    // Horizontal separator (20,189.5 319.5x1)
    Rectangle {
        x: 20
        y: 189.5
        width: 319.5
        height: 1
        color: root.sepColor
    }

    Text {
        x: 20
        y: 202
        width: 125
        height: 14
        text: "Outgoing Mail Account:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // Outgoing Mail Account popup (151,199 188.5x20, r: 5)
    Rectangle {
        x: 151
        y: 199
        width: 188.5
        height: 20
        radius: 5
        color: ewsOutMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 8
            y: 0
            width: parent.width - 26
            height: parent.height
            text: root.outgoingAccount
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.ctrlText
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            id: ewsOutChev
            x: parent.width - 15
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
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
                function onDarkChanged() { ewsOutChev.requestPaint() }
            }
        }

        MouseArea {
            id: ewsOutMa
            anchors.fill: parent
        }
    }
}
