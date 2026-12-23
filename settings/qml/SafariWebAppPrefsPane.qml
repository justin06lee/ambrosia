// SafariWebAppPrefsPane.qml — macOS 27.3 Safari Web App General Preferences pane
// Nib: Safari.framework/WebAppGeneralPreferences.nib (774x250)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 774
    implicitHeight: 250
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string appName: ""
    property string appUrl: ""
    property bool showNavControls: true
    property bool showColorInTitleBar: true

    signal setToCurrentPageClicked()
    signal iconClicked()
    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color checkTextColor: dark ? "#e3e3e3" : "#343434"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color helpGlyph: dark ? "#e0e0e0" : "#242424"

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
                    function onDarkChanged() { parent.requestPaint() }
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

    // Application Name
    Text {
        x: 186.5; y: 20; width: 115
        horizontalAlignment: Text.AlignRight
        text: "Application Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    Canvas {
        id: nameField
        x: 304.5; y: 19; width: 282; height: 18
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldFill
            ctx.strokeStyle = root.fieldBorder
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, 281.0, 17.0, 5.5, 5.5)
            ctx.fill()
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { nameField.requestPaint() }
        }
        TextInput {
            x: 6; y: 1; width: 270; height: 16
            text: root.appName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            clip: true
            onTextChanged: root.appName = text
        }
    }

    // Application URL
    Text {
        x: 196.5; y: 49; width: 105
        horizontalAlignment: Text.AlignRight
        text: "Application URL:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    Canvas {
        id: urlField
        x: 304.5; y: 45; width: 282; height: 24
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldFill
            ctx.strokeStyle = root.fieldBorder
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, 281.0, 23.0, 6.0, 6.0)
            ctx.fill()
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { urlField.requestPaint() }
        }
        TextInput {
            x: 6; y: 4; width: 270; height: 16
            text: root.appUrl
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            clip: true
            onTextChanged: root.appUrl = text
        }
    }

    // Set to Current Page button
    Rectangle {
        x: 305.5; y: 78; width: 143.5; height: 24; radius: 6
        color: curMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Set to Current Page"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: curMa
            anchors.fill: parent
            onClicked: root.setToCurrentPageClicked()
        }
    }

    // Icon row + original Ambrosia 64x64 blue folder+shortcut emblem
    Text {
        x: 268; y: 137; width: 33.5
        horizontalAlignment: Text.AlignRight
        text: "Icon:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    Canvas {
        id: folderIcon
        x: 305.5; y: 113; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()

            // Back tab
            ctx.fillStyle = "#48b6f2"
            ctx.beginPath()
            ctx.roundedRect(3, 8, 22, 12, 4, 4)
            ctx.fill()
            ctx.beginPath()
            ctx.roundedRect(3, 12, 58, 42, 6, 6)
            ctx.fill()

            // Front body gradient
            var fg = ctx.createLinearGradient(0, 17, 0, 56)
            fg.addColorStop(0.0, "#6fd0ff")
            fg.addColorStop(1.0, "#43b4f0")
            ctx.fillStyle = fg
            ctx.beginPath()
            ctx.roundedRect(3, 17, 58, 39, 6, 6)
            ctx.fill()

            // Bottom-left white circular shortcut badge
            ctx.fillStyle = "#ececec"
            ctx.strokeStyle = "rgba(0,0,0,0.22)"
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.arc(10.5, 53.5, 8.2, 0, Math.PI * 2)
            ctx.fill()
            ctx.stroke()

            // Curved shortcut arrow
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
        MouseArea {
            anchors.fill: parent
            onClicked: root.iconClicked()
        }
    }

    // Appearance checkboxes
    Text {
        x: 220.5; y: 188; width: 81
        horizontalAlignment: Text.AlignRight
        text: "Appearance:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    CheckRow {
        x: 305.5; y: 188; width: 174
        label: "Show navigation controls"
        checked: root.showNavControls
        onToggled: root.showNavControls = !root.showNavControls
    }
    CheckRow {
        x: 305.5; y: 214; width: 153.5
        label: "Show color in title bar"
        checked: root.showColorInTitleBar
        onToggled: root.showColorInTitleBar = !root.showColorInTitleBar
    }

    // Bottom-right ? help button
    Rectangle {
        x: 730; y: 206; width: 24; height: 24; radius: 12
        color: helpMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.helpGlyph
        }
        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }
}
