import QtQuick
import Ambrosia 1.0

// Mail Favorites & Search Scope Bar matched to macOS 27.3
// Mail.app/FavoritesBarViewController.nib (955x24).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string searchScope: "All"
    property string errorText: "Primary Error"
    property bool showError: true

    signal mailboxesClicked()
    signal scopeSelected(string scope)
    signal addFavoriteClicked()
    signal errorClicked()

    implicitWidth: 955
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight

    readonly property color barBg: dark ? "#242222" : "#ffffff"
    readonly property color strongInk: dark ? "#fafafa" : "#060606"
    readonly property color mutedInk: dark ? "#9c9b9b" : "#808080"

    Rectangle {
        anchors.fill: parent
        color: root.barBg
    }

    // Left: [sidebar icon] Mailboxes
    Item {
        x: 8
        y: 2
        width: 94.5
        height: 20

        Canvas {
            x: 8
            y: 4
            width: 15
            height: 12
            property color ink: root.mutedInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.beginPath()
                ctx.roundedRect(1, 1, 13, 10, 2, 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(5.5, 1)
                ctx.lineTo(5.5, 11)
                ctx.stroke()
                ctx.fillStyle = ink
                ctx.fillRect(2.5, 3.2, 1.8, 1.0)
                ctx.fillRect(2.5, 5.5, 1.8, 1.0)
                ctx.fillRect(2.5, 7.8, 1.8, 1.0)
            }
        }

        Text {
            x: 28
            y: 0
            height: 20
            text: "Mailboxes"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Bold
            color: root.mutedInk
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.mailboxesClicked()
        }
    }

    // Search: All  Selection
    Text {
        x: 112.5
        y: 5
        width: 45
        height: 14
        text: "Search:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.strongInk
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    Item {
        x: 156.5
        y: 2
        width: 33.5
        height: 20

        Text {
            anchors.centerIn: parent
            text: "All"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: (!root.matchNib && root.searchScope === "All") ? root.strongInk : root.mutedInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.searchScope = "All"
                root.scopeSelected("All")
            }
        }
    }

    Item {
        x: 191
        y: 2
        width: 69
        height: 20

        Text {
            anchors.centerIn: parent
            text: "Selection"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: (!root.matchNib && root.searchScope === "Selection") ? root.strongInk : root.mutedInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.searchScope = "Selection"
                root.scopeSelected("Selection")
            }
        }
    }

    // Right: (+) circle button
    Canvas {
        x: 826
        y: 4.5
        width: 15
        height: 15
        property color ink: root.mutedInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = ink
            ctx.lineWidth = 1.25
            ctx.beginPath()
            ctx.arc(7.5, 7.5, 6.2, 0, Math.PI * 2)
            ctx.stroke()
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(4.5, 7.5)
            ctx.lineTo(10.5, 7.5)
            ctx.moveTo(7.5, 4.5)
            ctx.lineTo(7.5, 10.5)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addFavoriteClicked()
        }
    }

    // Right: [!] Primary Error
    Item {
        visible: root.matchNib || root.showError
        x: 842
        y: 2
        width: 105
        height: 20

        Canvas {
            x: 8
            y: 4
            width: 13
            height: 12
            property color ink: root.mutedInk
            property color cutout: root.barBg
            onInkChanged: requestPaint()
            onCutoutChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.fillStyle = ink
                ctx.beginPath()
                ctx.moveTo(6.5, 0.8)
                ctx.lineTo(12.2, 10.8)
                ctx.quadraticCurveTo(12.5, 11.4, 11.8, 11.4)
                ctx.lineTo(1.2, 11.4)
                ctx.quadraticCurveTo(0.5, 11.4, 0.8, 10.8)
                ctx.closePath()
                ctx.fill()

                ctx.fillStyle = cutout
                ctx.fillRect(5.9, 4.0, 1.2, 4.0)
                ctx.beginPath()
                ctx.arc(6.5, 9.6, 0.75, 0, Math.PI * 2)
                ctx.fill()
            }
        }

        Text {
            x: 26
            y: 0
            width: 79
            height: 20
            text: root.errorText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.mutedInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.errorClicked()
        }
    }
}
