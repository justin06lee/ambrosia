// MediaSharingPlaylistsSheet.qml — macOS 26 Media Sharing Playlist Options sheet
// Nib: SharingPrefsExtension.appex/PlaylistOptionsSheetView-view-416x312 (416x312)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 416
    implicitHeight: 312
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool requirePassword: true
    property alias password: pwdInput.text
    // -1 = unselected (matches nib initial state), 0 = all media, 1 = selected playlists
    property int shareScope: -1
    property var playlistsModel: []
    property int selectedIndex: -1

    signal cancelClicked()
    signal okClicked()

    readonly property color ctrlInk: Theme.dark ? "#dddddd" : "#262626"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color cbOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbChkInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color wellFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#e5e5e5"

    // require password checkbox + secure text field
    Rectangle {
        x: 20; y: 24; width: 16; height: 16; radius: 4.5
        color: root.requirePassword ? root.cbOnFill : root.cbOffFill
        Canvas {
            id: reqChk
            anchors.fill: parent
            visible: root.requirePassword
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.cbChkInk
                ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { reqChk.requestPaint() } }
        }
    }
    Text {
        x: 42; y: 24; height: 16
        text: "require password"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ctrlInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea {
        x: 20; y: 22; width: 130; height: 20
        onClicked: { root.requirePassword = !root.requirePassword; reqChk.requestPaint() }
    }

    Rectangle {
        x: 153.5; y: 19; width: 243.5; height: 26; radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1
        TextInput {
            id: pwdInput
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            enabled: root.requirePassword
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlInk
            clip: true
        }
    }

    // Radio 0: share all media
    Rectangle {
        x: 20; y: 72; width: 16; height: 16; radius: 8
        color: root.shareScope === 0 ? root.cbOnFill : root.cbOffFill
        Rectangle {
            visible: root.shareScope === 0
            anchors.centerIn: parent
            width: 5.5; height: 5.5; radius: 2.75
            color: root.cbChkInk
        }
    }
    Text {
        x: 42; y: 72; height: 16
        text: "share all media"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ctrlInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea { x: 20; y: 70; width: 140; height: 20; onClicked: root.shareScope = 0 }

    // Radio 1: share selected playlists
    Rectangle {
        x: 20; y: 92; width: 16; height: 16; radius: 8
        color: root.shareScope === 1 ? root.cbOnFill : root.cbOffFill
        Rectangle {
            visible: root.shareScope === 1
            anchors.centerIn: parent
            width: 5.5; height: 5.5; radius: 2.75
            color: root.cbChkInk
        }
    }
    Text {
        x: 42; y: 92; height: 16
        text: "share selected playlists"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ctrlInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea { x: 20; y: 90; width: 180; height: 20; onClicked: root.shareScope = 1 }

    // Playlists table well
    Rectangle {
        x: 20; y: 116; width: 376; height: 132
        color: root.wellFill
        border.color: root.wellBorder
        border.width: 1

        ListView {
            anchors.fill: parent; anchors.margins: 1
            clip: true
            model: root.playlistsModel
            delegate: Rectangle {
                width: ListView.view.width; height: 24
                color: index === root.selectedIndex ? (Theme.dark ? "#2c5aa0" : "#0063e1") : "transparent"
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont; font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.ctrlInk
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
            }
        }
    }

    Rectangle {
        x: 228; y: 268; width: 78; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 318; y: 268; width: 78; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}
