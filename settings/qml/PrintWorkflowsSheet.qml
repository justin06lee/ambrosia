import QtQuick
import Ambrosia

// Print Dialog PDF Workflows Edit Menu sheet (WorkflowItems, 367x337).
// Pixel-matched against macOS 27.3 PrintingPrivate.framework (WorkflowItems.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 367
    implicitHeight: 337
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var workflows: []
    property int selectedIndex: -1
    property var defaultActions: ["Open in Preview", "Save as PDF…", "Save as Postscript…"]
    property int defaultActionIndex: 0

    signal addClicked()
    signal removeClicked(int selectedIndex)
    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color tableBase: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableAlt: dark ? "#292929" : "#f4f5f5"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color segDivider: dark ? "#646363" : "#b4b4b4"

    Text {
        x: 20; y: 20; width: 130
        text: "Printing Workflows:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Rectangle {
        x: 20; y: 44; width: 327; height: 155
        color: root.tableBase
        border.width: 1; border.color: root.tableBorder

        Item {
            x: 1; y: 1; width: 325; height: 153
            clip: true

            Repeater {
                model: 10
                Rectangle {
                    required property int index
                    x: 0; y: index * 16; width: 325; height: 16
                    color: (index % 2 === 1) ? root.tableAlt : root.tableBase
                }
            }

            ListView {
                anchors.fill: parent
                clip: true
                model: root.workflows
                delegate: Rectangle {
                    required property int index
                    required property var modelData
                    width: ListView.view.width; height: 16
                    color: root.selectedIndex === index ? Theme.accent.bg : "transparent"
                    Text {
                        x: 8; anchors.verticalCenter: parent.verticalCenter
                        text: String(modelData)
                        font.family: Theme.uiFont; font.pixelSize: 12
                        color: root.selectedIndex === index ? "#ffffff" : root.labelText
                    }
                    MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                }
            }
        }
    }

    // Rounded + | - NSSegmentedControl (20, 207, 49x24)
    Rectangle {
        x: 20; y: 207; width: 49; height: 24; radius: 6; color: root.btnFill

        Rectangle { x: 7.5; y: 11.5; width: 10; height: 1; color: root.btnText }
        Rectangle { x: 12; y: 7; width: 1; height: 10; color: root.btnText }
        Rectangle { x: 24; y: 5; width: 1; height: 14; color: root.segDivider }
        Rectangle { x: 31.5; y: 11.5; width: 10; height: 1; color: root.btnText }

        MouseArea { x: 0; y: 0; width: 24; height: 24; onClicked: root.addClicked() }
        MouseArea { x: 25; y: 0; width: 24; height: 24; onClicked: root.removeClicked(root.selectedIndex) }
    }

    Text {
        x: 20; y: 255; width: 94
        text: "Default Action:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Rectangle {
        x: 118; y: 251; width: 229; height: 24; radius: 6; color: root.btnFill
        Text {
            x: 12; width: parent.width - 32; anchors.verticalCenter: parent.verticalCenter
            text: root.defaultActionIndex >= 0 && root.defaultActionIndex < root.defaultActions.length
                  ? root.defaultActions[root.defaultActionIndex] : ""
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText; elide: Text.ElideRight
        }
        Canvas {
            id: chev
            x: parent.width - 19; y: 5; width: 14; height: 14
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset(); ctx.strokeStyle = root.btnText;
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { chev.requestPaint(); } }
        }
        MouseArea { anchors.fill: parent; onClicked: if (root.defaultActions.length > 0) root.defaultActionIndex = (root.defaultActionIndex + 1) % root.defaultActions.length }
    }

    Rectangle {
        x: 203; y: 293; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 281; y: 293; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.accepted() }
    }
}
