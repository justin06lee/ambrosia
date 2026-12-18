// FileSharingSmbOptionsSheet.qml — macOS 26 File Sharing SMB & Windows File Sharing options sheet
// Nib: SharingPrefsExtension.appex/AFPStopWindow-win-409x346 (409x351)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 409
    implicitHeight: 351
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool shareUsingSmb: false
    property var accountsModel: []
    signal helpClicked()
    signal doneClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: Theme.dark ? "#dddddd" : "#262626"
    readonly property color hdrInk: Theme.dark ? "#ffffff" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color cbOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbChkInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color wellFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellAlt: Theme.dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color hdrSep: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color colSep: Theme.dark ? "#424242" : "#e5e5e5"

    Rectangle {
        x: 20; y: 20; width: 16; height: 16; radius: 4.5
        color: root.shareUsingSmb ? root.cbOnFill : root.cbOffFill
        Canvas {
            id: smbChk
            anchors.fill: parent; visible: root.shareUsingSmb
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = root.cbChkInk; ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6); ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { smbChk.requestPaint() } }
        }
    }
    Text {
        x: 42; y: 20; height: 16
        text: "Share files and folders using SMB"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ctrlInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea {
        x: 20; y: 18; width: 230; height: 20
        onClicked: { root.shareUsingSmb = !root.shareUsingSmb; smbChk.requestPaint() }
    }

    Text {
        x: 39; y: 44; width: 200; height: 14
        text: "Number of users connected:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 39; y: 78; width: 200; height: 16
        text: "Windows File Sharing:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 39; y: 98; width: 335
        text: "Sharing files with some Windows computers requires storing the user’s account password on this computer in a less secure manner. When you enable Windows sharing for a user account, you must enter the password for that account."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        wrapMode: Text.WordWrap
        lineHeight: 1.07
    }

    // 20pt striped On | Account table well (40, 162, 349x126)
    Rectangle {
        x: 40; y: 162; width: 349; height: 126
        color: root.wellFill
        border.color: root.wellBorder
        border.width: 1
        clip: true

        // Column dividers at window x=91, 352 -> local x=51, 312
        Rectangle { x: 51; y: 7; width: 1; height: 16; color: root.colSep }
        Rectangle { x: 312; y: 7; width: 1; height: 16; color: root.colSep }
        Text {
            x: 19; y: 7; height: 16
            text: "On"
            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
            color: root.hdrInk
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            x: 61; y: 7; height: 16
            text: "Account"
            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
            color: root.hdrInk
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle { x: 1; y: 28; width: 347; height: 1; color: root.hdrSep }
        Rectangle { visible: Theme.dark; x: 1; y: 29; width: 347; height: 0.5; color: "#2e2e2e" }

        Item {
            x: 1; y: 29; width: 347; height: 96
            clip: true
            Repeater {
                model: 5
                Rectangle {
                    x: 0
                    y: (index === 0 && Theme.dark) ? 0.5 : index * 20
                    width: 347
                    height: (index === 0 && Theme.dark) ? 19.5 : 20
                    color: (index % 2 === 1) ? root.wellAlt : root.wellFill
                }
            }
        }
    }

    // Help circle button (22, 308, 24x24)
    Rectangle {
        x: 22; y: 308; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "?"; font.family: Theme.uiFont; font.pixelSize: 14; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 333; y: 307; width: 56; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Done"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked() }
    }
}
