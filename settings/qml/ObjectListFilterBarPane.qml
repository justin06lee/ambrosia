// ObjectListFilterBarPane — macOS 26 INTObjectListController-view-307x458
// Object hierarchy browser pane with bottom Filter capsule, disabled Parents toggle, and Cells toggle.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 307
    implicitHeight: 458
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string filterText: ""
    property bool showParents: false
    property bool parentsEnabled: false
    property bool showCells: false
    signal filterChanged(string text)

    onIsDarkChanged: magIcon.requestPaint()

    // Main list background
    Rectangle {
        x: 0; y: 0; width: parent.width; height: 426
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    // Divider hairline
    Rectangle {
        x: 0; y: 426; width: parent.width; height: 0.5
        color: root.isDark ? "#393939" : "#dddddd"
    }

    // Bottom filter toolbar
    Rectangle {
        x: 0; y: 426.5; width: parent.width; height: 31.5
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    // Pill Filter search field
    Rectangle {
        x: 3; y: 429; width: 191; height: 26; radius: 13
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        Canvas {
            id: magIcon
            x: 8; y: 6.5; width: 13; height: 13
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#a5a5a5" : "#6c6c6c"
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.5, 5.5, 4.0, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(8.5, 8.5)
                ctx.lineTo(11.8, 11.8)
                ctx.stroke()
            }
        }

        TextInput {
            id: filterInput
            x: 25; y: 5; width: 158; height: 16
            text: root.filterText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            onTextEdited: {
                root.filterText = text
                root.filterChanged(text)
            }
        }

        Text {
            x: 25; y: 5
            visible: filterInput.text.length === 0
            text: "Filter"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#9e9e9e" : "#747474"
        }
    }

    // Parents checkbox (disabled by default)
    Item {
        x: 197; y: 435; width: 58; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 3.5
            color: root.parentsEnabled
                ? (root.isDark ? "#343434" : "#dedede")
                : (root.isDark ? "#292929" : "#e9e9e9")
        }
        Text {
            x: 18; y: 0.5
            text: "Parents"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.parentsEnabled
                ? (root.isDark ? "#dddddd" : "#262626")
                : (root.isDark ? "#565656" : "#b6b6b6")
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.parentsEnabled
            onClicked: root.showParents = !root.showParents
        }
    }

    // Cells checkbox
    Item {
        x: 259; y: 435; width: 45; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 3.5
            color: root.isDark ? "#343434" : "#dedede"
        }
        Text {
            x: 18; y: 0.5
            text: "Cells"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.isDark ? "#dddddd" : "#262626"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.showCells = !root.showCells
        }
    }
}
