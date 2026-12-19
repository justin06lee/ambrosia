import QtQuick
import Ambrosia

// macOS 26 Calendar — Accounts > Account Information tab (341×308)
Rectangle {
    id: root

    property bool dk: Theme.dark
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
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#dfdfdf" : "#262626"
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
        color: root.dk ? "#dfdfdf" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering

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
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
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
            color: root.dk ? "#adadad" : "#898989"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        TextInput {
            id: calDescInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.descriptionText
            color: root.dk ? "#dfdfdf" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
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
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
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
            color: root.dk ? "#adadad" : "#898989"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        TextInput {
            id: calUserInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.userName
            color: root.dk ? "#dfdfdf" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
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
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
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
            text: root.password
            color: root.dk ? "#dfdfdf" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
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
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Text {
        x: 128
        y: 118.5
        text: root.fullName
        color: root.dk ? "#dfdfdf" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    // Row 4: Refresh Calendars popup
    Text {
        x: 0
        y: 145.5
        width: 118.5
        horizontalAlignment: Text.AlignRight
        text: qsTr("Refresh Calendars:")
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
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
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        Canvas {
            id: refreshChevronCanvas
            x: parent.width - 18
            y: 3
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#dfdfdf" : "#262626"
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
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Text {
        x: 128.5
        y: 204.5
        visible: root.fetchingAvailability
        text: qsTr("Fetching availability...")
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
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
            ctx.clearRect(0, 0, width, height)
            var cx = 8
            var cy = 8
            ctx.lineCap = "round"
            ctx.lineWidth = 1.5
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI * 2) / 8 - Math.PI / 2
                var alpha = 0.2 + 0.55 * (i / 7)
                ctx.strokeStyle = root.dk
                    ? ("rgba(255,255,255," + (alpha * 0.5).toFixed(2) + ")")
                    : ("rgba(0,0,0," + (alpha * 0.4).toFixed(2) + ")")
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 3.3, cy + Math.sin(a) * 3.3)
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
            ? (root.dk ? "#0a84ff" : "#007aff")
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
        renderType: Text.QtRendering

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
            ? (root.dk ? "#0a84ff" : "#007aff")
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
        renderType: Text.QtRendering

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
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#2d2d2d" : "#efefef"

        Text {
            anchors.right: parent.right
            anchors.rightMargin: 5
            anchors.verticalCenter: parent.verticalCenter
            text: root.startTime
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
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
            ctx.clearRect(0, 0, width, height)
            var dk = root.dk
            ctx.fillStyle = dk ? "#363636" : "#efefef"
            ctx.beginPath()
            ctx.roundedRect(0, 0, width, height, 5, 5)
            ctx.fill()
            ctx.fillStyle = dk ? "#515151" : "#dddddd"
            ctx.fillRect(2, 9.5, width - 4, 1)
            ctx.strokeStyle = dk ? "#bdbdbd" : "#686868"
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
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    // End time field (222, 226, 57.5×22)
    Rectangle {
        x: 222
        y: 226
        width: 57.5
        height: 22
        radius: 5
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#2d2d2d" : "#efefef"

        Text {
            anchors.right: parent.right
            anchors.rightMargin: 5
            anchors.verticalCenter: parent.verticalCenter
            text: root.endTime
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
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
            ctx.clearRect(0, 0, width, height)
            var dk = root.dk
            ctx.fillStyle = dk ? "#363636" : "#efefef"
            ctx.beginPath()
            ctx.roundedRect(0, 0, width, height, 5, 5)
            ctx.fill()
            ctx.fillStyle = dk ? "#515151" : "#dddddd"
            ctx.fillRect(2, 9.5, width - 4, 1)
            ctx.strokeStyle = dk ? "#bdbdbd" : "#686868"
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
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.editAvailabilityClicked()
        }
    }
}
