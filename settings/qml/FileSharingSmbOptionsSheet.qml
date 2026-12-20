// FileSharingSmbOptionsSheet.qml — macOS 27.3 File Sharing SMB & Windows File Sharing options sheet
// Nib: Sharing.appex/AFPStopWindow-win-409x351 (409x351)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 409
    implicitHeight: 351
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool shareUsingSmb: false
    property var accountsModel: []
    signal helpClicked()
    signal doneClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: dark ? "#e3e3e3" : "#262626"
    readonly property color hdrInk: dark ? "#ffffff" : "#272727"
    readonly property color btnInk: dark ? "#e5e5e5" : "#222222"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color cbOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color cbOnFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color cbChkInk: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellAlt: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color wellBorder: dark ? "#3a3a3a" : "#e9e9e9"
    readonly property color hdrSep: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color colSep: dark ? "#454545" : "#e5e5e5"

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
            Connections { target: root; function onDarkChanged() { smbChk.requestPaint() } }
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
        Rectangle { x: 1; y: 29; width: 347; height: 0.5; color: root.dark ? "#323232" : "#e9e9e9" }

        Item {
            x: 1; y: 29; width: 347; height: 96
            clip: true
            Repeater {
                model: 5
                Rectangle {
                    x: 0
                    y: index === 0 ? 0.5 : index * 20
                    width: 347
                    height: index === 0 ? 19.5 : 20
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
