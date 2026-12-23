import QtQuick
import Ambrosia

// Archive Utility Settings pane (SettingsWindow-win-461x268, 476x289).
// Pixel-matched against macOS 27.3 Golden Gate Archive Utility.app (SettingsWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 476
    implicitHeight: 289
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property int saveExpandedIndex: 0
    property int afterExpandingIndex: 1
    property bool revealExpanded: false
    property bool keepExpanding: false
    property int saveArchiveIndex: 0
    property int archiveFormatIndex: 0
    property int afterArchivingIndex: 0
    property bool revealArchive: false

    readonly property var saveExpandedOptions: ["into same directory as archive", "into…"]
    readonly property var afterExpandingOptions: ["leave archive alone", "move archive to Trash", "delete archive", "move archive to…"]
    readonly property var saveArchiveOptions: ["into same directory as files being archived", "into…"]
    readonly property var archiveFormatOptions: ["compressed archive", "regular archive", "Zip archive", "Apple Archive", "Apple Encrypted Archive"]
    readonly property var afterArchivingOptions: ["leave files alone", "move files to Trash", "delete files archived", "moves files to…"]

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlText: dark ? "#e5e5e5" : "#262626"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popText: dark ? "#e5e5e5" : "#303030"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#424141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color divColor: dark ? "#3f3d3d" : "#e5e5e5"

    component PopUp: Rectangle {
        id: pop
        property string text: ""
        signal cycled()
        height: 24; radius: 7; color: root.popFill
        Text {
            x: 12; width: parent.width - 30; anchors.verticalCenter: parent.verticalCenter
            text: pop.text; font.family: Theme.uiFont; font.pixelSize: 13; color: root.popText
            elide: Text.ElideRight
        }
        Canvas {
            id: popChev
            x: parent.width - 19; y: 5; width: 12; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popText.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8); ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; onClicked: pop.cycled() }
    }

    component CheckRow: Item {
        id: chk
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16; width: 260
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: chk.checked ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: chkCv
                anchors.fill: parent; visible: chk.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke();
                }
            }
        }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: chk.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: chk.toggled() }
    }

    Text { x: 18; y: 24; width: 127; horizontalAlignment: Text.AlignRight; text: "Save expanded files:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    PopUp { x: 153; y: 20; width: 229.5; text: root.saveExpandedOptions[root.saveExpandedIndex]; onCycled: root.saveExpandedIndex = (root.saveExpandedIndex + 1) % root.saveExpandedOptions.length }

    Text { x: 18; y: 58; width: 127; horizontalAlignment: Text.AlignRight; text: "After expanding:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    PopUp { x: 153; y: 54; width: 180.5; text: root.afterExpandingOptions[root.afterExpandingIndex]; onCycled: root.afterExpandingIndex = (root.afterExpandingIndex + 1) % root.afterExpandingOptions.length }

    CheckRow { x: 153; y: 86; label: "Reveal expanded item(s) in Finder"; checked: root.revealExpanded; onToggled: root.revealExpanded = !root.revealExpanded }
    CheckRow { x: 153; y: 108; label: "Keep expanding if possible"; checked: root.keepExpanding; onToggled: root.keepExpanding = !root.keepExpanding }

    Rectangle { x: 0; y: 131.5; width: 476; height: 1; color: root.divColor }

    Text { x: 18; y: 157; width: 127; horizontalAlignment: Text.AlignRight; text: "Save archives:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    PopUp { x: 153; y: 153; width: 303; text: root.saveArchiveOptions[root.saveArchiveIndex]; onCycled: root.saveArchiveIndex = (root.saveArchiveIndex + 1) % root.saveArchiveOptions.length }

    Text { x: 18; y: 191; width: 127; horizontalAlignment: Text.AlignRight; text: "Use archive format:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    PopUp { x: 153; y: 187; width: 197; text: root.archiveFormatOptions[root.archiveFormatIndex]; onCycled: root.archiveFormatIndex = (root.archiveFormatIndex + 1) % root.archiveFormatOptions.length }

    Text { x: 18; y: 225; width: 127; horizontalAlignment: Text.AlignRight; text: "After archiving:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    PopUp { x: 153; y: 221; width: 169.5; text: root.afterArchivingOptions[root.afterArchivingIndex]; onCycled: root.afterArchivingIndex = (root.afterArchivingIndex + 1) % root.afterArchivingOptions.length }

    CheckRow { x: 153; y: 253; label: "Reveal archive in Finder"; checked: root.revealArchive; onToggled: root.revealArchive = !root.revealArchive }
}
