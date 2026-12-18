import QtQuick
import Ambrosia

// macOS 26 Directory Account Fields Pane — pixel-matched to CreateODAccountView-view-630x288 (630x288pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property int selectedOption: 1
    property string accountName: ""
    property string accountPassword: ""
    signal optionChanged(int option)
    signal nameReset()
    signal passwordReset()

    width: 630
    height: 288
    implicitWidth: 630
    implicitHeight: 288
    color: dark ? "#1e1e1e" : "#f6f6f6"

    // Top radio option
    Rectangle {
        x: 307
        y: 5
        width: 16
        height: 16
        radius: 8
        color: root.selectedOption === 0
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#343434" : "#dedede")

        Rectangle {
            visible: root.selectedOption === 0
            anchors.centerIn: parent
            width: 5
            height: 5
            radius: 2.5
            color: root.dark ? "#e1e1e1" : "#202020"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.selectedOption = 0; root.optionChanged(0) }
        }
    }

    // Name row
    Text {
        x: 23
        y: 45.5
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        x: 69
        y: 40
        width: 219
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.accountName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            selectByMouse: true
            clip: true
            onTextEdited: root.accountName = text
        }
    }

    Canvas {
        id: nameArrowCanvas
        x: 296.5
        y: 43.5
        width: 17
        height: 17
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.fillStyle = isDark ? "#9a9a9a" : "#7b7b7b"
            ctx.beginPath()
            ctx.arc(8.5, 8.5, 8.2, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = isDark ? "#1e1e1e" : "#f6f6f6"
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(12.2, 8.5)
            ctx.lineTo(5.0, 8.5)
            ctx.moveTo(8.2, 5.3)
            ctx.lineTo(4.8, 8.5)
            ctx.lineTo(8.2, 11.7)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.accountName = ""; root.nameReset() }
        }
    }

    // Password row
    Text {
        x: 0.5
        y: 77.5
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        x: 69
        y: 72
        width: 219
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.accountPassword
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            selectByMouse: true
            clip: true
            onTextEdited: root.accountPassword = text
        }
    }

    Canvas {
        id: pwArrowCanvas
        x: 296.5
        y: 75.5
        width: 17
        height: 17
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.fillStyle = isDark ? "#9a9a9a" : "#7b7b7b"
            ctx.beginPath()
            ctx.arc(8.5, 8.5, 8.2, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = isDark ? "#1e1e1e" : "#f6f6f6"
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(12.2, 8.5)
            ctx.lineTo(5.0, 8.5)
            ctx.moveTo(8.2, 5.3)
            ctx.lineTo(4.8, 8.5)
            ctx.lineTo(8.2, 11.7)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.accountPassword = ""; root.passwordReset() }
        }
    }

    // Bottom radio option
    Rectangle {
        x: 307
        y: 117
        width: 16
        height: 16
        radius: 8
        color: root.selectedOption === 1
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#343434" : "#dedede")

        Rectangle {
            visible: root.selectedOption === 1
            anchors.centerIn: parent
            width: 5
            height: 5
            radius: 2.5
            color: root.dark ? "#e1e1e1" : "#202020"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.selectedOption = 1; root.optionChanged(1) }
        }
    }
}
