// macOS 27.3 Golden Gate Automator Quit All Applications pane — pixel-matched to
// Quit All Applications main.nib (405x190) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 405
    implicitHeight: 190
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property bool askToSave: true
    property var excludedApps: []
    property int selectedIndex: -1
    signal askToSaveToggled(bool value)
    signal addRequested()
    signal removeRequested(int index)
    signal addCurrentRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    // Top checkbox: Ask to save changes
    Item {
        x: 10
        y: 11
        width: 160
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.askToSave
                   ? (root.dk ? "#4c4b4b" : "#e2e2e2")
                   : (root.dk ? "#403f3f" : "#ebebeb")

            Canvas {
                id: askTick
                anchors.fill: parent
                visible: root.askToSave
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#e5e5e5" : "#262626"
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2)
                    ctx.lineTo(5.9, 10.0)
                    ctx.lineTo(10.6, 4.1)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDkChanged() { askTick.requestPaint() }
                    function onAskToSaveChanged() { askTick.requestPaint() }
                }
            }
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: "Ask to save changes"
            color: root.dk ? "#e5e5e5" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.askToSave = !root.askToSave
                root.askToSaveToggled(root.askToSave)
            }
        }
    }

    Text {
        x: 27
        y: 31
        text: "Do not quit:"
        color: root.dk ? "#e5e5e5" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        renderType: Text.QtRendering
    }

    // Zebra-striped table box (95.5..395.0, w=299.5, h=121)
    Rectangle {
        id: tableBox
        x: 95.5
        y: 32
        width: 299.5
        height: 121
        color: root.dk ? "#1e1e1e" : "#ffffff"
        clip: true

        // Top & header-left subtle border (#242424/#fcfcfc) + body left/right/bottom 1pt (#3e3e3e/#eaeaea)
        Rectangle { x: 0; y: 0; width: parent.width; height: 1; color: root.dk ? "#242424" : "#fcfcfc"; z: 2 }
        Rectangle { x: 0; y: 1; width: 1; height: 27; color: root.dk ? "#242424" : "#fcfcfc"; z: 2 }
        Rectangle { x: 0; y: 28; width: 1; height: parent.height - 28; color: root.dk ? "#3e3e3e" : "#eaeaea"; z: 2 }
        Rectangle { x: parent.width - 1; y: 1; width: 1; height: parent.height - 1; color: root.dk ? "#3e3e3e" : "#eaeaea"; z: 2 }
        Rectangle { x: 0; y: parent.height - 1; width: parent.width; height: 1; color: root.dk ? "#3e3e3e" : "#eaeaea"; z: 2 }

        // Header bar (y: 1..28 inside tableBox)
        Item {
            x: 1; y: 1; width: parent.width - 2; height: 27

            // Vertical column dividers (x=121.5 -> 25, x=230 -> 133.5, x=392.5 -> 296)
            Rectangle {
                x: 25
                y: 6
                width: 1
                height: 15
                color: root.dk ? "#414141" : "#e5e5e5"
            }

            Text {
                x: 31
                y: 7
                text: "Name"
                color: root.dk ? "#e5e5e5" : "#262626"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Bold
                renderType: Text.QtRendering
            }

            Rectangle {
                x: 133.5
                y: 6
                width: 1
                height: 15
                color: root.dk ? "#414141" : "#e5e5e5"
            }

            Text {
                x: 139.5
                y: 7
                text: "Path"
                color: root.dk ? "#e5e5e5" : "#262626"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Bold
                renderType: Text.QtRendering
            }

            Rectangle {
                x: 296
                y: 6
                width: 1
                height: 15
                color: root.dk ? "#414141" : "#e5e5e5"
            }
        }

        // Header bottom rule (1pt #393939/#e5e5e5 + 0.5pt #343434/#eaeaea)
        Rectangle {
            x: 1; y: 28; width: parent.width - 2; height: 1
            color: root.dk ? "#393939" : "#e5e5e5"
        }
        Rectangle {
            x: 1; y: 29; width: parent.width - 2; height: 0.5
            color: root.dk ? "#343434" : "#eaeaea"
        }

        // Zebra body rows
        Item {
            x: 1; y: 29.5; width: parent.width - 2; height: parent.height - 30.5
            clip: true

            Repeater {
                model: 6
                Rectangle {
                    x: 0
                    y: index === 0 ? 0 : (17.5 + (index - 1) * 18)
                    width: parent.width
                    height: index === 0 ? 17.5 : 18
                    color: (index % 2 === 1)
                           ? (root.dk ? "#2d2d2d" : "#f4f5f5")
                           : (root.dk ? "#1e1e1e" : "#ffffff")
                }
            }
        }
    }

    component SmallBtn: Rectangle {
        id: sBtn
        property string label: ""
        signal clicked()

        y: 161
        height: 20
        radius: 5
        color: sArea.pressed
               ? (root.dk ? "#474646" : "#e2e2e2")
               : (root.dk ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: sBtn.label
            color: root.dk ? "#e5e5e5" : "#303030"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            id: sArea
            anchors.fill: parent
            onClicked: sBtn.clicked()
        }
    }

    SmallBtn {
        x: 95.5
        width: 62
        label: "Add..."
        onClicked: root.addRequested()
    }

    SmallBtn {
        x: 165.5
        width: 62
        label: "Remove"
        onClicked: root.removeRequested(root.selectedIndex)
    }

    SmallBtn {
        x: 246
        width: 149
        label: "Add current applications"
        onClicked: root.addCurrentRequested()
    }
}
