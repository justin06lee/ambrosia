import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 350
    implicitHeight: 750
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool matchNib: false

    property int activeTab: 0
    property string searchQuery: ""
    property bool descriptionExpanded: true

    signal footerMenuClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color tabActiveBg: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color searchBg: dark ? "#171717" : "#ffffff"
    readonly property color searchRim: dark ? "#383636" : "#d9d9d9"
    readonly property color paneBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color inactiveTabText: dark ? "#dad9d9" : "#515151"
    readonly property color placeholderText: dark ? "#adadad" : "#8a8a8a"
    readonly property color glyphColor: dark ? "#cfcfcf" : "#5a5a5a"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Top scope bar (y=0, h=20)
    Item {
        x: 0
        y: 0
        width: parent.width
        height: 20
        clip: true

        Rectangle {
            x: 6
            y: 0
            width: 68.5
            height: 20
            radius: 5
            color: root.activeTab === 0 ? root.tabActiveBg : "transparent"

            Text {
                anchors.centerIn: parent
                text: "Actions"
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.activeTab === 0 ? root.primaryText : root.inactiveTabText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.activeTab = 0
            }
        }

        Rectangle {
            x: 76.5
            y: 0
            width: 68.5
            height: 20
            radius: 5
            color: root.activeTab === 1 ? root.tabActiveBg : "transparent"

            Text {
                anchors.centerIn: parent
                text: "Variables"
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.activeTab === 1 ? root.primaryText : root.inactiveTabText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.activeTab = 1
            }
        }

        // Pill search field (outer-1pt rim extends y=-1..21 so clipped cleanly at y=0..20)
        Canvas {
            id: searchCanvas
            x: 148
            y: -1
            width: 195
            height: 22
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = root.searchBg
                ctx.beginPath()
                ctx.roundedRect(1, 1, width - 2, height - 2, 10, 10)
                ctx.fill()
                ctx.strokeStyle = root.searchRim
                ctx.lineWidth = 1
                ctx.beginPath()
                ctx.roundedRect(0.5, 0.5, width - 1, height - 1, 10.5, 10.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { searchCanvas.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        // Magnifying glass icon (153.5, 3.5, 13x13)
        Canvas {
            id: loupeCanvas
            x: 153.5
            y: 3.5
            width: 13
            height: 13
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.placeholderText
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.4, 5.4, 3.6, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(8.1, 8.1)
                ctx.lineTo(11.0, 11.0)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { loupeCanvas.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        TextInput {
            x: 167
            y: 3
            width: 168
            height: 14
            text: root.searchQuery
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
            clip: true
            onTextEdited: root.searchQuery = text

            Text {
                anchors.fill: parent
                text: "Name"
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.placeholderText
                visible: root.searchQuery.length === 0
            }
        }
    }

    // Two-column split view (y=20, h=593)
    Rectangle {
        x: 0
        y: 20
        width: 163
        height: 593
        color: root.paneBg
    }

    Rectangle {
        x: 163
        y: 20
        width: 1
        height: 593
        color: root.ruleColor
    }

    Rectangle {
        x: 164
        y: 20
        width: 186
        height: 593
        color: root.paneBg
    }

    // Horizontal split divider (y=613, h=1)
    Rectangle {
        x: 0
        y: 613
        width: parent.width
        height: 1
        color: root.ruleColor
    }

    // Lower description area (y=614..724.5)
    Rectangle {
        x: 0
        y: 614
        width: parent.width
        height: 110.5
        color: root.bgColor
    }

    // Footer separator (y=724.5, h=1)
    Rectangle {
        x: 0
        y: 724.5
        width: parent.width
        height: 1
        color: root.ruleColor
    }

    // Footer action bar (y=725.5..750)
    Item {
        x: 0
        y: 725.5
        width: parent.width
        height: 24.5

        Canvas {
            id: footChevron
            x: 26
            y: 9.5
            width: 8
            height: 6
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.glyphColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.2, 1.4)
                ctx.lineTo(4.0, 4.4)
                ctx.lineTo(6.8, 1.4)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { footChevron.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            x: 15
            y: 4
            width: 26
            height: 16
            onClicked: root.footerMenuClicked()
        }
    }
}
