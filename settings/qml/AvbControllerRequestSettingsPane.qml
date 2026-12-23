// macOS 27.3 AVB Controller Request Settings pane — pixel-matched to
// AVB Configuration.app/Main.storyboardc/AlertSettings (365x122) in Dark & Light at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 365
    implicitHeight: 122
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool raiseAboveOtherApps: false
    property bool ignoreAllRequests: false
    property bool ignoreUnsatisfiableRequests: false

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color headingColor: dark ? "#fafafa" : "#060606"
    readonly property color labelColor: dark ? "#dedddd" : "#272727"
    readonly property color boxOff: dark ? "#393838" : "#e6e6e6"
    readonly property color boxOn: dark ? "#434141" : "#dbdbdb"
    readonly property color checkColor: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 325
        height: 17
        text: "Controller Request Settings"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.headingColor
        verticalAlignment: Text.AlignVCenter
    }

    component CheckRow: Item {
        id: row
        property string label: ""
        property bool checked: false
        signal toggled()
        x: 20
        width: 325
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: row.checked ? root.boxOn : root.boxOff
            Canvas {
                id: mark
                anchors.fill: parent
                visible: row.checked
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkColor
                    ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { mark.requestPaint() }
                }
                Connections {
                    target: row
                    function onCheckedChanged() { mark.requestPaint() }
                }
            }
        }
        Text {
            x: 22; y: 0; width: 303; height: 16
            text: row.label
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: row.toggled() }
    }

    CheckRow {
        y: 42
        label: "Raise above other applications"
        checked: root.raiseAboveOtherApps
        onToggled: root.raiseAboveOtherApps = !root.raiseAboveOtherApps
    }
    CheckRow {
        y: 64
        label: "Ignore all requests"
        checked: root.ignoreAllRequests
        onToggled: root.ignoreAllRequests = !root.ignoreAllRequests
    }
    CheckRow {
        y: 86
        label: "Ignore unsatisfiable requests"
        checked: root.ignoreUnsatisfiableRequests
        onToggled: root.ignoreUnsatisfiableRequests = !root.ignoreUnsatisfiableRequests
    }
}
