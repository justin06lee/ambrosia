// MediaSharingPlaylistsSheet.qml — macOS 27.3 Golden Gate Media Sharing Playlist Options sheet
// Nib: AMPSharing.framework/SharingPrefsExtension.appex/PlaylistOptionsSheetView.nib (416x312)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 416
    implicitHeight: 312
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool requirePassword: true
    property alias password: pwdInput.text
    // -1 = unselected (matches nib initial state), 0 = all media, 1 = selected playlists
    property int shareScope: -1
    property var playlistsModel: []
    property int selectedIndex: -1

    signal cancelClicked()
    signal okClicked()

    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbChkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"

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
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.cbChkInk
                ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { reqChk.requestPaint() } }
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
            Accessible.passwordEdit: true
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
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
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
