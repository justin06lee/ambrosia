import QtQuick
import Ambrosia

// Cloud Drive apps & storage optimization pane (macOS 27.3 IACastleServicesViewTopLevel, 475x637).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool optimizeStorage: false
    property string statusLabel: root.matchNib ? "<DNL>" : "Storage"
    property string actionLabel: root.matchNib ? "<DNL>" : "Manage…"

    signal actionRequested()
    signal helpRequested()

    implicitWidth: 475
    implicitHeight: 637
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlOnBg: root.dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlOffBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e3e2e2" : "#212121"
    readonly property color wellEven: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellOdd: root.dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 21
        y: 20
        text: "Apps on this Mac using iCloud:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }

    // Bordered alternating 17pt striped app table (435x406)
    Item {
        x: 20
        y: 46
        width: 435
        height: 406

        Rectangle {
            anchors.fill: parent
            color: root.wellEven
            border.width: 1
            border.color: root.wellBorder
        }

        Item {
            x: 1
            y: 1
            width: 433
            height: 404
            clip: true

            Repeater {
                model: 24
                delegate: Rectangle {
                    x: 0
                    y: index * 17
                    width: 433
                    height: 17
                    color: (index % 2 === 1) ? root.wellOdd : root.wellEven
                }
            }
        }
    }

    // Optimize Mac Storage checkbox
    Item {
        x: 30
        y: 467
        width: 200
        height: 16

        Canvas {
            x: 0
            y: 0
            width: 16
            height: 16
            property bool cChecked: root.optimizeStorage
            property bool cDark: root.dark
            onCCheckedChanged: requestPaint()
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.beginPath()
                ctx.roundedRect(0, 0, 16, 16, 4, 4)
                ctx.fillStyle = cChecked ? root.ctrlOnBg : root.ctrlOffBg
                ctx.fill()
                if (cChecked) {
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 8.2)
                    ctx.lineTo(6.8, 11.1)
                    ctx.lineTo(11.8, 5.0)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            text: "Optimize Mac Storage"
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.optimizeStorage = !root.optimizeStorage
        }
    }

    Text {
        x: 43
        y: 490
        width: root.matchNib ? 432 : 412
        text: root.matchNib
              ? "The full contents of iCloud Drive will be stored on this Mac if you have enough\nspace. Older Documents will be stored only in iCloud when space is needed."
              : "The full contents of iCloud Drive will be stored on this Mac if you have enough space. Older Documents will be stored only in iCloud when space is needed."
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
    }

    Text {
        x: 20
        y: 534
        text: root.statusLabel
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 388.5
        y: 557
        width: 66.5
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: root.actionLabel
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.actionRequested()
        }
    }

    // Circular Help button
    Rectangle {
        x: 431
        y: 593
        width: 24
        height: 24
        radius: 12
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }
}
