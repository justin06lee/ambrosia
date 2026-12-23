// AppKitFindSearchBar.qml — Standard AppKit inline Find bar with prev/next arrows and Done button
// Reference: macOS 27.3 Golden Gate NSSearchBar-view-668x32 (668x32)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 668
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight

    property string query: ""
    property string placeholderText: "Find"
    property bool showReplace: false
    property bool replaceEnabled: false

    signal findPrevious()
    signal findNext()
    signal doneClicked()
    signal menuRequested()
    signal replaceToggled(bool enabled)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#2e2c2c" : "#ebebeb"
    readonly property color mutedColor: dark ? "#9a9a9a" : "#929292"
    readonly property color textColor: dark ? "#e5e5e5" : "#262626"
    readonly property color pillBg: dark ? "#353333" : "#ebebeb"
    readonly property color pillText: dark ? "#e5e5e5" : "#303030"
    readonly property color dividerColor: dark ? "#696767" : "#b4b4b4"
    readonly property color cbOff: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOn: dark ? "#424141" : "#dbdbdb"
    readonly property color replaceInk: dark ? "#e3e3e3" : "#343434"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Search capsule
    Rectangle {
        x: 7
        y: 5
        width: root.showReplace ? 490.5 : 558.5
        height: 22
        radius: 11
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: searchLoupe
            x: 6
            y: 4
            width: 20
            height: 14

            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.mutedColor
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.arc(5.5, 6.0, 3.8, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(8.4, 8.9)
                ctx.lineTo(11.3, 11.8)
                ctx.stroke()
                // small downward chevron for recents menu
                ctx.lineWidth = 1.15
                ctx.beginPath()
                ctx.moveTo(12.5, 5.5)
                ctx.lineTo(14.8, 7.8)
                ctx.lineTo(17.1, 5.5)
                ctx.stroke()
            }

            Connections {
                target: root
                function onDarkChanged() { searchLoupe.requestPaint() }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.menuRequested()
            }
        }

        Text {
            x: 25.5
            anchors.verticalCenter: parent.verticalCenter
            visible: findInput.text.length === 0
            text: root.placeholderText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.mutedColor
        }

        TextInput {
            id: findInput
            x: 25.5
            y: 0
            width: parent.width - 34
            height: parent.height
            verticalAlignment: TextInput.AlignVCenter
            text: root.query
            onTextEdited: root.query = text
            onAccepted: root.findNext()
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textColor
            clip: true
        }
    }

    // Segmented < | > pill
    Rectangle {
        x: root.showReplace ? 504.5 : 572.5
        y: 6
        width: 32
        height: 20
        radius: 5
        color: root.pillBg

        Rectangle {
            x: 16
            y: 3
            width: 1
            height: 14
            color: root.dividerColor
        }

        Canvas {
            id: navArrows
            anchors.fill: parent

            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.pillText
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // left chevron <
                ctx.beginPath()
                ctx.moveTo(10.0, 6.0)
                ctx.lineTo(6.0, 10.0)
                ctx.lineTo(10.0, 14.0)
                // right chevron >
                ctx.moveTo(22.5, 6.0)
                ctx.lineTo(26.5, 10.0)
                ctx.lineTo(22.5, 14.0)
                ctx.stroke()
            }

            Connections {
                target: root
                function onDarkChanged() { navArrows.requestPaint() }
            }
        }

        MouseArea {
            x: 0; y: 0; width: 16; height: parent.height
            onClicked: root.findPrevious()
        }

        MouseArea {
            x: 16; y: 0; width: 16; height: parent.height
            onClicked: root.findNext()
        }
    }

    // Done button
    Rectangle {
        x: root.showReplace ? 544.5 : 612.5
        y: 6
        width: 47.5
        height: 20
        radius: 5
        color: root.pillBg

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.pillText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }

    // Replace checkbox + label (x=600..659)
    Item {
        visible: root.showReplace
        x: 600
        y: 0
        width: 64
        height: 32

        Rectangle {
            x: 0
            y: 9
            width: 14
            height: 14
            radius: 4
            color: root.replaceEnabled ? root.cbOn : root.cbOff
        }

        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Replace"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.replaceInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.replaceEnabled = !root.replaceEnabled
                root.replaceToggled(root.replaceEnabled)
            }
        }
    }
}
