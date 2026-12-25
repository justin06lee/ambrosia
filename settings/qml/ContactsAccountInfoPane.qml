import QtQuick
import Ambrosia

// macOS 27.3 Contacts — Accounts > Account Information tab (ABAccountsPreferencesModule.nib, 341×288 pt)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool accountEnabled: true
    property string descriptionText: ""
    property string userName: ""
    property string password: ""
    property var fetchModes: [qsTr("Automatically"), qsTr("Every 5 minutes"), qsTr("Every 15 minutes"), qsTr("Every hour"), qsTr("Manually")]
    property int fetchIndex: 0

    signal settingsEdited()

    implicitWidth: 341
    implicitHeight: 288
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#ffffff"

    onDkChanged: {
        enableCheckCanvas.requestPaint()
        fetchChevronCanvas.requestPaint()
    }
    onAccountEnabledChanged: enableCheckCanvas.requestPaint()

    // Enable this account checkbox (128, 21, 14×14)
    Rectangle {
        x: 128
        y: 21
        width: 14
        height: 14
        radius: 4
        color: root.accountEnabled
            ? (root.dk ? "#484848" : "#e2e2e2")
            : (root.dk ? "#3d3d3d" : "#ebebeb")

        Canvas {
            id: enableCheckCanvas
            anchors.fill: parent
            visible: root.accountEnabled
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#e3e2e2" : "#212121"
                ctx.lineWidth = 1.65
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.4, 7.2)
                ctx.lineTo(5.9, 9.7)
                ctx.lineTo(10.6, 4.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.accountEnabled = !root.accountEnabled
                root.settingsEdited()
            }
        }
    }

    Text {
        x: 146.5
        y: 21
        text: qsTr("Enable this account")
        color: root.dk ? "#dedddd" : "#272727"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.letterSpacing: Theme.trackingFor(11)

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.accountEnabled = !root.accountEnabled
                root.settingsEdited()
            }
        }
    }

    // Row 0: Description
    Text {
        x: 0
        y: 46.5
        width: 121
        horizontalAlignment: Text.AlignRight
        text: qsTr("Description:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Rectangle {
        x: 127
        y: 41
        width: 198
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: descInput.text.length === 0
            text: qsTr("Work, Personal")
            color: root.dk ? "#9e9e9e" : "#777777"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }

        TextInput {
            id: descInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.descriptionText
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
            onTextEdited: {
                root.descriptionText = text
                root.settingsEdited()
            }
        }
    }

    // Row 1: User Name
    Text {
        x: 0
        y: 76.5
        width: 121
        horizontalAlignment: Text.AlignRight
        text: qsTr("User Name:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Rectangle {
        x: 127
        y: 71
        width: 198
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: userInput.text.length === 0
            text: qsTr("janedoe")
            color: root.dk ? "#9e9e9e" : "#777777"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }

        TextInput {
            id: userInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.userName
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
            onTextEdited: {
                root.userName = text
                root.settingsEdited()
            }
        }
    }

    // Row 2: Password
    Text {
        x: 0
        y: 106.5
        width: 121
        horizontalAlignment: Text.AlignRight
        text: qsTr("Password:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Rectangle {
        x: 127
        y: 101
        width: 198
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
            onTextEdited: {
                root.password = text
                root.settingsEdited()
            }
        }
    }

    // Row 3: Fetch popup
    Text {
        x: 0
        y: 135.5
        width: 121
        horizontalAlignment: Text.AlignRight
        text: qsTr("Fetch:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Rectangle {
        x: 128
        y: 132
        width: 196
        height: 20
        radius: 5
        color: root.dk ? "#363636" : "#efefef"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.fetchModes[Math.max(0, Math.min(root.fetchIndex, root.fetchModes.length - 1))]
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }

        Canvas {
            id: fetchChevronCanvas
            x: parent.width - 18
            y: 3
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 5.5)
                ctx.lineTo(6.5, 3.0)
                ctx.lineTo(9.0, 5.5)
                ctx.moveTo(4.0, 8.5)
                ctx.lineTo(6.5, 11.0)
                ctx.lineTo(9.0, 8.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.fetchIndex = (root.fetchIndex + 1) % root.fetchModes.length
                root.settingsEdited()
            }
        }
    }
}
