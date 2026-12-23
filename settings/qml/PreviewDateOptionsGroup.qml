// macOS 27.3 Finder View Preview Options group (Dates / Check) — pixel-matched to
// PreviewOptionsGroupViewController-view-224x45 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 224
    implicitHeight: 45
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool showDates: false
    property bool checkSubOption: false

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cbLabelColor: dark ? "#e0e0e0" : "#242424"
    readonly property color cbFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbCheckedFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbTickColor: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Dates checkbox
    Item {
        x: 0
        y: 0
        width: 80
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.showDates ? root.cbCheckedFill : root.cbFill

            Canvas {
                id: datesCheck
                anchors.fill: parent
                visible: root.showDates
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbTickColor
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
                    function onShowDatesChanged() { datesCheck.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0
            width: 56
            height: 16
            text: "Dates"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.cbLabelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.showDates = !root.showDates
        }
    }

    // Indented Check sub-option checkbox
    Item {
        x: 20
        y: 24
        width: 120
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.checkSubOption ? root.cbCheckedFill : root.cbFill

            Canvas {
                id: subCheck
                anchors.fill: parent
                visible: root.checkSubOption
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbTickColor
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
                    function onCheckSubOptionChanged() { subCheck.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0
            width: 96
            height: 16
            text: "Check"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.cbLabelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.checkSubOption = !root.checkSubOption
        }
    }
}
