import QtQuick
import Ambrosia

// Device Music sync settings pane (macOS 27.3 DeviceSettingsMusic, 700x532).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string deviceName: "%@"
    property bool syncMusic: true
    property int syncScope: -1 // -1: unselected (nib default), 0: entire library, 1: selected
    property bool includeVideos: true
    property bool includeLps: true
    property bool includeVoiceMemos: true
    property bool autoFillFreeSpace: true
    property int activeTab: 0

    implicitWidth: 700
    implicitHeight: 532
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

    component CheckRow: Item {
        property bool checked: true
        property string label: ""
        signal toggled()
        height: 16

        Canvas {
            id: chkCanvas
            x: 0
            y: 0
            width: 16
            height: 16
            property bool cChecked: parent.checked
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
            text: parent.label
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.toggled()
        }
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

    // Top sync toggle
    CheckRow {
        x: 20
        y: 20
        width: 240
        checked: root.syncMusic
        label: "Sync music onto " + root.deviceName
        onToggled: root.syncMusic = !root.syncMusic
    }

    // Sync scope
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
        width: 200
        selected: root.syncScope === 0
        label: "Entire music library"
        onClicked: root.syncScope = 0
    }

    RadioRow {
        x: 150
        y: 77
        width: 310
        selected: root.syncScope === 1
        label: "Selected artists, albums, genres, and playlists"
        onClicked: root.syncScope = 1
    }

    // Options
    Text {
        x: 0
        y: 113
        width: 140
        horizontalAlignment: Text.AlignRight
        text: "Options:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    CheckRow {
        x: 150
        y: 113
        width: 200
        checked: root.includeVideos
        label: "Include videos"
        onToggled: root.includeVideos = !root.includeVideos
    }

    CheckRow {
        x: 150
        y: 134
        width: 200
        checked: root.includeLps
        label: "Include iTunes LPs"
        onToggled: root.includeLps = !root.includeLps
    }

    CheckRow {
        x: 150
        y: 155
        width: 220
        checked: root.includeVoiceMemos
        label: "Include voice memos"
        onToggled: root.includeVoiceMemos = !root.includeVoiceMemos
    }

    CheckRow {
        x: 150
        y: 176
        width: 270
        checked: root.autoFillFreeSpace
        label: "Automatically fill free space with songs"
        onToggled: root.autoFillFreeSpace = !root.autoFillFreeSpace
    }

    // NSTabView box
    Canvas {
        id: tabBoxCanvas
        x: 20
        y: 222
        width: 660
        height: 290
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
        x: 203.5
        y: 210.5
        width: 293
        height: 24

        readonly property var segBounds: [
            { x: 2.5, w: 62.5, label: root.matchNib ? "" : "Artists" },
            { x: 65.0, w: 76.0, label: "Albums" },
            { x: 141.0, w: 74.0, label: "Genres" },
            { x: 215.0, w: 75.5, label: "Playlists" }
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
