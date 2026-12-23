// DirectoryUtilitySummarySheet.qml — Open Directory summary sheet with servers list, +/- bar, Open Directory Utility and Done buttons
// Reference: macOS 27.3 ODCSummaryView-win-523x233 (523x233)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 523
    implicitHeight: 233
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string utilityButtonText: "Open Directory Utility..."
    property string doneButtonText: "Done"

    signal openUtilityClicked()
    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color buttonBg: dark ? "#353333" : "#ebebeb"
    readonly property color buttonText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Bordered 3-row servers table (20, 20, 483x122)
    Rectangle {
        x: 20
        y: 20
        width: 483
        height: 122
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e8e8e8"
        clip: true

        Rectangle {
            x: 1
            y: 42
            width: 481
            height: 41
            color: root.dark ? "#2c2c2c" : "#f4f5f5"
        }
    }

    // Enabled square + | - segmented button (20, 150, 45x20)
    Canvas {
        id: sumPm
        x: 20
        y: 150
        width: 45
        height: 20
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            if (isDark) {
                ctx.fillStyle = "#454343"; ctx.fillRect(1, 1, 43, 2)
                ctx.fillStyle = "#444242"; ctx.fillRect(1, 3, 43, 3)
                ctx.fillStyle = "#434141"; ctx.fillRect(1, 6, 43, 1.5)
                ctx.fillStyle = "#424040"; ctx.fillRect(1, 7.5, 43, 2.5)
                ctx.fillStyle = "#413f3f"; ctx.fillRect(1, 10, 43, 2)
                ctx.fillStyle = "#403f3f"; ctx.fillRect(1, 12, 43, 1.5)
                ctx.fillStyle = "#3f3e3e"; ctx.fillRect(1, 13.5, 43, 2.5)
                ctx.fillStyle = "#3f3d3d"; ctx.fillRect(1, 16, 43, 3)
            } else {
                ctx.fillStyle = "#fafafa"; ctx.fillRect(1, 1, 43, 2.5)
                ctx.fillStyle = "#f9f9f9"; ctx.fillRect(1, 3.5, 43, 3.5)
                ctx.fillStyle = "#f8f8f8"; ctx.fillRect(1, 7, 43, 3)
                ctx.fillStyle = "#f7f7f7"; ctx.fillRect(1, 10, 43, 3)
                ctx.fillStyle = "#f6f6f6"; ctx.fillRect(1, 13, 43, 3.5)
                ctx.fillStyle = "#f5f5f5"; ctx.fillRect(1, 16.5, 43, 2.5)
            }
            ctx.fillStyle = isDark ? "#5b5959" : "#b4b4b4"
            ctx.fillRect(0, 0, 45, 1)
            ctx.fillRect(0, 19, 45, 1)
            ctx.fillRect(0, 0, 1, 20)
            ctx.fillRect(44, 0, 1, 20)
            ctx.fillStyle = isDark ? "#848383" : "#b4b4b4"
            ctx.fillRect(22, 0, 1, 20)
            ctx.fillStyle = isDark ? "#e3e2e2" : "#2a2a2a"
            ctx.fillRect(6, 9.25, 11, 1.5)
            ctx.fillRect(10.75, 4.5, 1.5, 11)
            ctx.fillRect(29, 9.5, 9, 1)
        }
    }

    Rectangle {
        x: 20
        y: 190
        width: 164.5
        height: 24
        radius: 7
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: root.utilityButtonText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.openUtilityClicked()
        }
    }

    Rectangle {
        x: 419
        y: 190
        width: 84
        height: 24
        radius: 7
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: root.doneButtonText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
