// DeviceAdvancedSyncPane.qml — macOS 27.3 Finder Device Advanced Replace Information pane
// Nib: AMPDevices.framework/DeviceSettingsAdvanced.nib (700×100 pt)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 700
    implicitHeight: 100
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool replaceContacts: true
    property bool replaceCalendars: true

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color subInk: dark ? "#dad9d9" : "#515151"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"

    component SyncCheckbox: Item {
        id: syncCb
        property bool checked: true
        property string label: ""
        signal toggled()
        height: 16
        width: 200

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: syncCb.checked ? root.cbOnFill : root.cbOffFill

            Canvas {
                id: syncChkCanvas
                anchors.fill: parent
                visible: syncCb.checked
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
                    function onDarkChanged() { syncChkCanvas.requestPaint() }
                }
            }
        }

        Text {
            x: 23; y: 0; height: 16
            text: syncCb.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: syncCb.toggled()
        }
    }

    Text {
        x: 20; y: 11; width: 320; height: 16
        text: "Advanced: Replace information on this device"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20; y: 34; width: 580; height: 14
        text: "During the next sync only, the calendars on this iPhone will be replaced with calendars  from this Mac."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.subInk
        verticalAlignment: Text.AlignVCenter
    }

    SyncCheckbox {
        x: 150; y: 58
        label: "Replace Contacts"
        checked: root.replaceContacts
        onToggled: root.replaceContacts = !root.replaceContacts
    }

    SyncCheckbox {
        x: 150; y: 82
        label: "Replace Calendars"
        checked: root.replaceCalendars
        onToggled: root.replaceCalendars = !root.replaceCalendars
    }
}
