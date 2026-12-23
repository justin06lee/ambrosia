// macOS 27.3 Audio MIDI Setup Create Audio Tap sheet — pixel-matched to
// Audio MIDI Setup AudioTapStoryboard AddAudioTapID (400×441 pt) in Dark & Light at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 400
    implicitHeight: 441
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string tapName: ""
    property var includeModes: ["only these processes:", "all processes except:"]
    property int includeModeIndex: 0
    property var processes: []
    property int selectedProcess: -1
    property bool autoCreateAggregate: true

    signal cancelled()
    signal accepted()
    signal addProcessRequested()
    signal removeProcessRequested(int index)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color hdrTextColor: dark ? "#ffffff" : "#272727"
    readonly property color labelColor: dark ? "#dedddd" : "#272727"
    readonly property color placeholderColor: dark ? "#9e9e9e" : "#777777"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color popupFill: dark ? "#353333" : "#ebebeb"
    readonly property color popupText: dark ? "#e0e0e0" : "#242424"
    readonly property color chevColor: dark ? "#e0e0e0" : "#242424"
    readonly property color listBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color listBorder: dark ? "#393939" : "#e5e5e5"
    readonly property color headerRule: dark ? "#383838" : "#e5e5e5"
    readonly property color headerShadow: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color plusColor: dark ? "#e0e0e0" : "#242424"
    readonly property color minusDisColor: dark ? "#5a5959" : "#bdbdbd"
    readonly property color boxOff: dark ? "#393838" : "#e6e6e6"
    readonly property color boxOn: dark ? "#434141" : "#dbdbdb"
    readonly property color checkColor: dark ? "#e3e2e2" : "#212121"
    readonly property color btnEnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnDisFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color btnDisText: dark ? "#5a5959" : "#bdbdbd"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Title
    Text {
        x: 0
        y: 20
        width: parent.width
        height: 17
        text: "Create Audio Tap"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.textColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Name row
    Text {
        x: 39
        y: 55
        width: 44
        height: 16
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 85.5
        y: 50
        width: 277
        height: 26
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: root.tapName.length === 0
            x: 8
            y: 5
            width: parent.width - 16
            height: 16
            text: "Audio Tap Name"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            x: 8
            y: 5
            width: parent.width - 16
            height: 16
            text: root.tapName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textColor
            verticalAlignment: Text.AlignVCenter
            onTextEdited: root.tapName = text
        }
    }

    // Include audio from row
    Text {
        x: 39
        y: 90
        width: 112
        height: 16
        text: "Include audio from"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 156
        y: 86
        width: 180
        height: 24
        radius: 6
        color: root.popupFill

        Text {
            x: 12
            y: 4
            width: parent.width - 28
            height: 16
            text: root.includeModes[root.includeModeIndex] || "only these processes:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: incChev
            x: parent.width - 17
            y: 4
            width: 12
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevColor
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.0, 6.2); ctx.lineTo(6.0, 3.2); ctx.lineTo(9.0, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.0, 9.8); ctx.lineTo(6.0, 12.8); ctx.lineTo(9.0, 9.8); ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { incChev.requestPaint() } }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.includeModeIndex = (root.includeModeIndex + 1) % root.includeModes.length
        }
    }

    // Processes table (86.5,114 275x208)
    Rectangle {
        x: 86.5
        y: 114
        width: 275
        height: 208
        color: root.listBg
        border.width: 1
        border.color: root.listBorder

        Text {
            x: 11
            y: 7
            width: parent.width - 20
            height: 16
            text: "Processes"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.hdrTextColor
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.headerRule
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: root.headerShadow
        }
    }

    // + / - buttons under table (y=327.5..338.5)
    Item {
        x: 86.5
        y: 325
        width: 16
        height: 16
        Rectangle { x: 0; y: 7.5; width: 11; height: 1; color: root.plusColor }
        Rectangle { x: 5; y: 2.5; width: 1; height: 11; color: root.plusColor }
        MouseArea { anchors.fill: parent; onClicked: root.addProcessRequested() }
    }
    Item {
        x: 107.5
        y: 325
        width: 16
        height: 16
        Rectangle { x: 0; y: 7.5; width: 10.5; height: 1; color: root.selectedProcess >= 0 ? root.plusColor : root.minusDisColor }
        MouseArea {
            anchors.fill: parent
            enabled: root.selectedProcess >= 0
            onClicked: root.removeProcessRequested(root.selectedProcess)
        }
    }

    // Automatically create aggregate device checkbox (39,361)
    Item {
        x: 39
        y: 361
        width: 320
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.autoCreateAggregate ? root.boxOn : root.boxOff
            Canvas {
                id: aggChk
                anchors.fill: parent
                visible: root.autoCreateAggregate
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkColor
                    ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { aggChk.requestPaint() }
                    function onAutoCreateAggregateChanged() { aggChk.requestPaint() }
                }
            }
        }
        Text {
            x: 22; y: 0; width: 295; height: 16
            text: "Automatically create aggregate device"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: root.autoCreateAggregate = !root.autoCreateAggregate }
    }

    // Cancel & OK buttons (258..325.5, 337.5..380 at y=397 h=24)
    Rectangle {
        x: 258
        y: 397
        width: 67.5
        height: 24
        radius: 6
        color: root.btnEnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.popupText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 337.5
        y: 397
        width: 42.5
        height: 24
        radius: 6
        color: root.tapName.length > 0 ? root.btnEnFill : root.btnDisFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.tapName.length > 0 ? root.popupText : root.btnDisText
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.tapName.length > 0
            onClicked: root.accepted()
        }
    }
}
