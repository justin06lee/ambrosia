import QtQuick
import QtQuick.Effects
import Ambrosia

// File ▸ Home Sharing Settings…, pixel-matched to macOS 27.3 Music's
// HomeSharingServerSettings.nib (352×183 pt modal sheet).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: true
    property alias cardItem: card
    implicitWidth: 352
    implicitHeight: 183

    property string libraryName: qsTr("My Library")
    property bool copyMusic: true
    property bool copyMovies: true
    property bool copyTvShows: true
    property bool copyAudiobooks: true
    property bool copyApps: true

    signal confirmed(var prefs)

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color checkUnchecked: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkChecked: activeControls
        ? "#017aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkTick: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(name) {
        libraryName = name && name.length > 0 ? name : qsTr("My Library");
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    anchors.fill: parent
    visible: false
    z: 45

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        visible: !sheet.matchNib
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
            anchors.left: parent.left; y: 0; width: 16; height: 16; radius: 4.5
            color: cb.checked ? sheet.checkChecked : sheet.checkUnchecked
            Canvas {
                visible: cb.checked
                anchors.fill: parent
                property color tickColor: sheet.checkTick
                onTickColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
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
            anchors.left: parent.left; anchors.leftMargin: 22; y: 0.5; height: 16
            verticalAlignment: Text.AlignVCenter
            text: cb.label
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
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
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // Prompt heading (hidden in bare nib state where NSTextField is unset)
        Text {
            visible: !sheet.matchNib
            anchors.left: parent.left; anchors.leftMargin: 20; y: 14; width: 312
            wrapMode: Text.WordWrap
            text: qsTr("Automatically copy new purchases from “%1” for:").arg(sheet.libraryName)
            textFormat: Text.PlainText
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Left column: Music, Movies, TV Shows
        CheckBoxRow {
            anchors.left: parent.left; anchors.leftMargin: 41; y: 54; width: 95
            label: qsTr("Music")
            checked: sheet.copyMusic
            onToggled: sheet.copyMusic = !sheet.copyMusic
        }
        CheckBoxRow {
            anchors.left: parent.left; anchors.leftMargin: 41; y: 76.5; width: 95
            label: qsTr("Movies")
            checked: sheet.copyMovies
            onToggled: sheet.copyMovies = !sheet.copyMovies
        }
        CheckBoxRow {
            anchors.left: parent.left; anchors.leftMargin: 41; y: 100.5; width: 110
            label: qsTr("TV Shows")
            checked: sheet.copyTvShows
            onToggled: sheet.copyTvShows = !sheet.copyTvShows
        }

        // Right column: Audiobooks, Apps
        CheckBoxRow {
            anchors.left: parent.left; anchors.leftMargin: 184.5; y: 53; width: 120
            label: qsTr("Audiobooks")
            checked: sheet.copyAudiobooks
            onToggled: sheet.copyAudiobooks = !sheet.copyAudiobooks
        }
        CheckBoxRow {
            anchors.left: parent.left; anchors.leftMargin: 184.5; y: 77; width: 100
            label: qsTr("Apps")
            checked: sheet.copyApps
            onToggled: sheet.copyApps = !sheet.copyApps
        }

        // Bottom buttons: Cancel & OK
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 180; y: 150; width: 70; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 262; y: 150; width: 70; height: 24; radius: 7
            color: okMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? 500 : 400
                font.variableAxes: ({ opsz: 13 })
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
    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}
