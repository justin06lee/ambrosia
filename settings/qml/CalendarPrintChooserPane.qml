import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 1136
    implicitHeight: 1060
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property var durations: ["12 months", "18 months", "24 months"]
    property int durationIndex: 0
    property var months: ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    property int monthIndex: 0
    property var years: matchNib ? ["2014", "2015"] : ["2026", "2027"]
    property int yearIndex: 0

    signal continueClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"
    readonly property color chevronColor: dark ? "#dcdcdc" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Calendar heading (725.5, 370, 344, 45)
    Text {
        x: 725.5
        y: 370
        width: 344
        height: 45
        text: "Calendar"
        font.family: Theme.uiFont
        font.pixelSize: 38
        font.weight: Font.Thin
        color: root.primaryText
    }

    // Subtitle paragraph (725.5, 423, 344, 45)
    Text {
        x: 725.5
        y: 423
        width: 344
        text: "Enjoy your memories throughout the year with a personalized calendar. Choose from a variety of elegant layouts for your photos and text."
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.primaryText
    }

    // Calendar: & Start on: labels
    Text {
        x: 737.5
        y: 500
        width: 138
        height: 17
        text: "Calendar:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Text {
        x: 881.5
        y: 500
        width: 176
        height: 17
        text: "Start on:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    component ChooserPopUp: Rectangle {
        id: pop
        property string label: ""
        signal stepped()
        height: 24
        radius: 6
        color: pMa.pressed ? root.btnPressedBg : root.btnBg

        Text {
            x: 10
            y: 0
            width: parent.width - 26
            height: parent.height
            text: pop.label
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        Canvas {
            id: chev
            x: parent.width - 18
            y: 6
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chevronColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.8); ctx.lineTo(9, 4.5)
                ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.2); ctx.lineTo(9, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chev.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            id: pMa
            anchors.fill: parent
            onClicked: pop.stepped()
        }
    }

    ChooserPopUp {
        x: 739.5; y: 520; width: 110
        label: root.durations[root.durationIndex] || ""
        onStepped: root.durationIndex = (root.durationIndex + 1) % root.durations.length
    }

    ChooserPopUp {
        x: 883.5; y: 520; width: 94
        label: root.months[root.monthIndex] || ""
        onStepped: root.monthIndex = (root.monthIndex + 1) % root.months.length
    }

    ChooserPopUp {
        x: 985.5; y: 520; width: 70
        label: root.years[root.yearIndex] || ""
        onStepped: root.yearIndex = (root.yearIndex + 1) % root.years.length
    }

    // Horizontal divider (727.5, 576, 340, 1)
    Rectangle {
        x: 727.5
        y: 576
        width: 340
        height: 1
        color: "#e8e8e8"
    }

    // Size & pricing details
    Text {
        x: 725.5
        y: 597
        width: 240
        height: 22
        text: root.matchNib ? "10 x 13.4 in (hardcoded)" : "10 x 13.4 in"
        font.family: Theme.uiFont
        font.pixelSize: 15
        color: root.primaryText
    }

    Text {
        x: 725.5
        y: 629
        width: 240
        height: 17
        text: root.matchNib ? "19.99$ each (hardcoded)" : "$19.99 each"
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.primaryText
    }

    Text {
        x: 725.5
        y: 650
        width: 324
        height: 17
        text: root.durations[root.durationIndex] || "12 months"
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.primaryText
    }

    Text {
        x: 725.5
        y: 668
        width: 240
        height: 17
        text: root.matchNib ? "$1.49/aditional months (hardcoded)" : "$1.49 per additional month"
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.primaryText
    }

    Text {
        x: 725.5
        y: 686
        width: 344
        height: 17
        text: "Shipping prices"
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.primaryText
    }

    // Continue button (727.5, 707.5, 84, 24)
    Rectangle {
        x: 727.5
        y: 707.5
        width: 84
        height: 24
        radius: 6
        color: contMa.pressed ? root.btnPressedBg : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        MouseArea {
            id: contMa
            anchors.fill: parent
            onClicked: root.continueClicked()
        }
    }
}
