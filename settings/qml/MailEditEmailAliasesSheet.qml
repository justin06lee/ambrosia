// macOS 26 Mail Edit Email Aliases sheet — pixel-matched to
// Mail_PreferencesWindow_EditEmailAliases-view-480x273 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 273
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property var aliases: []
    property int selectedIndex: -1

    signal addAlias()
    signal removeAlias(int index)
    signal cancelled()
    signal accepted()

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#353535" : "#dddddd"
    readonly property color headerRule: dark ? "#383838" : "#e5e5e5"
    readonly property color headerShadow: dark ? "#2e2e2e" : "#ffffff"
    readonly property color headerSep: dark ? "#424242" : "#e5e5e5"
    readonly property color headerText: dark ? "#fafafa" : "#272727"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPressed: dark ? "#3d3d3d" : "#d4d4d4"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"
    readonly property color segDivider: dark ? "#646464" : "#adadad"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Bordered table scroll view (20,20 440x189)
    Rectangle {
        x: 20
        y: 20
        width: 440
        height: 189
        color: root.tableFill
        border.width: 1
        border.color: root.tableBorder

        // Header titles
        Text {
            x: 11
            y: 8
            width: 170
            height: 16
            text: "Full Name"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.headerText
            verticalAlignment: Text.AlignVCenter
        }

        // Column separator 1 (x=204 absolute -> 184 relative)
        Rectangle {
            x: 184
            y: 7
            width: 1
            height: 16
            color: root.headerSep
        }

        Text {
            x: 191
            y: 8
            width: 215
            height: 16
            text: "Email Address"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.headerText
            verticalAlignment: Text.AlignVCenter
        }

        // Column separator 2 (x=430 absolute -> 410 relative)
        Rectangle {
            x: 410
            y: 7
            width: 1
            height: 16
            color: root.headerSep
        }

        // Header bottom rule (y=48 absolute -> 28 relative)
        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.headerRule
        }

        // Dark mode 0.5pt shadow under header rule (y=49.0 absolute -> 29 relative)
        Rectangle {
            visible: root.dark
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: root.headerShadow
        }

        ListView {
            x: 1
            y: 30
            width: parent.width - 2
            height: parent.height - 31
            clip: true
            model: root.aliases
            delegate: Rectangle {
                width: parent ? parent.width : 0
                height: 22
                color: index === root.selectedIndex
                    ? (root.dark ? "#2b4d80" : "#0063e1")
                    : (index % 2 === 1 ? (root.dark ? "#262626" : "#f5f5f5") : "transparent")
                Text {
                    x: 10
                    width: 170
                    height: parent.height
                    text: modelData.name || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: index === root.selectedIndex ? "#ffffff" : root.headerText
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
                Text {
                    x: 190
                    width: 230
                    height: parent.height
                    text: modelData.email || ""
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: index === root.selectedIndex ? "#ffffff" : root.headerText
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // + | - segmented control (20,217 48x24, r: 6)
    Rectangle {
        x: 20
        y: 217
        width: 48
        height: 24
        radius: 6
        color: root.btnFill

        Canvas {
            id: segPlusMinus
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                // Center vertical divider (x=24, y=5..19)
                ctx.fillStyle = root.segDivider
                ctx.fillRect(23.5, 5, 1, 14)
                // Plus glyph centered at (12, 12)
                ctx.fillStyle = root.btnText
                ctx.fillRect(11.5, 7, 1, 10)
                ctx.fillRect(7, 11.5, 10, 1)
                // Minus glyph centered at (36, 12)
                ctx.fillRect(31, 11.5, 10, 1)
            }
            Connections {
                target: root
                function onDarkChanged() { segPlusMinus.requestPaint() }
            }
        }

        MouseArea {
            x: 0
            y: 0
            width: 24
            height: 24
            onClicked: root.addAlias()
        }
        MouseArea {
            x: 24
            y: 0
            width: 24
            height: 24
            onClicked: {
                if (root.selectedIndex >= 0) root.removeAlias(root.selectedIndex)
            }
        }
    }

    // Cancel button (339.5,229 66x24, r: 6)
    Rectangle {
        x: 339.5
        y: 229
        width: 66
        height: 24
        radius: 6
        color: aliasCancelMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: aliasCancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button (417.5,229 42.5x24, r: 6)
    Rectangle {
        x: 417.5
        y: 229
        width: 42.5
        height: 24
        radius: 6
        color: aliasOkMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: aliasOkMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
