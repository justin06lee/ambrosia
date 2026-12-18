import QtQuick
import Ambrosia

// Setup Assistant Preferred Languages pane (MultilingualLanguageController-view-450x271, 450x271pt).
// Measured against macOS 26 Setup Assistant MultilingualLanguageController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 450
    implicitHeight: 271
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var languages: []
    property int selectedIndex: -1

    signal addRequested()
    signal removeRequested(int index)

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#e8e8e8" : "#1d1d1d"
    readonly property color segDivider: dark ? "#5c5c5c" : "#b8b8b8"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Bordered language list well
    Rectangle {
        x: 0
        y: 5
        width: 276
        height: 220
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.languages
            delegate: Rectangle {
                width: ListView.view.width
                height: 24
                color: index === root.selectedIndex ? Theme.accent : "transparent"
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.primaryText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // + | - segmented control
    Rectangle {
        x: 2.5
        y: 231.5
        width: 49
        height: 24
        radius: 6
        color: root.btnFill

        Canvas {
            id: pmSegCanvas
            anchors.fill: parent
            property color fg: root.btnText
            property color div: root.segDivider
            onFgChanged: requestPaint()
            onDivChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                // Vertical divider
                ctx.fillStyle = div;
                ctx.fillRect(24.0, 5, 1, 14);
                // Plus (+) on left
                ctx.strokeStyle = fg;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.moveTo(12.2, 7.2); ctx.lineTo(12.2, 16.8);
                ctx.moveTo(7.4, 12.0); ctx.lineTo(17.0, 12.0);
                // Minus (-) on right
                ctx.moveTo(32.0, 12.0); ctx.lineTo(41.6, 12.0);
                ctx.stroke();
            }
        }

        MouseArea {
            x: 0; y: 0; width: 24.5; height: 24
            onClicked: root.addRequested()
        }
        MouseArea {
            x: 24.5; y: 0; width: 24.5; height: 24
            onClicked: root.removeRequested(root.selectedIndex)
        }
    }

    Text {
        x: 73
        y: 236.5
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Drag languages in the order you prefer"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }
}
