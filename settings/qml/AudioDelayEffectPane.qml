import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 484
    implicitHeight: 255
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string effectTitle: matchNib ? "Apple Delay" : "Audio Delay"
    property bool detailsExpanded: false
    property bool invertFeedback: false

    signal zoomInClicked()
    signal zoomOutClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color disclosureColor: dark ? "#8e8e8e" : "#808080"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Centered effect title (192.5, 6, 99, 20)
    Text {
        x: 162
        y: 6
        width: 160
        height: 20
        text: root.effectTitle
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 17
        color: root.primaryText
    }

    // Zoom + / - triggers (419, 13 & 436, 13)
    Item {
        x: 419; y: 13; width: 18; height: 18
        Text {
            anchors.centerIn: parent
            text: "+"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.zoomInClicked()
        }
    }

    Item {
        x: 436; y: 13; width: 18; height: 18
        Text {
            anchors.centerIn: parent
            text: "-"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.zoomOutClicked()
        }
    }

    // Details disclosure row (16, 168)
    Item {
        x: 16
        y: 168
        width: 60
        height: 14

        Canvas {
            id: detChev
            x: 0
            y: 0
            width: 13
            height: 13
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.disclosureColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (root.detailsExpanded) {
                    ctx.moveTo(3.0, 4.5); ctx.lineTo(6.5, 8.2); ctx.lineTo(10.0, 4.5)
                } else {
                    ctx.moveTo(4.5, 3.0); ctx.lineTo(8.2, 6.5); ctx.lineTo(4.5, 10.0)
                }
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { detChev.requestPaint() }
                function onDetailsExpandedChanged() { detChev.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        Text {
            x: 13
            y: 0
            height: 14
            text: "Details"
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.detailsExpanded = !root.detailsExpanded
        }
    }

    // Invert Feedback checkbox (361.5, 168, 102.5, 14)
    Item {
        x: 361.5
        y: 168
        width: 108
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: root.invertFeedback ? root.chkOnBg : root.chkOffBg

            Canvas {
                id: invChk
                anchors.fill: parent
                visible: root.invertFeedback
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.chkGlyph
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { invChk.requestPaint() }
                }
                Component.onCompleted: requestPaint()
            }
        }

        Text {
            x: 19
            y: 0
            height: 14
            text: "Invert Feedback"
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.invertFeedback = !root.invertFeedback
        }
    }
}
