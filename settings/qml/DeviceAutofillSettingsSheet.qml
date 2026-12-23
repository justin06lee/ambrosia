// DeviceAutofillSettingsSheet.qml — macOS 27.3 Finder Device Autofill Settings sheet
// Nib: AMPDevices.framework/DeviceAutofillSettingsViewController.nib (402×244 pt)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 402
    implicitHeight: 244
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool replaceAll: true
    property bool chooseRandomly: true
    property bool higherRatedMoreOften: true
    property int reserveStep: 0
    property int maxStep: 10
    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color trackFill: dark ? "#393838" : "#e6e6e6"
    readonly property color tickFill: dark ? "#5a5959" : "#bdbdbd"

    component DeviceCheckbox: Item {
        id: cbItem
        property bool checked: true
        property string label: ""
        signal toggled()
        height: 16
        width: 260

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: cbItem.checked ? root.cbOnFill : root.cbOffFill

            Canvas {
                id: chkCanvas
                anchors.fill: parent
                visible: cbItem.checked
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
                    function onDarkChanged() { chkCanvas.requestPaint() }
                }
            }
        }

        Text {
            x: 23; y: 0; height: 16
            text: cbItem.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: cbItem.toggled()
        }
    }

    DeviceCheckbox {
        x: 70; y: 24
        label: "Replace all items when AutoFilling"
        checked: root.replaceAll
        onToggled: root.replaceAll = !root.replaceAll
    }

    DeviceCheckbox {
        x: 70; y: 50
        label: "Choose items randomly"
        checked: root.chooseRandomly
        onToggled: root.chooseRandomly = !root.chooseRandomly
    }

    DeviceCheckbox {
        x: 70; y: 76
        label: "Choose higher rated items more often"
        checked: root.higherRatedMoreOften
        onToggled: root.higherRatedMoreOften = !root.higherRatedMoreOften
    }

    Text {
        x: 69; y: 113; height: 16
        text: "Reserve space for disk use:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    // Track (x: 75..340, y: 143, h: 6)
    Rectangle {
        id: sliderTrack
        x: 75; y: 143; width: 265; height: 6; radius: 3
        color: root.trackFill
    }

    // 11 tick marks (steps 0..10), step 0 sits beneath thumb at value 0
    Repeater {
        model: 11
        Rectangle {
            required property int index
            x: Math.round((78.75 + index * 25.1) * 2) / 2 - 1
            y: 152
            width: 2; height: 2; radius: 1
            color: root.tickFill
            visible: index !== root.reserveStep
        }
    }

    // Slider thumb (20x16 pill)
    Rectangle {
        id: thumbShadow
        x: 69 + root.reserveStep * 25.1
        y: 138
        width: 20; height: 16; radius: 8
        color: "#ffffff"
    }

    MouseArea {
        x: 69; y: 134; width: 272; height: 26
        function updateStep(mx) {
            var s = Math.round((mx - 10) / 25.1)
            root.reserveStep = Math.max(0, Math.min(root.maxStep, s))
        }
        onPressed: function(mouse) { updateStep(mouse.x) }
        onPositionChanged: function(mouse) { if (pressed) updateStep(mouse.x) }
    }

    Text {
        x: 61; y: 164; height: 16
        text: (root.reserveStep * 500) + " MB"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    // Help (?) circle button
    Rectangle {
        x: 20; y: 200; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    // Cancel button
    Rectangle {
        x: 206; y: 200; width: 84; height: 24; radius: 6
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

    // OK button
    Rectangle {
        x: 298; y: 200; width: 84; height: 24; radius: 6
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
