import QtQuick
import Ambrosia

// Account contacts section table pane (macOS 27.3 AOSUIAccountContactsTableViewController, 480x220).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string sectionTitle: root.matchNib ? "Table View Title" : "Account Contacts"
    property string detailText: root.matchNib ? "Table View Detail Text" : "Add people who can help recover or access your account."

    signal addRequested()
    signal quickAddRequested()

    implicitWidth: 480
    implicitHeight: 220
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color secondaryInk: root.dark ? "#d2d2d2" : "#404040"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color wellBg: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: root.dark ? "#3a3939" : "#e5e5e5"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 18
        text: root.sectionTitle
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Rectangle {
        x: 400.5
        y: 14
        width: 59.5
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "Add..."
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.addRequested()
        }
    }

    Text {
        x: 20
        y: 41
        width: 440
        text: root.detailText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    Rectangle {
        x: 20
        y: 60
        width: 440
        height: 114
        color: root.wellBg
        border.width: 1
        border.color: root.wellBorder
    }

    // Add (+) square-rounded button
    Rectangle {
        x: 20
        y: 179
        width: 24
        height: 24
        radius: 6
        color: root.ctrlBg

        Canvas {
            anchors.fill: parent
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(12, 7)
                ctx.lineTo(12, 17)
                ctx.moveTo(7, 12)
                ctx.lineTo(17, 12)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.quickAddRequested()
        }
    }

    Rectangle {
        x: 12
        y: 218.5
        width: 456
        height: 1
        color: root.ruleColor
    }
}
