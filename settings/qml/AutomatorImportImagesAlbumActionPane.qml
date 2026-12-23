// macOS 27.3 Golden Gate Automator Import Files into iPhoto action pane (Import Files into iPhoto.action/main.nib 426x69).
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 426
    implicitHeight: 69

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool matchNib: false

    property string destinationLabel: "Existing album"
    property string albumPlaceholder: "loading…"
    property bool deleteSourceImages: false

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color inkControl: root.dark ? "#e5e5e5" : "#222222"
    readonly property color popBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color tokFill: root.dark ? "#171717" : "#ffffff"
    readonly property color tokBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color tokFaintText: root.dark ? "#1b1b1b" : "#fcfcfc"
    readonly property color chkOnBg: root.dark ? "#424141" : "#dbdbdb"
    readonly property color chkOffBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: root.dark ? "#e3e2e2" : "#212121"
    readonly property color chevronInk: root.dark ? "#dedede" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Destination popup button (x=10, y=10, 144x20, r=5, 11pt)
    Rectangle {
        x: 10
        y: 10
        width: 144
        height: 20
        radius: 5
        color: root.popBg

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.destinationLabel
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inkControl
        }

        Canvas {
            id: chev1
            x: parent.width - 17
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevronInk
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 4.7)
                ctx.lineTo(5.0, 2.2)
                ctx.lineTo(7.6, 4.7)
                ctx.moveTo(2.4, 7.5)
                ctx.lineTo(5.0, 10.0)
                ctx.lineTo(7.6, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chev1.requestPaint() }
            }
        }
    }

    // Album token field over loading popup (AMTokenField x=166, y=10, 226x22 -> outer 1pt border 165,9 228x24, r=6)
    Rectangle {
        x: 165
        y: 9
        width: 228
        height: 24
        radius: 6
        color: root.tokFill
        border.width: 1
        border.color: root.tokBorder

        Text {
            x: 11
            y: 4
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: root.albumPlaceholder
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.tokFaintText
        }
    }

    // Delete the Source Images After Importing Them checkbox (x=14, y=43, 268.5x14, 11pt)
    Item {
        x: 14
        y: 43
        width: 280
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: root.deleteSourceImages ? root.chkOnBg : root.chkOffBg

            Canvas {
                id: delChk
                anchors.fill: parent
                visible: root.deleteSourceImages
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkMark
                    ctx.lineWidth = 1.55
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.3)
                    ctx.lineTo(6.0, 9.9)
                    ctx.lineTo(10.5, 4.1)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { delChk.requestPaint() }
                    function onDeleteSourceImagesChanged() { delChk.requestPaint() }
                }
            }
        }

        Text {
            x: 19
            y: 0
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Delete the Source Images After Importing Them"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inkControl
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.deleteSourceImages = !root.deleteSourceImages
        }
    }
}
