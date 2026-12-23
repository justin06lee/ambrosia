// DeviceAccessibilityOptionsSheet.qml — macOS 27.3 Finder Device Configure Accessibility sheet
// Nib: AMPDevices.framework/DeviceConfigureAccessibilityViewController.nib (376×252 pt)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 376
    implicitHeight: 252
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool useVoiceOver: false
    property bool useZoom: false
    property bool smartInvert: false
    property bool speakAutoText: false
    property bool useMonoAudio: false
    property bool showClosedCaptions: false
    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"

    component AccessCheckbox: Item {
        id: accCb
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        width: 260

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: accCb.checked ? root.cbOnFill : root.cbOffFill

            Canvas {
                id: accChkCanvas
                anchors.fill: parent
                visible: accCb.checked
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.85
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.4)
                    ctx.lineTo(12.0, 4.6)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { accChkCanvas.requestPaint() }
                }
            }
        }

        Text {
            x: 23; y: 0; height: 16
            text: accCb.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: accCb.toggled()
        }
    }

    Text {
        x: 16; y: 20; width: 57; height: 16
        text: "Seeing:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    AccessCheckbox {
        x: 86; y: 20
        label: "Use VoiceOver"
        checked: root.useVoiceOver
        onToggled: root.useVoiceOver = !root.useVoiceOver
    }
    AccessCheckbox {
        x: 86; y: 47
        label: "Zoom"
        checked: root.useZoom
        onToggled: root.useZoom = !root.useZoom
    }
    AccessCheckbox {
        x: 86; y: 74
        label: "Smart Invert"
        checked: root.smartInvert
        onToggled: root.smartInvert = !root.smartInvert
    }
    AccessCheckbox {
        x: 86; y: 101
        label: "Speak Auto-text"
        checked: root.speakAutoText
        onToggled: root.speakAutoText = !root.speakAutoText
    }

    Text {
        x: 16; y: 139; width: 61; height: 16
        text: "Hearing:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    AccessCheckbox {
        x: 86; y: 139
        label: "Use mono audio"
        checked: root.useMonoAudio
        onToggled: root.useMonoAudio = !root.useMonoAudio
    }
    AccessCheckbox {
        x: 86; y: 170
        label: "Show closed captions when available"
        checked: root.showClosedCaptions
        onToggled: root.showClosedCaptions = !root.showClosedCaptions
    }

    Rectangle {
        x: 204; y: 208; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 286; y: 208; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}
