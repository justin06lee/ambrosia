import QtQuick
import Ambrosia

// Notes Smart Folder composer sheet (718x330 pt, measured offscreen from
// macOS 27.3 Notes.app FolderComposerViewController.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property string folderName: "New Smart Folder"
    property bool makeSmart: false
    property string matchMode: "all"
    property bool activeControls: true

    signal accepted(string name, bool smart, string matchMode)
    signal cancelled()

    implicitWidth: 718
    implicitHeight: 330
    width: implicitWidth
    height: implicitHeight

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ink: dark ? "#e5e5e5" : "#303030"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#383636" : "#d9d9d9"
    readonly property color divider: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#454343" : "#dcdcdc"
    readonly property color chkOn: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#434141" : "#dbdbdb")
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 20; y: 20
            text: "New Folder"
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            renderType: Text.NativeRendering
        }

        Text {
            x: 20; y: 56
            text: "Name:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        // Folder name field (70.5, 51, 628.5x26, r=6)
        Rectangle {
            x: 70.5; y: 51
            width: 628.5; height: 26
            radius: 6
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldRim
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: root.folderName
                onTextEdited: root.folderName = text
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
                clip: true
            }
        }

        // Make into Smart Folder checkbox (20, 92)
        Item {
            x: 20; y: 92; width: 220; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4
                color: root.makeSmart ? root.chkOn : root.chkOff
                Canvas {
                    visible: root.makeSmart; anchors.fill: parent
                    property color g: root.chkGlyph; onGChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d"); c.clearRect(0, 0, width, height);
                        c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                    }
                }
            }
            Text {
                x: 22; y: 0
                text: "Make into Smart Folder"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: root.makeSmart = !root.makeSmart }
        }

        Text {
            x: 40; y: 110
            text: "Organize using tags and other filters."
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        // Upper divider (20, 141.5, 678x1)
        Rectangle { x: 20; y: 141.5; width: 678; height: 1; color: root.divider }

        Text {
            x: 20; y: 163
            text: "Include notes matching"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        // all / any popup (169.5, 159, 69x24, r=6)
        Rectangle {
            x: 169.5; y: 159; width: 69; height: 24; radius: 6
            color: popMa.pressed ? root.btnPressed : root.btnBg
            Text {
                x: 11; anchors.verticalCenter: parent.verticalCenter
                text: root.matchMode
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            Canvas {
                x: parent.width - 17; y: 6; width: 9; height: 12
                property color s: root.ink; onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); c.clearRect(0, 0, width, height);
                    c.strokeStyle = s; c.lineWidth = 1.4; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(1.5, 4.2); c.lineTo(4.5, 1.4); c.lineTo(7.5, 4.2);
                    c.moveTo(1.5, 7.8); c.lineTo(4.5, 10.6); c.lineTo(7.5, 7.8);
                    c.stroke();
                }
            }
            MouseArea { id: popMa; anchors.fill: parent; onClicked: root.matchMode = (root.matchMode === "all" ? "any" : "all") }
        }

        Text {
            x: 246.5; y: 163
            text: "of the following filters:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        // Lower divider (20, 198.5, 678x1)
        Rectangle { x: 20; y: 198.5; width: 678; height: 1; color: root.divider }

        Rectangle {
            x: 530; y: 286; width: 80; height: 24; radius: 6
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }

        Rectangle {
            x: 618; y: 286; width: 80; height: 24; radius: 6
            color: okMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "OK"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.folderName, root.makeSmart, root.matchMode) }
        }
    }
}
