import QtQuick
import Ambrosia

// macOS 26 AVB Entity Preferences Sheet — pixel-matched to AVB Configuration_Main_NSWindowController-kTC-fD-Woe-win-500x500 (cropped opaque 500x210pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property bool showAdvanced: true
    property bool showDeveloper: true
    property bool collapsedByDefault: false
    property bool ignoreControllerFlag: false
    property bool showAllInterfaces: false

    width: 500
    height: 210
    implicitWidth: 500
    implicitHeight: 210
    color: dark ? "#1e1e1e" : "#f6f6f6"

    component AvbCheckRow: Item {
        id: row
        property string label: ""
        property bool checked: false
        signal toggled()
        x: 20
        width: 460
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: row.checked
                ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                : (root.dark ? "#343434" : "#dedede")

            Canvas {
                id: chkCanvas
                anchors.fill: parent
                visible: row.checked
                property bool isDark: root.dark
                onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = isDark ? "#e1e1e1" : "#202020"
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: row.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: row.toggled()
        }
    }

    Text {
        x: 20
        y: 21
        text: "Visible Entity Settings"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.dark ? "#ffffff" : "#000000"
    }

    AvbCheckRow {
        y: 42
        label: "Show advanced settings"
        checked: root.showAdvanced
        onToggled: root.showAdvanced = !root.showAdvanced
    }

    AvbCheckRow {
        y: 64
        label: "Show developer settings"
        checked: root.showDeveloper
        onToggled: root.showDeveloper = !root.showDeveloper
    }

    AvbCheckRow {
        y: 86
        label: "Entity info collapsed by default"
        checked: root.collapsedByDefault
        onToggled: root.collapsedByDefault = !root.collapsedByDefault
    }

    Text {
        x: 20
        y: 109
        text: "Entity Discovery"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.dark ? "#ffffff" : "#000000"
    }

    AvbCheckRow {
        y: 130
        label: "Ignore general controller ignore flag on all entities"
        checked: root.ignoreControllerFlag
        onToggled: root.ignoreControllerFlag = !root.ignoreControllerFlag
    }

    Text {
        x: 20
        y: 153
        text: "Assistants"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.dark ? "#ffffff" : "#000000"
    }

    AvbCheckRow {
        y: 174
        label: "Show all device AVB interfaces"
        checked: root.showAllInterfaces
        onToggled: root.showAllInterfaces = !root.showAllInterfaces
    }
}
