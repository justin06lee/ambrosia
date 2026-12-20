import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 430
    implicitHeight: 161
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string slideshowName: "New Slideshow"
    property bool backgroundAudio: false
    property var durations: ["Fit To Audio", "1 second", "3 seconds", "5 seconds", "10 seconds"]
    property int durationIndex: 1
    property var transitions: ["None", "Dissolve", "Cube", "Page Flip", "Wipe"]
    property int transitionIndex: 0
    property bool useFirstImageAsButton: false
    signal chooseAudioRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        width: 82.5
        y: 14
        horizontalAlignment: Text.AlignRight
        text: "Name:"
        color: root.dk ? "#e5e5e5" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 101
        y: 9
        width: 314
        height: 24
        radius: 6
        color: root.dk ? "#1a1a1a" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.slideshowName
            color: root.dk ? "#e5e5e5" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
            clip: true
            onTextEdited: root.slideshowName = text
        }
    }

    Item {
        x: 102
        y: 43
        width: 118
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.backgroundAudio
                   ? (root.dk ? "#4c4b4b" : "#e2e2e2")
                   : (root.dk ? "#403f3f" : "#ebebeb")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: "Background audio"
            color: root.dk ? "#e5e5e5" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.backgroundAudio = !root.backgroundAudio
        }
    }

    Rectangle {
        x: 223
        y: 40
        width: 69
        height: 20
        radius: 5
        color: !root.backgroundAudio
               ? (root.dk ? "#302f2f" : "#f7f7f7")
               : (chArea.pressed
                  ? (root.dk ? "#474646" : "#e2e2e2")
                  : (root.dk ? "#3b3a3a" : "#efefef"))

        Text {
            anchors.centerIn: parent
            text: "Choose..."
            color: !root.backgroundAudio
                   ? (root.dk ? "#706f6f" : "#9e9e9e")
                   : (root.dk ? "#e5e5e5" : "#262626")
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            id: chArea
            anchors.fill: parent
            enabled: root.backgroundAudio
            onClicked: root.chooseAudioRequested()
        }
    }

    component PopupRow: Item {
        id: pr
        property string label: ""
        property var items: []
        property int currentIndex: 0
        property real labelOffsetY: 0
        signal picked(int idx)

        x: 0
        width: 430
        height: 20

        Connections {
            target: root
            function onDkChanged() { prChv.requestPaint() }
        }

        Text {
            x: 10
            width: 82.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: pr.labelOffsetY
            horizontalAlignment: Text.AlignRight
            text: pr.label
            color: root.dk ? "#e5e5e5" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            renderType: Text.QtRendering
        }

        Rectangle {
            x: 102
            y: 0
            width: 129
            height: 20
            radius: 5
            color: prArea.pressed
                   ? (root.dk ? "#474646" : "#e2e2e2")
                   : (root.dk ? "#3b3a3a" : "#efefef")

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 28
                elide: Text.ElideRight
                text: pr.items[pr.currentIndex] || ""
                color: root.dk ? "#e5e5e5" : "#303030"
                font.family: Theme.uiFont
                font.pixelSize: 11
                renderType: Text.QtRendering
            }

            Canvas {
                id: prChv
                x: parent.width - 17
                y: 4
                width: 12
                height: 12
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#d8d8d8" : "#303030"
                    ctx.lineWidth = 1.3
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.0, 4.4)
                    ctx.lineTo(5.6, 1.8)
                    ctx.lineTo(8.2, 4.4)
                    ctx.moveTo(3.0, 7.6)
                    ctx.lineTo(5.6, 10.2)
                    ctx.lineTo(8.2, 7.6)
                    ctx.stroke()
                }
            }

            MouseArea {
                id: prArea
                anchors.fill: parent
                onClicked: {
                    var nxt = (pr.currentIndex + 1) % pr.items.length
                    pr.currentIndex = nxt
                    pr.picked(nxt)
                }
            }
        }
    }

    PopupRow {
        y: 85
        label: "Slide Duration:"
        items: root.durations
        currentIndex: root.durationIndex
        onPicked: function(i) { root.durationIndex = i }
    }

    PopupRow {
        y: 109.5
        label: "Slide Transition:"
        labelOffsetY: -1.5
        items: root.transitions
        currentIndex: root.transitionIndex
        onPicked: function(i) { root.transitionIndex = i }
    }

    Item {
        x: 102
        y: 136
        width: 280
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.useFirstImageAsButton
                   ? (root.dk ? "#4c4b4b" : "#e2e2e2")
                   : (root.dk ? "#403f3f" : "#ebebeb")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: "Use first image of slideshow as button face"
            color: root.dk ? "#e5e5e5" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.useFirstImageAsButton = !root.useFirstImageAsButton
        }
    }
}
