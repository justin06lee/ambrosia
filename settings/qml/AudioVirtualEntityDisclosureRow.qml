// AudioVirtualEntityDisclosureRow.qml — Collapsible Virtual Entity audio interface toggle row
// Reference: macOS 27 AACInterfaceVirtualEntityViewController-view-701x34
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 701
    implicitHeight: 34
    width: implicitWidth
    height: implicitHeight

    property bool expanded: false
    property bool builtInVirtualEntity: false
    property string sectionTitle: "Virtual Entity"
    property string checkboxLabel: "Built-in virtual audio entity"

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color chevronColor: dark ? "#8e8e8e" : "#a0a0a0"
    readonly property color headingColor: dark ? "#d2d2d2" : "#404040"
    readonly property color checkboxUncheckedBg: dark ? "#393838" : "#e6e6e6"
    readonly property color checkboxCheckedBg: dark ? "#434141" : "#dbdbdb"
    readonly property color labelColor: dark ? "#dedddd" : "#272727"

    onDarkChanged: {
        chevronCanvas.requestPaint()
        checkCanvas.requestPaint()
    }
    onExpandedChanged: chevronCanvas.requestPaint()
    onBuiltInVirtualEntityChanged: checkCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Disclosure triangle / chevron
    Canvas {
        id: chevronCanvas
        x: 3
        y: 1
        width: 10
        height: 12
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = root.chevronColor
            ctx.lineWidth = 1.5
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            if (root.expanded) {
                ctx.moveTo(1.5, 4.0)
                ctx.lineTo(5.0, 7.5)
                ctx.lineTo(8.5, 4.0)
            } else {
                ctx.moveTo(2.5, 2.2)
                ctx.lineTo(6.0, 5.7)
                ctx.lineTo(2.5, 9.2)
            }
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            anchors.margins: -3
            onClicked: root.expanded = !root.expanded
        }
    }

    Text {
        x: 19
        y: 0
        text: root.sectionTitle
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.headingColor

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    // Checkbox
    Rectangle {
        x: 175
        y: 20
        width: 14
        height: 14
        radius: 4
        color: root.builtInVirtualEntity ? root.checkboxCheckedBg : root.checkboxUncheckedBg

        Canvas {
            id: checkCanvas
            anchors.fill: parent
            visible: root.builtInVirtualEntity
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                ctx.lineWidth = 1.8
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 7.3)
                ctx.lineTo(6.0, 9.8)
                ctx.lineTo(10.6, 4.3)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.builtInVirtualEntity = !root.builtInVirtualEntity
        }
    }

    Text {
        x: 193
        y: 19
        text: root.checkboxLabel
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor

        MouseArea {
            anchors.fill: parent
            onClicked: root.builtInVirtualEntity = !root.builtInVirtualEntity
        }
    }
}
