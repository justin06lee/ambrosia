// macOS 27.3 Golden Gate Mail Edit Email Aliases sheet — pixel-matched to
// Mail.app PreferencesWindow.storyboardc EditEmailAliases (480x273) in Dark & Light modes at 2x Retina.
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

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3a3939" : "#e5e5e5"
    readonly property color headerRule: dark ? "#383838" : "#e5e5e5"
    readonly property color headerSep: dark ? "#424242" : "#e5e5e5"
    readonly property color headerText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color segDivider: dark ? "#646363" : "#b4b4b4"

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
            y: 9
            width: 170
            height: 14
            text: "Full Name"
            font.family: Theme.uiFont
            font.pixelSize: 11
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
            y: 9
            width: 215
            height: 14
            text: "Email Address"
            font.family: Theme.uiFont
            font.pixelSize: 11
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

        // Header bottom rule (y=48 absolute -> 28 relative) + 0.5pt sub-rule
        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.headerRule
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: root.dark ? "#2e2e2e" : "#e5e5e5"
        }

        ListView {
            x: 1
            y: 29
            width: parent.width - 2
            height: parent.height - 30
            clip: true
            model: root.aliases
            delegate: Rectangle {
                width: parent ? parent.width : 0
                height: 22
                color: index === root.selectedIndex
                    ? Theme.accent.bg
                    : (index % 2 === 1 ? (root.dark ? "#292929" : "#f4f5f5") : "transparent")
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

        Rectangle {
            x: 24
            y: 5
            width: 1
            height: 14
            color: root.segDivider
        }

        Canvas {
            id: segPlusMinus
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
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
