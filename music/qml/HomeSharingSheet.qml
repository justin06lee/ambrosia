import QtQuick
import QtQuick.Effects
import Ambrosia
import Music

// File ▸ Home Sharing Settings…, pixel-matched to macOS 26 Music's
// HomeSharingServerSettings.nib (352×183 pt modal sheet).
Item {
    id: sheet

    property bool activeControls: true
    property alias cardItem: card

    property string libraryName: "My Library"
    property bool copyMusic: true
    property bool copyMovies: true
    property bool copyTvShows: true
    property bool copyAudiobooks: true
    property bool copyApps: true

    signal confirmed(var prefs)

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color checkUnchecked: Theme.dark ? "#343434" : "#e6e6e6"
    readonly property color checkChecked: activeControls
        ? "#017aff"
        : (Theme.dark ? "#3e3e3e" : "#dbdbdb")
    readonly property color checkTick: activeControls
        ? "#ffffff"
        : (Theme.dark ? "#dfdfdf" : "#272727")
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#dddddd" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#242424"

    function open(name) {
        libraryName = name && name.length > 0 ? name : "My Library";
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    component CheckBoxRow: Item {
        id: cb
        property bool checked: true
        property string label: ""
        signal toggled()
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: cb.checked ? sheet.checkChecked : sheet.checkUnchecked
            Canvas {
                visible: cb.checked
                anchors.fill: parent
                property color tickColor: sheet.checkTick
                onTickColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = tickColor;
                    ctx.lineWidth = 1.8;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.2, 8.2);
                    ctx.lineTo(6.9, 11.0);
                    ctx.lineTo(11.9, 5.2);
                    ctx.stroke();
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            verticalAlignment: Text.AlignVCenter
            text: cb.label
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: cb.toggled() }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 352
        height: 183
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // Prompt heading
        Text {
            x: 32; y: 20; width: 310
            text: "Automatically copy new purchases from “" + sheet.libraryName + "” for:"
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Left column: Music, Movies, TV Shows
        CheckBoxRow {
            x: 41; y: 54; width: 95
            label: "Music"
            checked: sheet.copyMusic
            onToggled: sheet.copyMusic = !sheet.copyMusic
        }
        CheckBoxRow {
            x: 41; y: 76.5; width: 95
            label: "Movies"
            checked: sheet.copyMovies
            onToggled: sheet.copyMovies = !sheet.copyMovies
        }
        CheckBoxRow {
            x: 41; y: 100.5; width: 110
            label: "TV Shows"
            checked: sheet.copyTvShows
            onToggled: sheet.copyTvShows = !sheet.copyTvShows
        }

        // Right column: Audiobooks, Apps
        CheckBoxRow {
            x: 184.5; y: 53; width: 120
            label: "Audiobooks"
            checked: sheet.copyAudiobooks
            onToggled: sheet.copyAudiobooks = !sheet.copyAudiobooks
        }
        CheckBoxRow {
            x: 184.5; y: 77; width: 100
            label: "Apps"
            checked: sheet.copyApps
            onToggled: sheet.copyApps = !sheet.copyApps
        }

        // Bottom buttons: Cancel & OK
        Rectangle {
            x: 180; y: 150; width: 70; height: 24; radius: 6.5
            color: cancelMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        Rectangle {
            x: 262; y: 150; width: 70; height: 24; radius: 6.5
            color: okMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                text: "OK"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa; anchors.fill: parent
                onClicked: {
                    sheet.confirmed({
                        music: sheet.copyMusic,
                        movies: sheet.copyMovies,
                        tvShows: sheet.copyTvShows,
                        audiobooks: sheet.copyAudiobooks,
                        apps: sheet.copyApps
                    });
                    sheet.dismiss();
                }
            }
        }
    }
}
