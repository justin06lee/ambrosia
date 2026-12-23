import QtQuick
import Ambrosia

// ColorSync Profiles split-pane inspector, pixel-matched to macOS 27.3 Golden Gate
// ColorSync Utility Profiles.nib (584×397 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 584
    implicitHeight: 397
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string profileName: ""
    property string profilePath: ""
    property string profileClass: ""
    property string profileSpace: ""
    property string profilePcs: ""
    property string profileVersion: ""
    property string profileCreated: ""
    property string profileSize: ""

    signal openClicked()
    signal helpClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color hdrInk: dark ? "#ffffff" : "#272727"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerLine: dark ? "#383838" : "#e5e5e5"
    readonly property color headerSub: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    // Left profile outline table (0,0 261×397)
    Rectangle {
        x: 0; y: 0; width: 261; height: 397
        color: root.tableBg
        border.width: 1; border.color: root.tableBorder
        clip: true

        Rectangle {
            x: 1; y: 1; width: 259; height: 27; color: root.tableBg
            Text {
                x: 19; y: 0; height: 27; text: "Profile"
                color: root.hdrInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
            Canvas {
                id: profSortChev
                x: 243; y: 8; width: 10; height: 11
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = root.dark ? "#c4c4c4" : "#555555"; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(2, 4); ctx.lineTo(5, 1); ctx.lineTo(8, 4); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(2, 7); ctx.lineTo(5, 10); ctx.lineTo(8, 7); ctx.stroke()
                }
            }
        }
        Rectangle { x: 1; y: 28; width: 259; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 259; height: 0.5; color: root.headerSub }
    }

    // Right metadata fields
    readonly property var metaRows: [
        { y: 20,  label: "Name:",    val: root.profileName,    w: 230 },
        { y: 35,  label: "Path:",    val: root.profilePath,    w: 175 },
        { y: 50,  label: "Class:",   val: root.profileClass,   w: 230 },
        { y: 65,  label: "Space:",   val: root.profileSpace,   w: 230 },
        { y: 80,  label: "PCS:",     val: root.profilePcs,     w: 230 },
        { y: 95,  label: "Version:", val: root.profileVersion, w: 230 },
        { y: 110, label: "Created:", val: root.profileCreated, w: 230 },
        { y: 125, label: "Size:",    val: root.profileSize,    w: 230 },
        { y: 147, label: "Lab Plot:",val: "",                  w: 230 }
    ]

    Repeater {
        model: root.metaRows
        Item {
            y: modelData.y; width: 584; height: 14
            Text {
                x: 280; y: 0; width: 48.5; height: 14
                text: modelData.label; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 11
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 336.5; y: 0; width: modelData.w; height: 14
                text: modelData.val; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
                verticalAlignment: Text.AlignVCenter; elide: Text.ElideMiddle
            }
        }
    }

    Rectangle {
        x: 515.5; y: 32; width: 48.5; height: 20; radius: 5; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Open"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.openClicked() }
    }

    Rectangle {
        x: 540; y: 353; width: 24; height: 24; radius: 12; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
}
