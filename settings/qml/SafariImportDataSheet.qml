// SafariImportDataSheet.qml — macOS 27.3 Safari Browser Data Import panel
// Nib: Safari.framework/BrowserDataImportPanel.nib (372x179)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 372
    implicitHeight: 179
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property bool importBookmarks: true
    property bool importHistory: true
    property bool importPasswords: true
    property bool busy: false
    property string heading: "Select the items to import:"

    signal cancelClicked()
    signal importClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color checkTextColor: dark ? "#e3e3e3" : "#343434"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"

    color: bgColor

    component CheckRow: Item {
        id: cr
        property string label: ""
        property bool checked: true
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: cr.checked ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: markCanvas
                anchors.fill: parent
                visible: cr.checked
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
                    function onDarkChanged() { markCanvas.requestPaint() }
                }
            }
        }
        Text {
            x: 22; y: 0
            text: cr.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkTextColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: cr.toggled()
        }
    }

    // Original Ambrosia 64x64 blue folder + shortcut emblem
    Canvas {
        id: folderIcon
        x: 20; y: 20; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()

            ctx.fillStyle = "#48b6f2"
            ctx.beginPath()
            ctx.roundedRect(3, 8, 22, 12, 4, 4)
            ctx.fill()
            ctx.beginPath()
            ctx.roundedRect(3, 12, 58, 42, 6, 6)
            ctx.fill()

            var fg = ctx.createLinearGradient(0, 17, 0, 56)
            fg.addColorStop(0.0, "#6fd0ff")
            fg.addColorStop(1.0, "#43b4f0")
            ctx.fillStyle = fg
            ctx.beginPath()
            ctx.roundedRect(3, 17, 58, 39, 6, 6)
            ctx.fill()

            ctx.fillStyle = "#ececec"
            ctx.strokeStyle = "rgba(0,0,0,0.22)"
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.arc(10.5, 53.5, 8.2, 0, Math.PI * 2)
            ctx.fill()
            ctx.stroke()

            ctx.fillStyle = "#1c1c1c"
            ctx.beginPath()
            ctx.moveTo(7.8, 57.5)
            ctx.quadraticCurveTo(7.4, 52.0, 11.4, 51.6)
            ctx.lineTo(11.4, 49.4)
            ctx.lineTo(15.2, 52.4)
            ctx.lineTo(11.4, 55.4)
            ctx.lineTo(11.4, 53.4)
            ctx.quadraticCurveTo(9.4, 53.7, 9.2, 57.5)
            ctx.closePath()
            ctx.fill()
        }
        Connections {
            target: root
            function onDarkChanged() { folderIcon.requestPaint() }
        }
    }

    Text {
        x: 92; y: 19; width: 260
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
    }

    CheckRow {
        x: 92; y: 43; width: 140
        label: "Bookmarks"
        checked: root.importBookmarks
        onToggled: root.importBookmarks = !root.importBookmarks
    }
    CheckRow {
        x: 92; y: 65; width: 140
        label: "History"
        checked: root.importHistory
        onToggled: root.importHistory = !root.importHistory
    }
    CheckRow {
        x: 92; y: 87; width: 140
        label: "Passwords"
        checked: root.importPasswords
        onToggled: root.importPasswords = !root.importPasswords
    }

    Rectangle {
        x: 206; y: 135; width: 66; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 284; y: 135; width: 68; height: 24; radius: 6
        color: importMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Import"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: importMa
            anchors.fill: parent
            onClicked: root.importClicked()
        }
    }
}
