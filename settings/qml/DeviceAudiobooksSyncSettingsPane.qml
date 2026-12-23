import QtQuick
import Ambrosia

// Device Audiobooks sync settings pane (macOS 27.3 DeviceSettingsAudiobooks, 700x390).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string deviceName: "%@"
    property bool syncAudiobooks: true
    property int syncScope: -1 // -1: unselected (nib default), 0: all, 1: selected

    implicitWidth: 700
    implicitHeight: 390
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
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

    // Sync audiobooks checkbox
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
            property bool cChecked: root.syncAudiobooks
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
            text: "Sync audiobooks onto " + root.deviceName
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.syncAudiobooks = !root.syncAudiobooks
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
        width: 180
        selected: root.syncScope === 0
        label: "All audiobooks"
        onClicked: root.syncScope = 0
    }

    RadioRow {
        x: 150
        y: 77
        width: 200
        selected: root.syncScope === 1
        label: "Selected audiobooks"
        onClicked: root.syncScope = 1
    }

    // Embedded audiobooks tab-list slot
    Item {
        id: listSlot
        x: 0
        y: 113
        width: 680
        height: 277
    }
}
