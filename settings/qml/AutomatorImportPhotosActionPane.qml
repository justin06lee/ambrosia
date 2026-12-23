// macOS 27.3 Golden Gate Automator Import Files into Photos action pane (Import Files into Photos.action/main.nib 506x78).
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 506
    implicitHeight: 78

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool matchNib: false

    property string modeLabel: "Import without adding to album"
    property string albumLabel: "Item 1"
    property bool skipDuplicates: true

    signal updateRequested()

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color inkControl: root.dark ? "#e5e5e5" : "#222222"
    readonly property color popBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: root.dark ? "#464444" : "#dadada"
    readonly property color tokFill: root.dark ? "#171717" : "#ffffff"
    readonly property color tokBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color chkOnBg: root.dark ? "#424141" : "#dbdbdb"
    readonly property color chkOffBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: root.dark ? "#e3e2e2" : "#212121"
    readonly property color chevronInk: root.dark ? "#dedede" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Mode popup button (x=10, y=10, 212.5x20, r=5, 11pt)
    Rectangle {
        x: 10
        y: 10
        width: 212.5
        height: 20
        radius: 5
        color: root.popBg

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.modeLabel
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

    // Album TokenField border (outer 1pt around 234.5,9 194x22 -> 233.5,8 196x24, r=6) + inner popup
    Rectangle {
        x: 233.5
        y: 8
        width: 196
        height: 24
        radius: 6
        color: root.tokFill
        border.width: 1
        border.color: root.tokBorder

        Rectangle {
            x: 1
            y: 2
            width: 194
            height: 20
            radius: 5
            color: root.dark ? "#292929" : "#ebebeb"

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: root.albumLabel
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.inkControl
            }

            Canvas {
                id: chev2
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
                    function onDarkChanged() { chev2.requestPaint() }
                }
            }
        }
    }

    // Update button (x=436.5, y=10, 58.5x20, r=5, 11pt)
    Rectangle {
        x: 436.5
        y: 10
        width: 58.5
        height: 20
        radius: 5
        color: updMa.pressed ? root.btnPress : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Update"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inkControl
        }

        MouseArea {
            id: updMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.updateRequested()
        }
    }

    // Skip checking for duplicates small checkbox (x=10, y=38, 14x14, r=3.5, 11pt)
    Item {
        x: 10
        y: 38
        width: 175
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: root.skipDuplicates ? root.chkOnBg : root.chkOffBg

            Canvas {
                id: dupChk
                anchors.fill: parent
                visible: root.skipDuplicates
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
                    function onDarkChanged() { dupChk.requestPaint() }
                    function onSkipDuplicatesChanged() { dupChk.requestPaint() }
                }
            }
        }

        Text {
            x: 19
            y: 0
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Skip checking for duplicates"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inkControl
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.skipDuplicates = !root.skipDuplicates
        }
    }
}
