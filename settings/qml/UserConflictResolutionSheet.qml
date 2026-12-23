import QtQuick
import Ambrosia 1.0

// macOS 27.3 Setup Assistant.app ConflictResolutionView.nib (562x308)
// Migration account conflict resolution sheet (Replace User vs Keep both accounts).
Item {
    id: root
    implicitWidth: 562
    implicitHeight: 308
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string titleText: "<DNL> A user account already exists"
    property int choice: 0 // 0 = Replace User, 1 = Keep both
    property string replaceLabel: "<DNL> Replace User"
    property bool keepCopy: true
    property string keepCopyText: "Keep a copy of the data by moving it to the Deleted Users folder located within the Users folder."
    property string keepBothLabel: "Keep both user accounts"
    property string transferHint: "<DNL> To transfer..."
    property string fullName: ""
    property string accountName: ""
    property string errorText: "<DNL>Problem with entered name"
    property string conflictProgressText: "<DNL>Conflict X of Y"
    property string cancelText: "Cancel"
    property string continueText: "Continue"

    signal cancelled()
    signal continued()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color radioOff: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOn: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color controlText: dark ? "#e3e3e3" : "#343434"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color errorColor: dark ? "#ff3b30" : "#ff2d20"
    readonly property color buttonFill: dark ? "#353333" : "#ebebeb"
    readonly property color buttonPressed: dark ? "#464444" : "#dcdcdc"
    readonly property color buttonText: dark ? "#e5e5e5" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia 64x64 sky-blue folder icon with shortcut badge
    Canvas {
        x: 20
        y: 20
        width: 64
        height: 64
        renderStrategy: Canvas.Cooperative
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.antialiasing = true

            var backGrad = ctx.createLinearGradient(0, 8, 0, 52)
            backGrad.addColorStop(0, "#4eb4f5")
            backGrad.addColorStop(1, "#359be2")
            ctx.fillStyle = backGrad
            ctx.beginPath()
            ctx.moveTo(6, 12)
            ctx.quadraticCurveTo(6, 8, 10, 8)
            ctx.lineTo(23, 8)
            ctx.quadraticCurveTo(26, 8, 28, 11)
            ctx.lineTo(30, 13)
            ctx.lineTo(54, 13)
            ctx.quadraticCurveTo(58, 13, 58, 17)
            ctx.lineTo(58, 50)
            ctx.quadraticCurveTo(58, 54, 54, 54)
            ctx.lineTo(10, 54)
            ctx.quadraticCurveTo(6, 54, 6, 50)
            ctx.closePath()
            ctx.fill()

            var frontGrad = ctx.createLinearGradient(0, 17, 0, 54)
            frontGrad.addColorStop(0, "#6dc8fb")
            frontGrad.addColorStop(0.55, "#59bbf7")
            frontGrad.addColorStop(1, "#44a8ee")
            ctx.fillStyle = frontGrad
            ctx.beginPath()
            ctx.moveTo(6, 21)
            ctx.quadraticCurveTo(6, 17, 10, 17)
            ctx.lineTo(54, 17)
            ctx.quadraticCurveTo(58, 17, 58, 21)
            ctx.lineTo(58, 50)
            ctx.quadraticCurveTo(58, 54, 54, 54)
            ctx.lineTo(10, 54)
            ctx.quadraticCurveTo(6, 54, 6, 50)
            ctx.closePath()
            ctx.fill()

            ctx.fillStyle = "#e7e7e7"
            ctx.beginPath()
            ctx.arc(13, 53, 8.5, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = "rgba(0,0,0,0.18)"
            ctx.lineWidth = 0.75
            ctx.stroke()

            ctx.fillStyle = "#161616"
            ctx.beginPath()
            ctx.moveTo(10.2, 56.5)
            ctx.quadraticCurveTo(10.2, 51.8, 14.0, 51.5)
            ctx.lineTo(14.0, 49.4)
            ctx.lineTo(17.5, 52.3)
            ctx.lineTo(14.0, 55.2)
            ctx.lineTo(14.0, 53.3)
            ctx.quadraticCurveTo(11.8, 53.4, 11.4, 56.5)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 102
        y: 20
        width: 442
        height: 16
        text: root.titleText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    // Replace User radio (104, 52, 16x16)
    Item {
        x: 104
        y: 52
        width: 240
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: root.choice === 0 ? root.radioOn : root.radioOff

            Rectangle {
                visible: root.choice === 0
                anchors.centerIn: parent
                width: 5.5
                height: 5.5
                radius: 2.75
                color: root.radioDot
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: root.replaceLabel
            color: root.controlText
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.choice = 0
        }
    }

    // Small Keep a copy checkbox (124, 76, 14x14)
    Rectangle {
        x: 124
        y: 76
        width: 14
        height: 14
        radius: 3.5
        color: root.keepCopy ? root.radioOn : root.radioOff

        Canvas {
            id: copyChk
            visible: root.keepCopy
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.radioDot
                ctx.lineWidth = 1.7
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.4, 7.2)
                ctx.lineTo(6.0, 9.9)
                ctx.lineTo(10.8, 4.2)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { copyChk.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.keepCopy = !root.keepCopy
        }
    }

    Text {
        x: 140
        y: 76
        width: 404
        height: 28
        text: root.keepCopyText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
    }

    // Keep both user accounts radio (104, 114, 16x16)
    Item {
        x: 104
        y: 114
        width: 240
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: root.choice === 1 ? root.radioOn : root.radioOff

            Rectangle {
                visible: root.choice === 1
                anchors.centerIn: parent
                width: 5.5
                height: 5.5
                radius: 2.75
                color: root.radioDot
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: root.keepBothLabel
            color: root.controlText
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.choice = 1
        }
    }

    Text {
        x: 122
        y: 138
        width: 422
        height: 14
        text: root.transferHint
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    // Borderless card (124, 158, 418x74, r=10)
    Rectangle {
        x: 124
        y: 158
        width: 418
        height: 74
        radius: 10
        color: root.cardBg

        Text {
            x: 16
            y: 10
            width: 98.5
            height: 16
            text: "Full name:"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 119.5
            y: 5
            width: 175
            height: 26
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: root.fullName
                color: root.textPrimary
                font.family: Theme.uiFont
                font.pixelSize: 13
                clip: true
                onTextChanged: root.fullName = text
            }
        }

        Text {
            x: 16
            y: 42
            width: 98.5
            height: 16
            text: "Account name: "
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 119.5
            y: 37
            width: 175
            height: 26
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: root.accountName
                color: root.textPrimary
                font.family: Theme.uiFont
                font.pixelSize: 13
                clip: true
                onTextChanged: root.accountName = text
            }
        }
    }

    Text {
        x: 122
        y: 240
        width: 422
        height: 16
        text: root.errorText
        color: root.errorColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18
        y: 269
        width: 160
        height: 14
        text: root.conflictProgressText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 373
        y: 264
        width: 78.5
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.cancelText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 463.5
        y: 264
        width: 78.5
        height: 24
        radius: 6
        color: contMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.continueText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: contMa
            anchors.fill: parent
            onClicked: root.continued()
        }
    }
}
