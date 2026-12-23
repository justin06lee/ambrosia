import QtQuick
import Ambrosia

// Device Books sync settings pane (macOS 27.3 DeviceSettingsBooks, 700x430).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string deviceName: "%@"
    property bool syncBooks: true
    property int syncScope: -1 // -1: unselected (nib default), 0: all books, 1: selected books
    property int activeTab: 0

    implicitWidth: 700
    implicitHeight: 430
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color tabFill: root.dark ? "#2b2929" : "#f7f7f7"
    readonly property color tabBorder: root.dark ? "#454343" : "#ececec"
    readonly property color segBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color segActiveBg: root.dark ? "#242222" : "#ffffff"
    readonly property color segInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlOnBg: root.dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlOffBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component RadioRow: Item {
        property bool selected: false
        property string label: ""
        signal clicked()
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: parent.selected ? root.ctrlOnBg : root.ctrlOffBg

            Rectangle {
                visible: parent.parent.selected
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.checkInk
            }
        }

        Text {
            x: 22
            y: 0
            text: parent.label
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    // Sync books checkbox
    Item {
        x: 20
        y: 20
        width: 240
        height: 16

        Canvas {
            x: 0
            y: 0
            width: 16
            height: 16
            property bool cChecked: root.syncBooks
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
            text: "Sync books onto " + root.deviceName
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.syncBooks = !root.syncBooks
        }
    }

    Text {
        x: 0
        y: 56
        width: 140
        horizontalAlignment: Text.AlignRight
        text: "Sync:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    RadioRow {
        x: 150
        y: 56
        width: 160
        selected: root.syncScope === 0
        label: "All books"
        onClicked: root.syncScope = 0
    }

    RadioRow {
        x: 150
        y: 77
        width: 180
        selected: root.syncScope === 1
        label: "Selected books"
        onClicked: root.syncScope = 1
    }

    // NSTabView box
    Canvas {
        x: 20
        y: 123
        width: 660
        height: 287
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.beginPath()
            ctx.roundedRect(0.375, 0.375, width - 0.75, height - 0.75, 6, 6)
            ctx.fillStyle = root.tabFill
            ctx.fill()
            ctx.strokeStyle = root.tabBorder
            ctx.lineWidth = 0.75
            ctx.stroke()
        }
    }

    // NSTabViewSegmentedControl
    Item {
        id: segBar
        x: 287
        y: 111.5
        width: 126.5
        height: 24

        readonly property var segBounds: [
            { x: 2.5, w: 60.5, label: root.matchNib ? "" : "Books" },
            { x: 65.0, w: 59.0, label: "PDFs" }
        ]

        Rectangle {
            anchors.fill: parent
            radius: 6
            color: root.segBg
        }

        Rectangle {
            x: segBar.segBounds[root.activeTab].x
            y: 2
            width: segBar.segBounds[root.activeTab].w
            height: 20
            radius: 4.5
            color: root.segActiveBg
        }

        Repeater {
            model: segBar.segBounds.length
            delegate: Item {
                x: segBar.segBounds[index].x
                y: 0
                width: segBar.segBounds[index].w
                height: 24

                Text {
                    anchors.centerIn: parent
                    text: segBar.segBounds[index].label
                    color: root.segInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.activeTab = index
                }
            }
        }
    }
}
