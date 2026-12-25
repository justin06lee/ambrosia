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
    readonly property color buttonBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color buttonText: dark ? "#e5e5e5" : "#303030"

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
        border.color: root.dark ? "#3e3e3e" : "#eaeaea"
        clip: true

        Rectangle {
            x: 1
            y: 42
            width: 481
            height: 41
            color: root.dark ? "#2d2d2d" : "#f4f5f5"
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
                ctx.fillStyle = "#3a3939"; ctx.fillRect(1, 1, 43, 6)
                ctx.fillStyle = "#383737"; ctx.fillRect(1, 7, 43, 6)
                ctx.fillStyle = "#363535"; ctx.fillRect(1, 13, 43, 6)
            } else {
                ctx.fillStyle = "#fcfcfc"; ctx.fillRect(1, 1, 43, 6)
                ctx.fillStyle = "#fafafa"; ctx.fillRect(1, 7, 43, 6)
                ctx.fillStyle = "#f9f9f9"; ctx.fillRect(1, 13, 43, 6)
            }
            ctx.fillStyle = isDark ? "#484747" : "#dadada"
            ctx.fillRect(0, 0, 45, 1)
            ctx.fillRect(0, 19, 45, 1)
            ctx.fillRect(0, 0, 1, 20)
            ctx.fillRect(44, 0, 1, 20)
            ctx.fillStyle = isDark ? "#646363" : "#c6c6c6"
            ctx.fillRect(22, 0, 1, 20)
            ctx.fillStyle = isDark ? "#737272" : "#c7c7c7"
            ctx.fillRect(6, 9.25, 11, 1.5)
            ctx.fillRect(10.75, 4.5, 1.5, 11)
            ctx.fillStyle = isDark ? "#6e6e6e" : "#cccccc"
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
            font.variableAxes: ({ opsz: 13 })
            color: root.buttonText
            renderType: Text.NativeRendering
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
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
