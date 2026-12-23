// ComputerTimeExpiredSheet — Parental Controls time limit override sheet (macOS 27.3 FamilyControls.nib, 475×258 pt).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 475
    implicitHeight: 258
    width: 475
    height: 258
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property int timeIndex: 0
    property var timeChoices: ["15 minutes", "30 minutes", "1 hour", "2 hours", "4 hours", "Rest of the day"]

    signal cancelled()
    signal accepted(string additionalTime)

    readonly property color primaryInk: dark ? "#fafafa" : "#060606"
    readonly property color controlFill: dark ? "#353333" : "#ebebeb"
    readonly property color controlInk: dark ? "#e0e0e0" : "#242424"

    // Bold title
    Text {
        x: 90
        y: 22
        width: 366
        height: 16
        text: "Computer Time Expired"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
    }

    // 2-line body explanation
    Text {
        x: 90
        y: 50
        width: 366
        text: "To allow this user to log in, choose a time from the pop-up menu below and enter an administrator name and password."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
    }

    // Additional Time: [15 minutes]
    Text {
        x: 131
        y: 103.5
        width: 100
        height: 16
        text: "Additional Time:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 239
        y: 100
        width: 139
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.timeChoices[root.timeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
        }

        Canvas {
            id: timeChevron
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.5); ctx.lineTo(8, 4.5)
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.5); ctx.lineTo(8, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.timeIndex = (root.timeIndex + 1) % root.timeChoices.length
        }
    }

    // Cancel button
    Rectangle {
        x: 303
        y: 215
        width: 70
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button
    Rectangle {
        x: 385
        y: 215
        width: 70
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.timeChoices[root.timeIndex])
        }
    }
}
