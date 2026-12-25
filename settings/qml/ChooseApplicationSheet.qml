// macOS 27.3 Golden Gate StandardAdditions Choose Application dialog — pixel-matched to
// ChooseApplication-win-680x445 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 680
    implicitHeight: 445
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property alias dark: root.dk
    property var applications: []
    property int selectedIndex: -1
    property bool chooseEnabled: true

    signal browseRequested()
    signal cancelled()
    signal applicationChosen(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 20
        text: "Select an application:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    // Applications table
    Rectangle {
        x: 20
        y: 42
        width: 640
        height: 339
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#353535" : "#e5e5e5"
        clip: true

        // Table header
        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27

            Rectangle { x: 47; y: 6; width: 1; height: 15; color: root.dk ? "#424242" : "#e5e5e5" }
            Text {
                x: 53.5; y: 7; text: "Name"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; font.variableAxes: ({ opsz: 11 })
                color: root.dk ? "#ffffff" : "#272727"; renderType: Text.NativeRendering
            }

            Rectangle { x: 244; y: 6; width: 1; height: 15; color: root.dk ? "#424242" : "#e5e5e5" }
            Text {
                x: 250.5; y: 7; text: "Kind"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; font.variableAxes: ({ opsz: 11 })
                color: root.dk ? "#ffffff" : "#272727"; renderType: Text.NativeRendering
            }

            Rectangle { x: 350; y: 6; width: 1; height: 15; color: root.dk ? "#424242" : "#e5e5e5" }
            Text {
                x: 356.5; y: 7; text: "Version"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; font.variableAxes: ({ opsz: 11 })
                color: root.dk ? "#ffffff" : "#272727"; renderType: Text.NativeRendering
            }

            Rectangle { x: 411; y: 6; width: 1; height: 15; color: root.dk ? "#424242" : "#e5e5e5" }
            Text {
                x: 417.5; y: 7; text: "Path"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; font.variableAxes: ({ opsz: 11 })
                color: root.dk ? "#ffffff" : "#272727"; renderType: Text.NativeRendering
            }
        }

        Rectangle {
            x: 1; y: 28; width: parent.width - 2; height: 1
            color: root.dk ? "#383838" : "#e5e5e5"
        }
        Rectangle {
            x: 1; y: 29; width: parent.width - 2; height: 0.5
            color: root.dk ? "#2e2e2e" : "#e5e5e5"
        }

        ListView {
            x: 1; y: 29.5; width: parent.width - 2; height: parent.height - 30.5
            clip: true
            model: root.applications
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 22
                color: root.selectedIndex === index
                    ? Theme.accent.bg
                    : (index % 2 === 1 ? (root.dk ? "#262626" : "#f5f5f5") : "transparent")
                Text {
                    x: 53.5; anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name || ""
                    font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 })
                    color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#dfdfdf" : "#232323")
                    renderType: Text.NativeRendering
                }
                Text {
                    x: 250.5; anchors.verticalCenter: parent.verticalCenter
                    text: modelData.kind || ""
                    font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 })
                    color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#aaaaaa" : "#555555")
                    renderType: Text.NativeRendering
                }
                Text {
                    x: 356.5; anchors.verticalCenter: parent.verticalCenter
                    text: modelData.version || ""
                    font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 })
                    color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#aaaaaa" : "#555555")
                    renderType: Text.NativeRendering
                }
                Text {
                    x: 417.5; width: parent.width - 425; elide: Text.ElideMiddle
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.path || ""
                    font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 })
                    color: root.selectedIndex === index ? "#ffffff" : (root.dk ? "#aaaaaa" : "#555555")
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                    onDoubleClicked: root.applicationChosen(index)
                }
            }
        }
    }

    // Browse... button
    Rectangle {
        x: 20; y: 401; width: 80; height: 24; radius: 6
        color: brMa.pressed ? (root.dk ? "#404040" : "#d4d4d4") : (root.dk ? "#303030" : "#e3e3e3")
        Text {
            anchors.centerIn: parent; text: "Browse..."
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#dfdfdf" : "#232323"; renderType: Text.NativeRendering
        }
        MouseArea { id: brMa; anchors.fill: parent; onClicked: root.browseRequested() }
    }

    // Cancel button
    Rectangle {
        x: 507; y: 401; width: 70.5; height: 24; radius: 6
        color: canMa.pressed ? (root.dk ? "#404040" : "#d4d4d4") : (root.dk ? "#303030" : "#e3e3e3")
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#dfdfdf" : "#232323"; renderType: Text.NativeRendering
        }
        MouseArea { id: canMa; anchors.fill: parent; onClicked: root.cancelled() }
    }

    // Choose button
    Rectangle {
        x: 589.5; y: 401; width: 70.5; height: 24; radius: 6
        readonly property bool canChoose: root.chooseEnabled || root.selectedIndex >= 0
        color: !canChoose
            ? (root.dk ? "#262626" : "#ececec")
            : (chMa.pressed ? (root.dk ? "#404040" : "#d4d4d4") : (root.dk ? "#303030" : "#e3e3e3"))
        Text {
            anchors.centerIn: parent; text: "Choose"
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: parent.canChoose
                ? (root.dk ? "#dfdfdf" : "#232323")
                : (root.dk ? "#5c5c5c" : "#afafaf")
            renderType: Text.NativeRendering
        }
        MouseArea { id: chMa; anchors.fill: parent; enabled: parent.canChoose; onClicked: root.applicationChosen(root.selectedIndex) }
    }
}
