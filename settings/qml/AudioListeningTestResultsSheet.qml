// macOS 27.3 Golden Gate Audio Listening Test Results sheet — pixel-matched to AppleAACConverter-win-290x209
// (CoreAudioAUUI.bundle) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 290
    implicitHeight: 209
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string encoderText: "256 kbps AAC"
    property string testCyclesText: "1"
    property string resultsText: "1/1 (100% Correct)"
    property string verdictText: "You successfully identified the encoded audio with a 95% confidence rating."
    property bool saveResultsToFile: false

    signal accepted(bool saveToFile)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color headerColor: dark ? "#828181" : "#919191"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color cbLabelColor: dark ? "#dedddd" : "#272727"
    readonly property color cbFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbCheckedFill: dark ? "#424141" : "#dbdbdb"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Secondary title header
    Text {
        x: 77
        y: 7
        width: 136
        height: 16
        text: "Listening Test Results"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.headerColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Encoder row
    Text {
        x: 43
        y: 38
        width: 81
        height: 16
        text: "Encoder:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 132
        y: 38
        width: 110
        height: 16
        text: root.encoderText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // Test Cycles row
    Text {
        x: 43
        y: 65
        width: 81
        height: 16
        text: "Test Cycles:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 132
        y: 65
        width: 40
        height: 16
        text: root.testCyclesText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // Results row
    Text {
        x: 43
        y: 89
        width: 81
        height: 16
        text: "Results:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 132
        y: 89
        width: 130
        height: 16
        text: root.resultsText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // Verdict 2-line centered message
    Text {
        x: 19
        y: 113
        width: 252
        height: 34
        text: root.verdictText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
    }

    // Save Results to File checkbox
    Item {
        x: 20
        y: 169
        width: 155
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.saveResultsToFile ? root.cbCheckedFill : root.cbFill

            Canvas {
                id: saveCheck
                anchors.fill: parent
                visible: root.saveResultsToFile
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 5.0)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onSaveResultsToFileChanged() { saveCheck.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0
            width: 130
            height: 16
            text: "Save Results to File"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.cbLabelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.saveResultsToFile = !root.saveResultsToFile
        }
    }

    // OK button
    Rectangle {
        x: 227.5
        y: 165
        width: 42.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.saveResultsToFile)
        }
    }
}
