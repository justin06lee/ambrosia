import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 293
    implicitHeight: 172
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool echoCharacters: true
    property bool echoWords: true
    property bool echoSelectionChanges: true
    property bool echoModifierKeys: true
    signal cancelled()
    signal accepted()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    component CheckRow: Item {
        id: rowItem
        property bool checked: true
        property string label: ""
        signal toggled(bool value)

        width: 253
        height: 16

        Connections {
            target: root
            function onDarkChanged() { tickCanvas.requestPaint() }
        }
        onCheckedChanged: tickCanvas.requestPaint()

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: rowItem.checked
                   ? (root.dark ? "#434141" : "#dbdbdb")
                   : (root.dark ? "#393838" : "#e6e6e6")

            Canvas {
                id: tickCanvas
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    if (!rowItem.checked) return
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.9
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.5)
                    ctx.lineTo(6.8, 11.4)
                    ctx.lineTo(12.0, 4.4)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: rowItem.label
            color: root.dark ? "#dedddd" : "#272727"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                rowItem.checked = !rowItem.checked
                rowItem.toggled(rowItem.checked)
            }
        }
    }

    CheckRow {
        x: 20
        y: 20
        label: "Echo characters"
        checked: root.echoCharacters
        onToggled: function(v) { root.echoCharacters = v }
    }

    CheckRow {
        x: 20
        y: 44
        label: "Echo words"
        checked: root.echoWords
        onToggled: function(v) { root.echoWords = v }
    }

    CheckRow {
        x: 20
        y: 68
        label: "Echo selection changes"
        checked: root.echoSelectionChanges
        onToggled: function(v) { root.echoSelectionChanges = v }
    }

    CheckRow {
        x: 20
        y: 92
        label: "Echo modifier keys"
        checked: root.echoModifierKeys
        onToggled: function(v) { root.echoModifierKeys = v }
    }

    Rectangle {
        x: 129
        y: 128
        width: 66
        height: 24
        radius: 6
        color: cancelArea.pressed
               ? (root.dark ? "#4c4b4b" : "#dedede")
               : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelArea
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 207
        y: 128
        width: 66
        height: 24
        radius: 6
        color: okArea.pressed
               ? (root.dark ? "#4c4b4b" : "#dedede")
               : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okArea
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
