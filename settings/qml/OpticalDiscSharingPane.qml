// OpticalDiscSharingPane.qml — macOS 27.3 Sharing Optical Disc Sharing service detail pane
// Nib: Sharing.appex/OpticalDiscSharing.nib (424x287)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 424
    implicitHeight: 287
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string statusTitle: "Optical Disc Sharing is On"
    property string statusSubtitle: matchNib ? "Multiline Label" : "Other computers on your local network can access optical discs inserted in this computer's drive."
    property bool askBeforeAllowing: false

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color checkTextColor: dark ? "#e3e3e3" : "#343434"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: dark ? "#e7e7e7" : "#2c2c2c"

    color: bgColor

    Text {
        x: 26; y: 0
        text: root.statusTitle
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Text {
        x: 6; y: 24; width: 414
        text: root.statusSubtitle
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        color: root.labelColor
    }

    Item {
        x: 8; y: 58; width: 331.5; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.askBeforeAllowing ? root.chkOnFill : root.chkOffFill
            Canvas {
                anchors.fill: parent
                visible: root.askBeforeAllowing
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.chkMark
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint() }
                }
            }
        }
        Text {
            x: 22; y: 0
            text: "Ask me before allowing others to use my DVD drive"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkTextColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.askBeforeAllowing = !root.askBeforeAllowing
        }
    }
}
