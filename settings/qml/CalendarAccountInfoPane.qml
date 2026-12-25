import QtQuick
import Ambrosia

// macOS 27.3 Calendar — Accounts > Account Information tab (341×308)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property alias dark: root.dk
    property bool accountEnabled: true
    property string descriptionText: ""
    property string userName: ""
    property string password: ""
    property string fullName: ""
    property var refreshModes: [qsTr("Push"), qsTr("Every minute"), qsTr("Every 5 minutes"), qsTr("Every 15 minutes"), qsTr("Manually")]
    property int refreshIndex: 0
    property int availabilityMode: -1 // -1 none selected, 0 weekdays, 1 custom
    property bool fetchingAvailability: true
    property string startTime: qsTr("1:00 AM")
    property string endTime: qsTr("11:00 AM")

    signal settingsEdited()
    signal editAvailabilityClicked()

    implicitWidth: 341
    implicitHeight: 308
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#ffffff"

    onDkChanged: {
        calEnableTick.requestPaint()
        refreshChevronCanvas.requestPaint()
        availSpinnerCanvas.requestPaint()
        startStepperCanvas.requestPaint()
        endStepperCanvas.requestPaint()
    }
    onAccountEnabledChanged: calEnableTick.requestPaint()

    // Enable this account checkbox (127.5, 11, 14×14)
    Rectangle {
        x: 127.5
        y: 11
        width: 14
        height: 14
        radius: 4
        color: root.accountEnabled
            ? (root.dk ? "#484848" : "#e2e2e2")
            : (root.dk ? "#3d3d3d" : "#ebebeb")

        Canvas {
            id: calEnableTick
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
        x: 146
        y: 11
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
        y: 37.5
        width: 118.5
        horizontalAlignment: Text.AlignRight
        text: qsTr("Description:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Rectangle {
        x: 126.5
        y: 32
        width: 195.5
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: calDescInput.text.length === 0
            text: qsTr("Work, Personal")
            color: root.dk ? "#9e9e9e" : "#777777"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }

        TextInput {
            id: calDescInput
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
        y: 64.5
        width: 118.5
        horizontalAlignment: Text.AlignRight
        text: qsTr("User Name:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Rectangle {
        x: 126.5
        y: 59
        width: 195.5
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: calUserInput.text.length === 0
            text: qsTr("janedoe")
            color: root.dk ? "#9e9e9e" : "#777777"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }

        TextInput {
            id: calUserInput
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
        y: 91.5
        width: 118.5
        horizontalAlignment: Text.AlignRight
        text: qsTr("Password:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Rectangle {
        x: 126.5
        y: 86
        width: 195.5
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

    // Row 3: Full Name
    Text {
        x: 0
        y: 118.5
        width: 118.5
        horizontalAlignment: Text.AlignRight
        text: qsTr("Full Name:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Text {
        x: 128
        y: 118.5
        text: root.fullName
        color: root.dk ? "#dfdfdf" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.letterSpacing: Theme.trackingFor(11)
    }

    // Row 4: Refresh Calendars popup
    Text {
        x: 0
        y: 145.5
        width: 118.5
        horizontalAlignment: Text.AlignRight
        text: qsTr("Refresh Calendars:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Rectangle {
        x: 127.5
        y: 142
        width: 193.5
        height: 20
        radius: 5
        color: root.dk ? "#363636" : "#efefef"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.refreshModes[Math.max(0, Math.min(root.refreshIndex, root.refreshModes.length - 1))]
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.letterSpacing: Theme.trackingFor(11)
        }

        Canvas {
            id: refreshChevronCanvas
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
                root.refreshIndex = (root.refreshIndex + 1) % root.refreshModes.length
                root.settingsEdited()
            }
        }
    }

    // Availability section
    Text {
        x: 20
        y: 204.5
        text: qsTr("Availability:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Text {
        x: 128.5
        y: 204.5
        visible: root.fetchingAvailability
        text: qsTr("Fetching availability...")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.letterSpacing: Theme.trackingFor(11)
    }

    Canvas {
        id: availSpinnerCanvas
        x: 247.5
        y: 203
        width: 16
        height: 16
        visible: root.fetchingAvailability
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var cx = 8
            var cy = 8
            ctx.lineCap = "round"
            ctx.lineWidth = 1.5
            var darkPal = ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
            var lightPal = ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
            var pal = root.dk ? darkPal : lightPal
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI * 2) / 8 - Math.PI / 2
                ctx.strokeStyle = pal[i]
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 3.5, cy + Math.sin(a) * 3.5)
                ctx.lineTo(cx + Math.cos(a) * 6.5, cy + Math.sin(a) * 6.5)
                ctx.stroke()
            }
        }
    }

    // Weekdays radio (32, 230, 14×14)
    Rectangle {
        x: 32
        y: 230
        width: 14
        height: 14
        radius: 7
        color: root.availabilityMode === 0
            ? Theme.accent.bg
            : (root.dk ? "#3d3d3d" : "#ebebeb")

        Rectangle {
            anchors.centerIn: parent
            width: 5
            height: 5
            radius: 2.5
            visible: root.availabilityMode === 0
            color: "#ffffff"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.availabilityMode = 0
                root.settingsEdited()
            }
        }
    }

    Text {
        x: 50
        y: 230
        text: qsTr("Weekdays")
        color: root.dk ? "#dfdfdf" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.letterSpacing: Theme.trackingFor(11)

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.availabilityMode = 0
                root.settingsEdited()
            }
        }
    }

    // Custom radio (32, 256, 14×14)
    Rectangle {
        x: 32
        y: 256
        width: 14
        height: 14
        radius: 7
        color: root.availabilityMode === 1
            ? Theme.accent.bg
            : (root.dk ? "#3d3d3d" : "#ebebeb")

        Rectangle {
            anchors.centerIn: parent
            width: 5
            height: 5
            radius: 2.5
            visible: root.availabilityMode === 1
            color: "#ffffff"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.availabilityMode = 1
                root.settingsEdited()
            }
        }
    }

    Text {
        x: 50.5
        y: 256
        text: qsTr("Custom")
        color: root.dk ? "#dfdfdf" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.letterSpacing: Theme.trackingFor(11)

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.availabilityMode = 1
                root.settingsEdited()
            }
        }
    }

    // Start time field (126.5, 226, 57.5×22)
    Rectangle {
        x: 126.5
        y: 226
        width: 57.5
        height: 22
        radius: 5
        color: root.dk ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#2e2c2c" : "#ebebeb"

        Rectangle {
            visible: root.dk
            anchors.fill: parent
            anchors.margins: 3
            radius: 2
            color: "#171717"
        }

        Text {
            anchors.right: parent.right
            anchors.rightMargin: 5
            anchors.verticalCenter: parent.verticalCenter
            text: root.startTime
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }
    }

    // Start time stepper (187, 227, 17×20)
    Canvas {
        id: startStepperCanvas
        x: 187
        y: 227
        width: 17
        height: 20
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var dk = root.dk
            ctx.fillStyle = dk ? "#363636" : "#efefef"
            ctx.beginPath()
            ctx.roundedRect(0, 0, width, height, 5, 5)
            ctx.fill()
            ctx.fillStyle = dk ? "#4a4848" : "#d3d3d3"
            ctx.fillRect(2, 9.5, width - 4, 1)
            ctx.strokeStyle = dk ? "#a4a3a3" : "#767676"
            ctx.lineWidth = 1.2
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(5.5, 6.8)
            ctx.lineTo(8.5, 3.8)
            ctx.lineTo(11.5, 6.8)
            ctx.moveTo(5.5, 13.2)
            ctx.lineTo(8.5, 16.2)
            ctx.lineTo(11.5, 13.2)
            ctx.stroke()
        }
    }

    Text {
        x: 208
        y: 230.5
        text: qsTr("to")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.letterSpacing: Theme.trackingFor(11)
    }

    // End time field (222, 226, 57.5×22)
    Rectangle {
        x: 222
        y: 226
        width: 57.5
        height: 22
        radius: 5
        color: root.dk ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#2e2c2c" : "#ebebeb"

        Rectangle {
            visible: root.dk
            anchors.fill: parent
            anchors.margins: 3
            radius: 2
            color: "#171717"
        }

        Text {
            anchors.right: parent.right
            anchors.rightMargin: 5
            anchors.verticalCenter: parent.verticalCenter
            text: root.endTime
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }
    }

    // End time stepper (282.5, 227, 17×20)
    Canvas {
        id: endStepperCanvas
        x: 282.5
        y: 227
        width: 17
        height: 20
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var dk = root.dk
            ctx.fillStyle = dk ? "#363636" : "#efefef"
            ctx.beginPath()
            ctx.roundedRect(0, 0, width, height, 5, 5)
            ctx.fill()
            ctx.fillStyle = dk ? "#4a4848" : "#d3d3d3"
            ctx.fillRect(2, 9.5, width - 4, 1)
            ctx.strokeStyle = dk ? "#a4a3a3" : "#767676"
            ctx.lineWidth = 1.2
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(5.5, 6.8)
            ctx.lineTo(8.5, 3.8)
            ctx.lineTo(11.5, 6.8)
            ctx.moveTo(5.5, 13.2)
            ctx.lineTo(8.5, 16.2)
            ctx.lineTo(11.5, 13.2)
            ctx.stroke()
        }
    }

    // Edit... button (127.5, 253, 72×20, r=5)
    Rectangle {
        x: 127.5
        y: 253
        width: 72
        height: 20
        radius: 5
        color: root.dk ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Edit...")
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.letterSpacing: Theme.trackingFor(11)
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.editAvailabilityClicked()
        }
    }
}
