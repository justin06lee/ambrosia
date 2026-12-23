import QtQuick
import Ambrosia

// Device Books sync tab table pane (macOS 27.3 DeviceSettingsBooksTabContent, 700x478).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string searchQuery: ""
    property string searchPlaceholder: root.matchNib ? "Search %@" : "Search Books"

    implicitWidth: 700
    implicitHeight: 478
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color placeholderInk: root.dark ? "#9e9e9e" : "#777777"
    readonly property color searchBg: root.dark ? "#171717" : "#ffffff"
    readonly property color searchBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color wellEven: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellOdd: root.dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"
    readonly property color headerTopLine: root.dark ? "#222222" : "#fbfbfb"
    readonly property color headerRule: root.dark ? "#383838" : "#e5e5e5"
    readonly property color colDiv: root.dark ? "#424242" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Pill search field (26pt tall, r=13)
    Rectangle {
        x: 19
        y: 14
        width: 662
        height: 26
        radius: 13
        color: root.searchBg
        border.width: 1
        border.color: root.searchBorder

        Canvas {
            x: 8
            y: 6
            width: 14
            height: 14
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#888888" : "#7f7f7f"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(6.0, 6.0, 4.2, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(9.1, 9.1)
                ctx.lineTo(12.3, 12.3)
                ctx.stroke()
            }
        }

        Text {
            visible: root.searchQuery.length === 0
            x: 25
            anchors.verticalCenter: parent.verticalCenter
            text: root.searchPlaceholder
            color: root.placeholderInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 25
            anchors.rightMargin: 12
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchQuery
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            onTextChanged: root.searchQuery = text
        }
    }

    // Bordered table with header and 19pt alternating rows
    Item {
        x: 20
        y: 54
        width: 660
        height: 404

        Rectangle {
            anchors.fill: parent
            color: root.wellEven
            border.width: 1
            border.color: root.wellBorder
        }

        // Top backdrop header (covers top border cleanly like macOS NSScrollPocket)
        Rectangle {
            x: 0
            y: 0
            width: 659
            height: 29
            color: root.wellEven

            Rectangle {
                x: 0
                y: 0
                width: parent.width
                height: 1
                color: root.headerTopLine
            }

            Rectangle {
                x: 0
                y: 28
                width: parent.width
                height: 1
                color: root.headerRule
            }

            Text {
                x: 20
                y: 7
                text: "Title"
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            Rectangle { x: 308; y: 7; width: 1; height: 15; color: root.colDiv }

            Text {
                x: 315
                y: 7
                text: "Author"
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            Rectangle { x: 511; y: 7; width: 1; height: 15; color: root.colDiv }

            Text {
                x: 518
                y: 7
                text: "Date"
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            Rectangle { x: 618; y: 7; width: 1; height: 15; color: root.colDiv }
        }

        // Alternating 19pt stripes inside clip area
        Item {
            x: 1
            y: 29
            width: 658
            height: 374
            clip: true

            Repeater {
                model: 20
                delegate: Rectangle {
                    x: 0
                    y: index * 19
                    width: 658
                    height: 19
                    color: (index % 2 === 1) ? root.wellOdd : root.wellEven
                }
            }
        }
    }
}
