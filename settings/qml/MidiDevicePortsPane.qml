import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Audio MIDI Setup — MIDI Device Inspector > Ports tab (545×255)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var ports: []
    property int selectedIndex: -1
    property int midiInCount: 0
    property int midiOutCount: 0
    property bool hasConnectorValue: false
    property string portName: ""

    signal portAdded()
    signal portRemoved(int index)
    signal portSelected(int index)
    signal midiInEdited(int count)
    signal midiOutEdited(int count)

    implicitWidth: 545
    implicitHeight: 266
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#ffffff"

    onDarkChanged: {
        inStepperCanvas.requestPaint()
        outStepperCanvas.requestPaint()
        plusCanvas.requestPaint()
        minusCanvas.requestPaint()
    }

    // Left Ports table (25, 31, 254×151)
    Rectangle {
        id: tableBox
        x: 25
        y: 31
        width: 254
        height: 151
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"

        // Table header (height 28 inside border)
        Item {
            id: headerBar
            x: 1
            y: 1
            width: parent.width - 2
            height: 27

            Text {
                x: 10
                y: 8
                text: qsTr("Ports")
                color: root.dk ? "#ffffff" : "#353535"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            // Column divider inside header (global x=237 -> local x=211)
            Rectangle {
                x: 211
                y: 6
                width: 1
                height: 16
                radius: 0.5
                color: root.dark ? "#424242" : "#e5e5e5"
            }
        }

        // Header bottom rule (global y=48..49)
        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.dark ? "#383838" : "#e5e5e5"
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: root.dark ? "#2e2e2e" : "#e5e5e5"
        }

        // Ports list body
        ListView {
            id: portsList
            x: 1
            y: 29
            width: parent.width - 2
            height: parent.height - 30
            clip: true
            model: root.ports
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: portsList.width
                height: 20
                color: index === root.selectedIndex
                    ? Theme.accent.bg
                    : "transparent"

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: typeof modelData === "string" ? modelData : (modelData.name || qsTr("Port %1").arg(index + 1))
                    color: index === root.selectedIndex ? "#ffffff" : (root.dk ? "#dfdfdf" : "#262626")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.variableAxes: ({ opsz: 12 })
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedIndex = index
                        root.portSelected(index)
                    }
                }
            }
        }
    }

    // Center vertical divider (x=297.5, y=31, h=151)
    Rectangle {
        x: 297.5
        y: 31
        width: 1
        height: 151
        color: root.dark ? "#3f3d3d" : "#e5e5e5"
    }

    // Right column heading: "Connectors for:"
    Text {
        x: 314
        y: 36
        text: root.portName.length > 0 ? qsTr("Connectors for: %1").arg(root.portName) : qsTr("Connectors for:")
        color: root.dark ? "#e0e0e0" : "#242424"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // MIDI In row
    Text {
        x: 325
        y: 93
        text: qsTr("MIDI In:")
        color: root.dark ? "#e0e0e0" : "#242424"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        id: inFieldBox
        x: 378
        y: 87
        width: 42
        height: 26
        radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignRight
            text: root.hasConnectorValue ? String(root.midiInCount) : ""
            color: root.dk ? "#dfdfdf" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            onEditingFinished: {
                var n = parseInt(text, 10)
                if (!isNaN(n) && n >= 0) {
                    root.hasConnectorValue = true
                    root.midiInCount = n
                    root.midiInEdited(n)
                }
            }
        }
    }

    // MIDI In Stepper (427, 88, 20×24)
    Item {
        id: inStepper
        x: 427
        y: 88
        width: 20
        height: 24

        Canvas {
            id: inStepperCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                var dk = root.dark
                ctx.fillStyle = dk ? "#363636" : "#efefef"
                ctx.beginPath()
                ctx.roundedRect(0, 0, width, height, 6, 6)
                ctx.fill()
                // Center hairline
                ctx.fillStyle = dk ? "#514f4f" : "#cbcbcb"
                ctx.fillRect(2, 11.5, width - 4, 1)
                // Chevrons
                ctx.strokeStyle = dk ? "#b5b5b5" : "#5c5c5c"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // Up chevron
                ctx.beginPath()
                ctx.moveTo(6.5, 8.2)
                ctx.lineTo(10, 4.7)
                ctx.lineTo(13.5, 8.2)
                ctx.stroke()
                // Down chevron
                ctx.beginPath()
                ctx.moveTo(6.5, 15.8)
                ctx.lineTo(10, 19.3)
                ctx.lineTo(13.5, 15.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: parent.height / 2
            onClicked: {
                root.hasConnectorValue = true
                root.midiInCount += 1
                root.midiInEdited(root.midiInCount)
            }
        }
        MouseArea {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: parent.height / 2
            onClicked: {
                if (root.midiInCount > 0) {
                    root.hasConnectorValue = true
                    root.midiInCount -= 1
                    root.midiInEdited(root.midiInCount)
                }
            }
        }
    }

    // MIDI Out row
    Text {
        x: 314
        y: 125
        text: qsTr("MIDI Out:")
        color: root.dark ? "#e0e0e0" : "#242424"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        id: outFieldBox
        x: 378
        y: 119.5
        width: 42
        height: 25
        radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignRight
            text: root.hasConnectorValue ? String(root.midiOutCount) : ""
            color: root.dk ? "#dfdfdf" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            onEditingFinished: {
                var n = parseInt(text, 10)
                if (!isNaN(n) && n >= 0) {
                    root.hasConnectorValue = true
                    root.midiOutCount = n
                    root.midiOutEdited(n)
                }
            }
        }
    }

    // MIDI Out Stepper (427, 120, 20×24)
    Item {
        id: outStepper
        x: 427
        y: 120
        width: 20
        height: 24

        Canvas {
            id: outStepperCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                var dk = root.dark
                ctx.fillStyle = dk ? "#363636" : "#efefef"
                ctx.beginPath()
                ctx.roundedRect(0, 0, width, height, 6, 6)
                ctx.fill()
                ctx.fillStyle = dk ? "#514f4f" : "#cbcbcb"
                ctx.fillRect(2, 11.5, width - 4, 1)
                ctx.strokeStyle = dk ? "#b5b5b5" : "#5c5c5c"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.5, 8.2)
                ctx.lineTo(10, 4.7)
                ctx.lineTo(13.5, 8.2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(6.5, 15.8)
                ctx.lineTo(10, 19.3)
                ctx.lineTo(13.5, 15.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: parent.height / 2
            onClicked: {
                root.hasConnectorValue = true
                root.midiOutCount += 1
                root.midiOutEdited(root.midiOutCount)
            }
        }
        MouseArea {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: parent.height / 2
            onClicked: {
                if (root.midiOutCount > 0) {
                    root.hasConnectorValue = true
                    root.midiOutCount -= 1
                    root.midiOutEdited(root.midiOutCount)
                }
            }
        }
    }

    // Bottom toolbar: +, -, "Add and Remove Ports"
    Item {
        x: 28
        y: 191
        width: 20
        height: 20

        Canvas {
            id: plusCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#9d9d9d" : "#878787"
                ctx.lineWidth = 1.25
                ctx.beginPath()
                ctx.moveTo(9.75, 4.5)
                ctx.lineTo(9.75, 15.0)
                ctx.moveTo(4.5, 9.75)
                ctx.lineTo(15.0, 9.75)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.portAdded()
        }
    }

    Item {
        x: 50
        y: 191
        width: 20
        height: 20

        Canvas {
            id: minusCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#9d9d9d" : "#878787"
                ctx.lineWidth = 1.25
                ctx.beginPath()
                ctx.moveTo(4.5, 9.75)
                ctx.lineTo(15.0, 9.75)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (root.selectedIndex >= 0)
                    root.portRemoved(root.selectedIndex)
            }
        }
    }

    Text {
        x: 79
        y: 195
        text: qsTr("Add and Remove Ports")
        color: root.dark ? "#8e8e8e" : "#a5a5a5"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    // Description footer (2 lines)
    Text {
        x: 25
        y: 219
        width: 515
        lineHeight: 13
        lineHeightMode: Text.FixedHeight
        text: qsTr("You can set up the MIDI device’s port structure here. First, set the number of ports on the device.\nThen indicate the number of MIDI in and out connectors for each port.")
        color: root.dark ? "#e0e0e0" : "#242424"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
}
