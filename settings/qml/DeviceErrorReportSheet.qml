import QtQuick
import Ambrosia

// Device sync/restore error report sheet (macOS 27.3 DeviceErrorReportViewController, 526x368).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string messageText: "Message"
    property string explanationText: "Explanation"
    property string detailsLabel: "Label"
    property bool expanded: false

    signal saveRequested()
    signal cancelled()
    signal accepted()

    implicitWidth: 526
    implicitHeight: 368
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color wellBg: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"
    readonly property color cornerBg: root.dark ? "#2b2b2b" : "#fafafa"
    readonly property color chevronInk: root.dark ? "#808080" : "#bfbfbf"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 64x64 golden caution triangle emblem
    Canvas {
        x: 20
        y: 10
        width: 64
        height: 64
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.lineJoin = "round"
            ctx.lineCap = "round"

            // Outer light rim triangle
            ctx.beginPath()
            ctx.moveTo(32, 7.5)
            ctx.lineTo(58.5, 53.5)
            ctx.lineTo(5.5, 53.5)
            ctx.closePath()
            ctx.lineWidth = 7.5
            ctx.strokeStyle = "#f4f4f2"
            ctx.stroke()
            ctx.fillStyle = "#f4f4f2"
            ctx.fill()

            // Inner golden-amber gradient triangle
            var grad = ctx.createLinearGradient(0, 10, 0, 54)
            grad.addColorStop(0.0, "#ffd819")
            grad.addColorStop(1.0, "#f5b800")
            ctx.beginPath()
            ctx.moveTo(32, 11.5)
            ctx.lineTo(54.5, 50.5)
            ctx.lineTo(9.5, 50.5)
            ctx.closePath()
            ctx.lineWidth = 4.5
            ctx.strokeStyle = "#e8a800"
            ctx.stroke()
            ctx.fillStyle = grad
            ctx.fill()

            // Crisp white exclamation stem + dot
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.roundedRect(29.8, 22.5, 4.4, 17.0, 2.2, 2.2)
            ctx.fill()
            ctx.beginPath()
            ctx.arc(32, 44.8, 2.5, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    Text {
        x: 94
        y: 20
        text: root.messageText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Text {
        x: 94
        y: 45
        text: root.explanationText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Disclosure row
    Item {
        x: 20
        y: 84
        width: 140
        height: 16

        Canvas {
            x: 0
            y: 1.5
            width: 13
            height: 13
            property bool cExp: root.expanded
            property bool cDark: root.dark
            onCExpChanged: requestPaint()
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chevronInk
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (cExp) {
                    ctx.moveTo(3.0, 4.5)
                    ctx.lineTo(6.5, 8.5)
                    ctx.lineTo(10.0, 4.5)
                } else {
                    ctx.moveTo(4.5, 3.0)
                    ctx.lineTo(8.5, 6.5)
                    ctx.lineTo(4.5, 10.0)
                }
                ctx.stroke()
            }
        }

        Text {
            x: 17
            y: 0
            text: root.detailsLabel
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    // Bordered error table well (486x200)
    Rectangle {
        x: 20
        y: 104
        width: 486
        height: 200
        color: root.wellBg
        border.width: 1
        border.color: root.wellBorder

        // Scrollbar intersection corner square (x=489..504, y=287..302 in window coords)
        Rectangle {
            x: 469
            y: 183
            width: 15
            height: 15
            color: root.cornerBg

            Rectangle {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 0.5
                color: root.dark ? "#363636" : "#ededed"
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 0.5
                color: root.dark ? "#363636" : "#ededed"
            }
        }
    }

    // Bottom action buttons
    Rectangle {
        x: 20
        y: 324
        width: 53.5
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "Save"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.saveRequested()
        }
    }

    Rectangle {
        x: 334
        y: 324
        width: 80
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 426
        y: 324
        width: 80
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
