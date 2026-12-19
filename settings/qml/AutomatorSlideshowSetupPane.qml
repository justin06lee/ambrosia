import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 430
    implicitHeight: 161
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string slideshowName: ""
    property bool backgroundAudio: false
    property var durations: ["Fit To Audio", "1 second", "3 seconds", "5 seconds", "10 seconds"]
    property int durationIndex: 0
    property var transitions: ["None", "Dissolve", "Cube", "Page Flip", "Wipe"]
    property int transitionIndex: 0
    property bool useFirstImageAsButton: false
    signal chooseAudioRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 10
        width: 82.5
        y: 14
        horizontalAlignment: Text.AlignRight
        text: "Name:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 101
        y: 9
        width: 314
        height: 24
        radius: 6
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.slideshowName
            color: root.dk ? "#e1e1e1" : "#212121"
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
                   ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                   : (root.dk ? "#343434" : "#dedede")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: "Background audio"
            color: root.dk ? "#dddddd" : "#262626"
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
        color: chArea.pressed
               ? (root.dk ? "#3c3c3c" : "#d6d6d6")
               : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Choose..."
            color: root.dk ? "#dfdfdf" : "#232323"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            id: chArea
            anchors.fill: parent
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
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        Rectangle {
            x: 102
            y: 0
            width: 129
            height: 20
            radius: 5
            color: prArea.pressed
                   ? (root.dk ? "#3c3c3c" : "#d6d6d6")
                   : (root.dk ? "#303030" : "#e3e3e3")

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 28
                elide: Text.ElideRight
                text: pr.items[pr.currentIndex] || ""
                color: root.dk ? "#dfdfdf" : "#232323"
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
                    ctx.strokeStyle = root.dk ? "#dfdfdf" : "#232323"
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
                   ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                   : (root.dk ? "#343434" : "#dedede")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: "Use first image of slideshow as button face"
            color: root.dk ? "#dddddd" : "#262626"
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
