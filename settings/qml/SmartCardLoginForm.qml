// macOS 26 Platform SSO SmartCard authentication form — pixel-matched to
// POBuddyAuthenticationViewController-view-411x150 (PlatformSSO.framework) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 411
    implicitHeight: 166
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string username: ""
    property string password: ""
    property int smartCardIndex: 0
    property var smartCards: ["Select SmartCard"]
    property string selectedCardName: ""
    property string pin: ""

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color inputText: dark ? "#fafafa" : "#060606"
    readonly property color placeholderColor: dark ? "#9e9e9e" : "#767676"
    readonly property color popupFill: dark ? "#303030" : "#e3e3e3"
    readonly property color popupText: dark ? "#dfdfdf" : "#232323"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Username field (y=0, outer border clipped cleanly at y=0)
    Rectangle {
        x: 92
        y: -1
        width: 227
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            y: 5
            width: 213
            height: 14
            text: "Username"
            visible: userInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: userInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            text: root.username
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inputText
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.username = text
        }
    }

    // Password field
    Rectangle {
        x: 92
        y: 29
        width: 227
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            y: 5
            width: 213
            height: 14
            text: "Password"
            visible: passInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: passInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            text: root.password
            echoMode: TextInput.Password
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inputText
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.password = text
        }
    }

    // Select SmartCard popup
    Rectangle {
        x: 93
        y: 60
        width: 225
        height: 24
        radius: 6
        color: root.popupFill

        Text {
            x: 0
            y: 0
            width: 200
            height: 24
            text: root.smartCards[root.smartCardIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupText
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: cardChevron
            x: 206
            y: 6
            width: 11
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.popupText
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5)
                ctx.lineTo(5.25, 1.25)
                ctx.lineTo(8.5, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.0, 8.0)
                ctx.lineTo(5.25, 11.25)
                ctx.lineTo(8.5, 8.0)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { cardChevron.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.smartCardIndex = (root.smartCardIndex + 1) % root.smartCards.length
        }
    }

    // No Selected SmartCard field (disabled display)
    Rectangle {
        x: 92
        y: 91
        width: 227
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            y: 5
            width: 213
            height: 14
            text: root.selectedCardName.length > 0 ? root.selectedCardName : "No Selected SmartCard"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }
    }

    // PIN field
    Rectangle {
        x: 92
        y: 121
        width: 227
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            y: 5
            width: 213
            height: 14
            text: "PIN"
            visible: pinInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: pinInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            text: root.pin
            echoMode: TextInput.Password
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inputText
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.pin = text
        }
    }
}
