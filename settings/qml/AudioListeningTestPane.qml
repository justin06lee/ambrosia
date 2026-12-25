// macOS 27.3 Golden Gate Audio Unit ABX Blind Listening Test tab pane — pixel-matched to
// CoreAudioAUUI AppleAACConverter-ListeningTest_t0i1-509x184 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 509
    implicitHeight: 184
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool dk: dark
    property int testCycle: 1
    property string activeMonitor: "source"
    property int selectedSourceGuess: -1
    property bool trainingMode: false

    signal monitorSelected(string channel)
    signal endTestRequested()
    signal helpRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#ffffff"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.dk ? 16 : 14
        text: "Test Cycle " + root.testCycle
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    // Source / A / B toggle buttons
    Repeater {
        model: [
            { id: "source", label: "Source", x: 111.0 },
            { id: "a", label: "A", x: 209.5 },
            { id: "b", label: "B", x: 308.0 }
        ]
        delegate: Rectangle {
            required property var modelData
            x: modelData.x
            y: root.dk ? 51 : 50
            width: 90
            height: 20
            radius: 5
            color: (root.activeMonitor === modelData.id || btnMa.pressed)
                ? (root.dk ? "#2f2f2f" : "#f5f5f5")
                : (root.dk ? "#2f2f2f" : "#f5f5f5")

            Text {
                anchors.centerIn: parent
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dk ? "#dedddd" : "#272727"
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: btnMa
                anchors.fill: parent
                onClicked: {
                    root.activeMonitor = modelData.id
                    root.monitorSelected(modelData.id)
                }
            }
        }
    }

    // Radio: A is Source
    Item {
        x: 209.5
        y: 79
        width: 92
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: root.selectedSourceGuess === 0
                ? (root.dk ? "#484848" : "#e2e2e2")
                : (root.dk ? "#3d3d3d" : "#ebebeb")

            Rectangle {
                visible: root.selectedSourceGuess === 0
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.dk ? "#e3e2e2" : "#212121"
            }
        }

        Text {
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            text: "A is Source"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.selectedSourceGuess = 0
        }
    }

    // Radio: B is Source
    Item {
        x: 308
        y: 79
        width: 92
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: root.selectedSourceGuess === 1
                ? (root.dk ? "#484848" : "#e2e2e2")
                : (root.dk ? "#3d3d3d" : "#ebebeb")

            Rectangle {
                visible: root.selectedSourceGuess === 1
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.dk ? "#e3e2e2" : "#212121"
            }
        }

        Text {
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            text: "B is Source"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.selectedSourceGuess = 1
        }
    }

    // Checkbox: Training Mode
    Item {
        x: 20
        y: 144
        width: 112
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 5
            color: root.trainingMode
                ? (root.dk ? "#484848" : "#e2e2e2")
                : (root.dk ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: trainTick
                anchors.fill: parent
                visible: root.trainingMode
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.1)
                    ctx.lineTo(12.1, 4.9)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onTrainingModeChanged() { trainTick.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            text: "Training Mode"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.trainingMode = !root.trainingMode
        }
    }

    // End Test and Show Results
    Rectangle {
        x: 210.5
        y: 140
        width: 187
        height: 24
        radius: 6
        color: endMa.pressed
            ? (root.dk ? "#444444" : "#e0e0e0")
            : (root.dk ? "#363636" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "End Test and Show Results"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: endMa
            anchors.fill: parent
            onClicked: root.endTestRequested()
        }
    }

    // Help circle button
    Rectangle {
        x: 465
        y: 140
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed
            ? (root.dk ? "#444444" : "#e0e0e0")
            : (root.dk ? "#363636" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 14 })
            color: root.dk ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }
}
