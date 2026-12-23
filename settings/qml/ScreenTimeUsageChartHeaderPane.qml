// ScreenTimeUsageChartHeaderPane.qml — macOS 27.3 Screen Time Usage dashboard header & category legend
// Storyboard: ScreenTimePreferencesExtension.appex/Usage.storyboardc:NSViewController-f5M-Rh-LrG (480x268)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 268
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string dateLabel: "Today"
    property string totalText: "3h 42m"
    property string deltaText: "12% below daily average"
    property string filterLabel: "Show Usage"
    property string cat1Name: "Productivity & Finance"
    property string cat1Time: "1h 54m"
    property string cat2Name: "Information & Reading"
    property string cat2Time: "1h 08m"
    property string cat3Name: "Other"
    property string cat3Time: "40m"

    signal filterClicked()
    signal previousClicked()
    signal todayClicked()
    signal nextClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color subLabelColor: dark ? "#d2d2d2" : "#404040"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color mutedPopTextColor: dark ? "#676767" : "#aeaeae"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color chipBlue: dark ? "#0091ff" : "#0088ff"
    readonly property color chipOrange: dark ? "#ff9230" : "#ff8d28"

    color: bgColor

    // Top-left date label
    Text {
        x: 0; y: 6; width: 180
        text: root.matchNib ? "<DNL>" : root.dateLabel
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    // Show Usage popup
    Rectangle {
        x: 216.5; y: 2; width: 123; height: 24; radius: 6
        color: popMa.pressed ? root.btnPressed : root.btnFill
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 28
            text: root.filterLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.matchNib ? root.mutedPopTextColor : root.controlTextColor
            elide: Text.ElideRight
        }
        Canvas {
            id: popChev
            x: parent.width - 17; y: 5; width: 12; height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlTextColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.2); ctx.lineTo(6.0, 2.2); ctx.lineTo(9.0, 5.2)
                ctx.moveTo(3.0, 8.8); ctx.lineTo(6.0, 11.8); ctx.lineTo(9.0, 8.8)
                ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { popChev.requestPaint() } }
        }
        MouseArea { id: popMa; anchors.fill: parent; onClicked: root.filterClicked() }
    }

    // Previous (<) button
    Rectangle {
        x: 351.5; y: 2; width: 24; height: 24; radius: 6
        color: prevMa.pressed ? root.btnPressed : root.btnFill
        Canvas {
            id: prevChev
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlTextColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(13.8, 7.2)
                ctx.lineTo(9.2, 12.0)
                ctx.lineTo(13.8, 16.8)
                ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { prevChev.requestPaint() } }
        }
        MouseArea { id: prevMa; anchors.fill: parent; onClicked: root.previousClicked() }
    }

    // Today button
    Rectangle {
        x: 379.5; y: 2; width: 60.5; height: 24; radius: 6
        color: todayMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Today"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea { id: todayMa; anchors.fill: parent; onClicked: root.todayClicked() }
    }

    // Next (>) button
    Rectangle {
        x: 444; y: 2; width: 34; height: 24; radius: 6
        color: nextMa.pressed ? root.btnPressed : root.btnFill
        Canvas {
            id: nextChev
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlTextColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(14.8, 7.2)
                ctx.lineTo(19.4, 12.0)
                ctx.lineTo(14.8, 16.8)
                ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { nextChev.requestPaint() } }
        }
        MouseArea { id: nextMa; anchors.fill: parent; onClicked: root.nextClicked() }
    }

    // Large total headline
    Text {
        x: 0; y: 26; width: 96
        text: root.matchNib ? "<DNL>" : root.totalText
        font.family: Theme.uiFont
        font.pixelSize: 26
        color: root.labelColor
    }

    Text {
        x: 108.5; y: 40; width: 220
        text: root.matchNib ? "Do Not Localize" : root.deltaText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
    }

    // Bottom 3 category legend chips
    component LegendCol: Item {
        property color chipColor: root.chipBlue
        property string catName: ""
        property string catTime: ""
        y: 235; width: 155; height: 33

        Rectangle {
            x: 0; y: 3; width: 8; height: 8; radius: 2
            color: parent.chipColor
        }
        Text {
            x: 14; y: 0; width: 140
            text: root.matchNib ? "Do Not Localize" : parent.catName
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.subLabelColor
            elide: Text.ElideRight
        }
        Text {
            x: 14; y: 19; width: 140
            text: root.matchNib ? "Do Not Localize" : parent.catTime
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            elide: Text.ElideRight
        }
    }

    LegendCol { x: 0.0;   chipColor: root.chipBlue;   catName: root.cat1Name; catTime: root.cat1Time }
    LegendCol { x: 158.5; chipColor: root.chipOrange; catName: root.cat2Name; catTime: root.cat2Time }
    LegendCol { x: 317.5; chipColor: root.chipBlue;   catName: root.cat3Name; catTime: root.cat3Time }
}
