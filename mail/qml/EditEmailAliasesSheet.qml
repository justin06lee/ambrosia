import QtQuick
import Ambrosia

// Mail Accounts > Edit Email Addresses (Aliases) sheet, pixel-matched to
// macOS 27.3's PreferencesWindow.storyboardc/EditEmailAliases (480×273 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property var aliases: []
    property int selectedIndex: -1

    signal addAlias()
    signal removeAlias(int index)
    signal cancelled()
    signal accepted()

    implicitWidth: 480
    implicitHeight: 273
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"

    Rectangle {
        x: 20
        y: 20
        width: 440
        height: 189
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3e3e3e" : "#eaeaea"

        // Table header
        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: "Full Name"
                color: root.inkPrimary
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            Rectangle {
                x: 183
                y: 6
                width: 1
                height: 15
                color: root.dark ? "#444444" : "#e5e5e5"
            }

            Text {
                x: 190
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: "Email Address"
                color: root.inkPrimary
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            Rectangle {
                x: 409
                y: 6
                width: 1
                height: 15
                color: root.dark ? "#444444" : "#e5e5e5"
            }
        }

        // Header bottom hairline
        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.dark ? "#3d3d3d" : "#e5e5e5"
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: root.dark ? "#323232" : "#e8e8e8"
        }

        ListView {
            x: 1
            y: 29
            width: parent.width - 2
            height: parent.height - 30
            clip: true
            model: root.aliases
            delegate: Rectangle {
                width: ListView.view.width
                height: 22
                color: index === root.selectedIndex
                     ? (root.dark ? "#2f67c8" : "#007aff")
                     : "transparent"

                Text {
                    x: 10
                    width: 170
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: modelData.name || ""
                    textFormat: Text.PlainText
                    color: index === root.selectedIndex ? "#ffffff" : root.inkPrimary
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.variableAxes: ({ opsz: 12 })
                    renderType: Text.NativeRendering
                }

                Text {
                    x: 190
                    width: 215
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: modelData.email || ""
                    textFormat: Text.PlainText
                    color: index === root.selectedIndex ? "#ffffff" : root.inkPrimary
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.variableAxes: ({ opsz: 12 })
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // [+ | -] segmented control
    Rectangle {
        x: 20
        y: 217
        width: 48
        height: 24
        radius: 7
        color: root.ctrlFill

        Rectangle {
            x: 24
            y: 4
            width: 1
            height: 16
            color: root.dark ? "#646363" : "#b4b4b4"
        }

        Canvas {
            id: segCanvas
            anchors.fill: parent
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.dark ? "#d8d8d8" : "#262626";
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                // +
                ctx.beginPath();
                ctx.moveTo(12, 7.5); ctx.lineTo(12, 16.5);
                ctx.moveTo(7.5, 12); ctx.lineTo(16.5, 12);
                ctx.stroke();
                // -
                ctx.strokeStyle = root.selectedIndex >= 0
                    ? (root.dark ? "#d8d8d8" : "#262626")
                    : (root.dark ? "#a8a8a8" : "#555555");
                ctx.beginPath();
                ctx.moveTo(31.5, 12); ctx.lineTo(40.5, 12);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { segCanvas.requestPaint(); }
                function onSelectedIndexChanged() { segCanvas.requestPaint(); }
            }
        }

        MouseArea {
            x: 0; y: 0; width: 24; height: 24
            onClicked: root.addAlias()
        }
        MouseArea {
            x: 24; y: 0; width: 24; height: 24
            onClicked: if (root.selectedIndex >= 0) root.removeAlias(root.selectedIndex)
        }
    }

    Rectangle {
        x: 339.5
        y: 229
        width: 66
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 417.5
        y: 229
        width: 42.5
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "OK"
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; onClicked: root.accepted() }
    }
}
