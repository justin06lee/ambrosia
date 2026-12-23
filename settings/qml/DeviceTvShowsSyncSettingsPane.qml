import QtQuick
import Ambrosia

// Device TV Shows sync settings pane (macOS 27.3 DeviceSettingsTVShows, 700x452).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string deviceName: "%@"
    property bool syncTvShows: true
    property bool autoInclude: true
    property string episodeFilter: "all"
    property string showScope: "all shows"
    property int activeTab: 0

    implicitWidth: 700
    implicitHeight: 452
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlOnBg: root.dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlOffBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e3e2e2" : "#212121"
    readonly property color tabFill: root.dark ? "#2b2929" : "#f7f7f7"
    readonly property color tabBorder: root.dark ? "#454343" : "#ececec"
    readonly property color segActiveBg: root.dark ? "#242222" : "#ffffff"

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

    component PopupField: Rectangle {
        property string label: ""
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 14
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 5.3)
                ctx.lineTo(5.0, 2.5)
                ctx.lineTo(8.0, 5.3)
                ctx.moveTo(2.0, 8.7)
                ctx.lineTo(5.0, 11.5)
                ctx.lineTo(8.0, 8.7)
                ctx.stroke()
            }
        }
    }

    CheckRow {
        x: 20
        y: 20
        width: 240
        checked: root.syncTvShows
        label: "Sync TV shows onto " + root.deviceName
        onToggled: root.syncTvShows = !root.syncTvShows
    }

    CheckRow {
        x: 40
        y: 60
        width: 155
        checked: root.autoInclude
        label: "Automatically include"
        onToggled: root.autoInclude = !root.autoInclude
    }

    PopupField {
        x: 199.5
        y: 56
        width: 201.5
        label: root.episodeFilter
    }

    Text {
        x: 62
        y: 92
        text: "episodes of"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    PopupField {
        x: 140.5
        y: 88
        width: 141.5
        label: root.showScope
    }

    // NSTabView box
    Canvas {
        x: 20
        y: 142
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
        x: 266.5
        y: 130.5
        width: 167
        height: 24

        readonly property var segBounds: [
            { x: 2.5, w: 83.0, label: root.matchNib ? "" : "TV Shows" },
            { x: 87.5, w: 79.5, label: "Playlists" }
        ]

        Rectangle {
            anchors.fill: parent
            radius: 6
            color: root.ctrlBg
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
                    color: root.ctrlInk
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
