import QtQuick
import Ambrosia

// VoiceOver Utility Web — General tab pane (Web-GeneralTab.nib, 1143x440).
// Pixel-matched against macOS 27.3 Golden Gate VoiceOver Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 1143
    implicitHeight: 440
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string tabTitle: "General"
    property bool showSelectedTabLabel: true

    property bool speakWebpageSummary: false
    property bool automaticallySpeakWebpage: false
    property var loadOptions: ["Speak Progress", "Play Tone", "Do Nothing"]
    property int loadOptionIndex: 0

    signal loadOptionChanged(int index, string label)

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color boxBorder: dk ? "#454343" : "#ececec"
    readonly property color boxBorderInner: dk ? "#363434" : "#f4f4f4"
    readonly property color boxFill: dk ? "#2b2929" : "#f7f7f7"
    readonly property color segTrack: dk ? "#353333" : "#ebebeb"
    readonly property color segActive: dk ? "#242222" : "#ffffff"
    readonly property color chkOff: dk ? "#3f3e3e" : "#dfdfdf"
    readonly property color chkOn: dk ? "#4c4b4b" : "#dadada"
    readonly property color popFill: dk ? "#3b3939" : "#e4e4e4"
    readonly property color popPressed: dk ? "#4c4b4b" : "#d6d6d6"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Tab box (x=20..1123, y=30..420, 2-px nested rim)
    Rectangle {
        x: 20
        y: 30
        width: 1103
        height: 390
        radius: 6
        color: root.boxBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 5.5
            color: root.boxBorderInner

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 5
                color: root.boxFill
            }
        }
    }

    // Top single-tab pill (x=534, y=18.5, w=75.5, h=24)
    Rectangle {
        x: 534
        y: 18.5
        width: 75.5
        height: 24
        radius: 6
        color: root.segTrack

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: 5
            color: root.segActive
        }

        Text {
            visible: root.showSelectedTabLabel
            anchors.centerIn: parent
            text: root.tabTitle
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }
    }

    Text {
        x: 351.5
        y: 103
        width: 186.5
        height: 16
        text: "When loading a new webpage:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Repeater {
        model: [
            { label: "Speak webpage summary",          y: 104, key: "speakWebpageSummary" },
            { label: "Automatically speak the webpage", y: 126, key: "automaticallySpeakWebpage" }
        ]

        Item {
            x: 546
            y: modelData.y
            width: 225.5
            height: 16
            readonly property bool checked: root[modelData.key]

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 4.5
                color: parent.checked ? root.chkOn : root.chkOff

                Canvas {
                    anchors.fill: parent
                    visible: parent.parent.checked
                    property bool dark: root.dk
                    onDarkChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        if (!ctx) return
                        ctx.reset()
                        ctx.strokeStyle = root.dk ? "#e7e7e7" : "#2c2c2c"
                        ctx.lineWidth = 1.7
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 5.0)
                        ctx.stroke()
                    }
                }
            }

            Text {
                x: 22
                y: 0
                height: 16
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.textPrimary
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root[modelData.key] = !root[modelData.key]
            }
        }
    }

    Text {
        x: 351.5
        y: 174
        width: 186.5
        height: 16
        text: "While a webpage loads:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 546
        y: 171
        width: 142.5
        height: 24
        radius: 6
        color: loadMa.pressed ? root.popPressed : root.popFill

        Text {
            x: 11
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            text: root.loadOptions[root.loadOptionIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            id: loadChev
            x: parent.width - 19
            y: 6.5
            width: 11
            height: 11
            property bool dark: root.dk
            onDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 4.2); ctx.lineTo(5.5, 1.1); ctx.lineTo(8.6, 4.2)
                ctx.moveTo(2.4, 6.8); ctx.lineTo(5.5, 9.9); ctx.lineTo(8.6, 6.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: loadMa
            anchors.fill: parent
            onClicked: {
                root.loadOptionIndex = (root.loadOptionIndex + 1) % root.loadOptions.length
                root.loadOptionChanged(root.loadOptionIndex, root.loadOptions[root.loadOptionIndex])
            }
        }
    }
}
