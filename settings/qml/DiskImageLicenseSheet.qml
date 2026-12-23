import QtQuick
import Ambrosia

// macOS 27.3 DiskImages UI Agent.app SLAPane.nib (646x434):
// Disk image Software License Agreement (SLA) sheet with language popup, scrollable license well, Print/Save, Disagree, and Agree.
Item {
    id: root
    implicitWidth: 646
    implicitHeight: 434

    property bool dark: Theme.dark
    property bool matchNib: false

    property string selectedLanguage: matchNib ? "" : "English"
    property string licenseText: matchNib
        ? "License Agreement Text"
        : "Software License Agreement\n\nPlease read the following license agreement carefully before mounting this disk image."

    signal printClicked()
    signal saveClicked()
    signal disagreeClicked()
    signal agreeClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color scrollBorder: dark ? "#393939" : "#e5e5e5"
    readonly property color wellBg: dark ? "#292929" : "#f4f5f5"
    readonly property color scrollerBg: dark ? "#1e1e1e" : "#ffffff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Language NSPopUpButton (x=371, y=17, w=57.5, h=24)
    Rectangle {
        x: 371
        y: 17
        width: 57.5
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            visible: root.selectedLanguage.length > 0
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 26
            text: root.selectedLanguage
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 19
            y: 5
            width: 14
            height: 14
            property color ink: root.btnText
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 5.2); ctx.lineTo(7.0, 2.2); ctx.lineTo(10.0, 5.2)
                ctx.moveTo(4.0, 8.8); ctx.lineTo(7.0, 11.8); ctx.lineTo(10.0, 8.8)
                ctx.stroke()
            }
        }
    }

    // Bordered license ScrollView well (x=190, y=48, w=436, h=330)
    Rectangle {
        x: 190
        y: 48
        width: 436
        height: 330
        color: root.wellBg
        border.width: 1
        border.color: root.scrollBorder

        // Scroller track strip (x=418 inside, w=17, h=328)
        Rectangle {
            x: 418
            y: 1
            width: 17
            height: 328
            color: root.scrollerBg
        }

        Text {
            x: 6
            y: 2
            width: 406
            height: 324
            clip: true
            text: root.licenseText
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }

    // Print... button (x=191, y=394, w=84.5, h=24)
    Rectangle {
        x: 191
        y: 394
        width: 84.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: root.matchNib ? "do not loc" : "Print..."
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.printClicked()
        }
    }

    // Save... button (x=289.5, y=394, w=84.5, h=24)
    Rectangle {
        x: 289.5
        y: 394
        width: 84.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: root.matchNib ? "do not loc" : "Save..."
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.saveClicked()
        }
    }

    // Disagree button (x=441, y=391, w=84.5, h=24)
    Rectangle {
        x: 441
        y: 391
        width: 84.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: root.matchNib ? "do not loc" : "Disagree"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.disagreeClicked()
        }
    }

    // Agree button (x=541.5, y=391, w=84.5, h=24)
    Rectangle {
        x: 541.5
        y: 391
        width: 84.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: root.matchNib ? "do not loc" : "Agree"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.agreeClicked()
        }
    }
}
