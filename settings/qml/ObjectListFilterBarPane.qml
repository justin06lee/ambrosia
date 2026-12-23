// ObjectListFilterBarPane — macOS 27.3 INTObjectListController-view-307x458
// Object hierarchy browser pane with bottom Filter capsule, Parents toggle, and Cells toggle.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 307
    implicitHeight: 458
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string filterText: ""
    property bool showParents: true
    property bool parentsEnabled: true
    property bool showCells: true
    signal filterChanged(string text)

    onDarkChanged: {
        magIcon.requestPaint()
        parentsChk.requestPaint()
        cellsChk.requestPaint()
    }
    onShowParentsChanged: parentsChk.requestPaint()
    onShowCellsChanged: cellsChk.requestPaint()

    // Main list background
    Rectangle {
        x: 0; y: 0; width: parent.width; height: 426
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    // Divider hairline
    Rectangle {
        x: 0; y: 426; width: parent.width; height: 0.5
        color: root.dark ? "#3f3d3d" : "#e5e5e5"
    }

    // Bottom filter toolbar
    Rectangle {
        x: 0; y: 426.5; width: parent.width; height: 31.5
        color: root.dark ? "#242222" : "#ffffff"
    }

    // Pill Filter search field
    Rectangle {
        x: 3; y: 429; width: 191; height: 26; radius: 13
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        Canvas {
            id: magIcon
            x: 8; y: 6.5; width: 13; height: 13
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#a6a5a5" : "#828282"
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
            color: root.dark ? "#e0e0e0" : "#242424"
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
            color: root.dark ? "#a6a5a5" : "#828282"
        }
    }

    // Parents checkbox
    Item {
        x: 197; y: 435; width: 58; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 3.5
            color: root.parentsEnabled
                ? (root.showParents ? (root.dark ? "#434141" : "#dbdbdb") : (root.dark ? "#393838" : "#e6e6e6"))
                : (root.dark ? "#2d2b2b" : "#f5f5f5")
            Canvas {
                id: parentsChk
                anchors.fill: parent
                visible: root.showParents
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2); ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 0.5
            text: "Parents"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.parentsEnabled
                ? (root.dark ? "#e0e0e0" : "#242424")
                : (root.dark ? "#616060" : "#b8b8b8")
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
            color: root.showCells ? (root.dark ? "#434141" : "#dbdbdb") : (root.dark ? "#393838" : "#e6e6e6")
            Canvas {
                id: cellsChk
                anchors.fill: parent
                visible: root.showCells
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2); ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 0.5
            text: "Cells"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e0e0e0" : "#242424"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.showCells = !root.showCells
        }
    }
}
