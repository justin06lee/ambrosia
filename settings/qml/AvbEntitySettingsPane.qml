// macOS 27.3 AVB Entity Settings pane — pixel-matched to
// AVB Configuration.app/Main.storyboardc/VisibleEntitySettings (365x210) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 365
    implicitHeight: 210
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool showAdvanced: true
    property bool showDeveloper: true
    property bool entityCollapsed: true
    property bool ignoreControllerFlag: true
    property bool showAllInterfaces: true

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color headingColor: dark ? "#fafafa" : "#060606"
    readonly property color labelColor: dark ? "#dedddd" : "#272727"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbCheckColor: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component SectionHeading: Text {
        x: 20
        width: 325
        height: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.headingColor
        verticalAlignment: Text.AlignVCenter
    }

    component AvbCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 20
        width: 325
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: parent.checked ? root.cbOnFill : root.cbOffFill

            Canvas {
                id: avbMark
                anchors.fill: parent
                visible: parent.parent.checked
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbCheckColor
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 8.3)
                    ctx.lineTo(6.9, 11.0)
                    ctx.lineTo(11.9, 5.0)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { avbMark.requestPaint() }
                }
                Connections {
                    target: avbMark.parent.parent
                    function onCheckedChanged() { avbMark.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.toggled()
        }
    }

    SectionHeading { y: 20; text: "Visible Entity Settings" }
    AvbCheck {
        y: 42
        checked: root.showAdvanced
        label: "Show advanced settings"
        onToggled: root.showAdvanced = !root.showAdvanced
    }
    AvbCheck {
        y: 64
        checked: root.showDeveloper
        label: "Show developer settings"
        onToggled: root.showDeveloper = !root.showDeveloper
    }
    AvbCheck {
        y: 86
        checked: root.entityCollapsed
        label: "Entity info collapsed by default"
        onToggled: root.entityCollapsed = !root.entityCollapsed
    }

    SectionHeading { y: 108; text: "Entity Discovery" }
    AvbCheck {
        y: 130
        checked: root.ignoreControllerFlag
        label: "Ignore general controller ignore flag on all entities"
        onToggled: root.ignoreControllerFlag = !root.ignoreControllerFlag
    }

    SectionHeading { y: 152; text: "Assistants" }
    AvbCheck {
        y: 174
        checked: root.showAllInterfaces
        label: "Show all device AVB interfaces"
        onToggled: root.showAllInterfaces = !root.showAllInterfaces
    }
}
