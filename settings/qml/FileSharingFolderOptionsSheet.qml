// FileSharingFolderOptionsSheet.qml — macOS 27.3 File Sharing Shared Folder options sheet
// Nib: Sharing.appex/AFPStopWindow-win-450x186 (450x186)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 186
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string folderName: "Folder Name"
    property bool allowGuests: false
    property bool smbEncryptedOnly: false
    property bool shareAsTimeMachine: false
    property bool limitBackups: false
    property alias backupLimitGb: gbInput.text

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbChkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    component FldCheck: Item {
        id: fc
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: fc.checked ? root.cbOnFill : root.cbOffFill
            Canvas {
                id: fcCv
                anchors.fill: parent; visible: fc.checked
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = root.cbChkInk; ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6); ctx.stroke()
                }
                Connections { target: root; function onDarkChanged() { fcCv.requestPaint() } }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: fc.label
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; onClicked: fc.toggled() }
    }

    Text {
        x: 20; y: 20; width: 92.5; height: 16
        text: "Shared Folder:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 112.5; y: 20; width: 280; height: 16
        text: root.folderName
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    FldCheck {
        x: 112.5; y: 44; width: 160
        label: "Allow guest users"
        checked: root.allowGuests
        onToggled: root.allowGuests = !root.allowGuests
    }
    FldCheck {
        x: 112.5; y: 66; width: 265
        label: "Only allow SMB encrypted connections"
        checked: root.smbEncryptedOnly
        onToggled: root.smbEncryptedOnly = !root.smbEncryptedOnly
    }
    FldCheck {
        x: 112.5; y: 88; width: 295
        label: "Share as a Time Machine backup destination"
        checked: root.shareAsTimeMachine
        onToggled: root.shareAsTimeMachine = !root.shareAsTimeMachine
    }
    FldCheck {
        x: 132.5; y: 110; width: 124
        label: "Limit backups to"
        checked: root.limitBackups
        onToggled: root.limitBackups = !root.limitBackups
    }

    Rectangle {
        x: 258; y: 105; width: 42; height: 26; radius: 6
        color: root.fieldFill; border.color: root.fieldBorder; border.width: 1
        TextInput {
            id: gbInput
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk; clip: true
        }
    }
    Text {
        x: 303; y: 110; width: 30; height: 16
        text: "GB"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 290; y: 142; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 368; y: 142; width: 62; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}
