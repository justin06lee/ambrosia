// SafariImportConflictsSheet.qml — macOS 27.3 Safari Browser Data Import Conflicts panel
// Nib: Safari.framework/BrowserDataImportConflictsPanel.nib (480x467)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 467
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string title: "Some Data Could Not Be Imported"
    property string detail: "Review the items below that were not imported into Safari."
    property string passwordsDetail: "Some passwords already exist or use an unsupported format."
    property string extensionsDetail: "Some extensions are not available for Safari."

    signal openPasswordsClicked()
    signal helpClicked()
    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color helpGlyph: dark ? "#e0e0e0" : "#242424"
    readonly property color accentBlue: dark ? "#0a84ff" : "#007aff"

    color: bgColor

    Text {
        x: 20; y: 47; width: 440
        horizontalAlignment: Text.AlignHCenter
        text: root.matchNib ? "Import Title (do not localize)" : root.title
        font.family: Theme.uiFont
        font.pixelSize: 26
        color: root.labelColor
    }

    Text {
        x: 20; y: 98; width: 440
        horizontalAlignment: Text.AlignHCenter
        text: root.matchNib ? "Informative text (do not localize)" : root.detail
        font.family: Theme.uiFont
        font.pixelSize: 15
        color: root.labelColor
    }

    Text {
        x: 60; y: 141; width: 360
        text: "Not Imported"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
    }

    // Passwords conflict section — original Ambrosia key outline icon
    Canvas {
        id: keyIcon
        x: 62; y: 174.5; width: 15; height: 24
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.accentBlue
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            // Key bow
            ctx.beginPath()
            ctx.arc(7.5, 6.2, 4.4, 0, Math.PI * 2)
            ctx.stroke()
            // Key pin hole
            ctx.beginPath()
            ctx.arc(7.5, 5.2, 1.1, 0, Math.PI * 2)
            ctx.stroke()
            // Key shaft & teeth
            ctx.beginPath()
            ctx.moveTo(6.3, 10.6)
            ctx.lineTo(6.3, 20.4)
            ctx.lineTo(8.3, 21.8)
            ctx.lineTo(9.8, 20.0)
            ctx.lineTo(8.5, 18.6)
            ctx.lineTo(9.8, 17.2)
            ctx.lineTo(8.5, 15.8)
            ctx.lineTo(8.8, 10.6)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { keyIcon.requestPaint() }
        }
    }

    Text {
        x: 87; y: 179; width: 333
        text: "Passwords"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Text {
        x: 87; y: 197; width: 333
        wrapMode: Text.WordWrap
        text: root.matchNib
              ? "Number of passwords that could not be imported text. (do not localize)"
              : root.passwordsDetail
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
    }

    Rectangle {
        x: 87; y: 231; width: 125.5; height: 24; radius: 6
        color: pwMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Open Passwords"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: pwMa
            anchors.fill: parent
            onClicked: root.openPasswordsClicked()
        }
    }

    // Extensions conflict section — original Ambrosia puzzle-piece outline icon
    Canvas {
        id: puzzleIcon
        x: 61; y: 284; width: 19; height: 17
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.accentBlue
            ctx.lineWidth = 1.35
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(2.5, 3.0)
            ctx.lineTo(13.5, 3.0)
            ctx.lineTo(13.5, 6.2)
            ctx.arc(15.2, 8.4, 2.2, -Math.PI * 0.65, Math.PI * 0.65, false)
            ctx.lineTo(13.5, 13.8)
            ctx.lineTo(2.5, 13.8)
            ctx.lineTo(2.5, 10.6)
            ctx.arc(4.2, 8.4, 2.0, Math.PI * 0.65, -Math.PI * 0.65, true)
            ctx.closePath()
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { puzzleIcon.requestPaint() }
        }
    }

    Text {
        x: 87; y: 285; width: 333
        text: "Extensions"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Text {
        x: 87; y: 303; width: 333
        wrapMode: Text.WordWrap
        text: root.matchNib
              ? "Number of extensions that could not be imported text. (do not localize)"
              : root.extensionsDetail
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
    }

    // Recessed extensions list container
    Rectangle {
        x: 60; y: 341; width: 360; height: 20
        color: root.wellFill
    }

    // Footer divider
    Rectangle {
        x: 0; y: 397.5; width: parent.width; height: 1
        color: root.ruleColor
    }

    // Bottom-left circular ? help button
    Rectangle {
        x: 20; y: 421; width: 24; height: 24; radius: 12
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

    // Bottom-right Done large capsule pill
    Rectangle {
        x: 400; y: 419; width: 60; height: 28; radius: 14
        color: doneMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: doneMa
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
