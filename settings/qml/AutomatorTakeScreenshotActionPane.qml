import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string captureType: "Interactive"
    property bool mainMonitorOnly: false
    property bool timedEnabled: false
    property string delaySeconds: "10"
    property string saveLocation: ""

    implicitWidth: 348
    implicitHeight: 111
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component PopupBtn: Rectangle {
        property string label: ""
        height: 20
        radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: parent.label
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
            elide: Text.ElideRight
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 8; height: 12
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(1.5, 4.4); ctx.lineTo(4.0, 2.0); ctx.lineTo(6.5, 4.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(1.5, 7.6); ctx.lineTo(4.0, 10.0); ctx.lineTo(6.5, 7.6); ctx.stroke()
            }
        }
    }

    component CheckBoxRow: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked ? root.checkOn : root.checkOff
            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color ink: root.checkTick
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(5.8, 9.8); ctx.lineTo(10.4, 4.3); ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 0; width: parent.width - 18; height: 14
            verticalAlignment: Text.AlignVCenter
            text: parent.label
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.toggled()
        }
    }

    Text {
        x: 8; y: 13; width: 48.5; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Type:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    PopupBtn {
        x: 62.5; y: 10; width: 151
        label: root.captureType
    }

    Text {
        x: 8; y: 39; width: 48.5; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Options:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    CheckBoxRow {
        x: 63.5; y: 39; width: 140
        checked: root.mainMonitorOnly
        label: "Main Monitor Only"
        onToggled: root.mainMonitorOnly = !root.mainMonitorOnly
    }

    CheckBoxRow {
        x: 63.5; y: 61; width: 60
        checked: root.timedEnabled
        label: "Timed:"
        onToggled: root.timedEnabled = !root.timedEnabled
    }

    Rectangle {
        x: 124.5; y: 56; width: 36; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 5; anchors.rightMargin: 5
                verticalAlignment: Text.AlignVCenter
                text: root.delaySeconds
                onTextEdited: root.delaySeconds = text
                color: root.btnText
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.NativeRendering
                clip: true
            }
        }
    }

    Text {
        x: 164.5; y: 61; width: 90; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "second delay"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    Text {
        x: 8; y: 84; width: 48.5; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Save To:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    PopupBtn {
        x: 62.5; y: 81; width: 151
        label: root.saveLocation
    }
}
