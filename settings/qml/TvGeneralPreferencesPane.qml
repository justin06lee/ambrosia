import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool checkAvailableDownloads: true
    property bool autoDownloadMovies: true
    property bool autoDownloadTvShows: true
    property bool showLibraryCheckboxes: true
    property string continueWatchingDisplay: "Still Frame"
    property string listSize: "Small"
    property int appearanceMode: -1
    property bool autoPlayNext: true
    property bool showSportsScores: true
    property string privacyLinkText: "See how your data is managed (DO NOT LOCALIZE)"

    signal privacyLinkClicked()
    signal helpClicked()
    signal cancelled()
    signal accepted()

    implicitWidth: 640
    implicitHeight: 657
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color cbOnFill: root.dark ? "#434141" : "#dbdbdb"
    readonly property color cbOffFill: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e3e2e2" : "#212121"
    readonly property color ctrlFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: root.dark ? "#474545" : "#dadada"
    readonly property color textPrimary: root.dark ? "#fafafa" : "#060606"
    readonly property color controlText: root.dark ? "#e3e3e3" : "#242424"
    readonly property color chevronInk: root.dark ? "#dedede" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component TvCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        width: 280
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: checked ? root.cbOnFill : root.cbOffFill

            Canvas {
                anchors.fill: parent
                visible: checked
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.75;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.3);
                    ctx.lineTo(6.7, 11.2);
                    ctx.lineTo(12.0, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text { x: 22; y: -0.5; text: label; color: root.controlText; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: toggled() }
    }

    component TvRadio: Item {
        property bool selected: false
        property string label: ""
        signal picked()
        width: 220
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: selected ? root.cbOnFill : root.cbOffFill
            Rectangle {
                visible: selected
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.checkInk
            }
        }

        Text { x: 22; y: -0.5; text: label; color: root.controlText; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: picked() }
    }

    component TvPopup: Rectangle {
        property string currentText: ""
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -0.5
            text: currentText
            color: root.controlText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 14
            property color ink: root.chevronInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.2, 5.2);
                ctx.lineTo(5.0, 2.4);
                ctx.lineTo(7.8, 5.2);
                ctx.moveTo(2.2, 8.8);
                ctx.lineTo(5.0, 11.6);
                ctx.lineTo(7.8, 8.8);
                ctx.stroke();
            }
        }
    }

    component TvBtn: Rectangle {
        property string label: ""
        signal clicked()
        radius: 6
        color: ma.pressed ? root.ctrlPressed : root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: -0.5; text: label; color: root.controlText; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: ma; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    // Section 1: Downloads
    TvCheck { x: 200; y: 20; checked: root.checkAvailableDownloads; label: "Always check for available downloads"; onToggled: root.checkAvailableDownloads = !root.checkAvailableDownloads }
    Text { x: 200; y: 47; text: "Automatic Downloads"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    Text {
        x: 200; y: 74; width: 400; wrapMode: Text.WordWrap
        text: "Automatically download TV shows and movies you add to your Library and purchases you make on other devices."
        color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11
    }
    TvCheck { x: 200; y: 113; width: 90; checked: root.autoDownloadMovies; label: "Movies"; onToggled: root.autoDownloadMovies = !root.autoDownloadMovies }
    TvCheck { x: 315; y: 113; width: 110; checked: root.autoDownloadTvShows; label: "TV Shows"; onToggled: root.autoDownloadTvShows = !root.autoDownloadTvShows }

    Rectangle { x: 20; y: 151.5; width: 600; height: 1; color: root.ruleColor }

    // Section 2: Show & Display
    Text { x: 20; y: 164; width: 172; horizontalAlignment: Text.AlignRight; text: "Show:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    TvCheck { x: 200; y: 164; checked: root.showLibraryCheckboxes; label: "Checkboxes in library"; onToggled: root.showLibraryCheckboxes = !root.showLibraryCheckboxes }
    Text { x: 200; y: 191; text: "Only checked items will be automatically synced."; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11 }

    Text { x: 20; y: 220; width: 172; horizontalAlignment: Text.AlignRight; text: "Continue Watching Display:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    TvPopup { x: 200; y: 214.5; width: 111.5; currentText: root.continueWatchingDisplay }
    Text {
        x: 200; y: 248; width: 400; wrapMode: Text.WordWrap
        text: "Choose the show or movie art displayed in Continue Watching. Still frame shows a paused image from what`s playing. Poster Art will show the promotional title images."
        color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11
    }

    Text { x: 20; y: 305; width: 172; horizontalAlignment: Text.AlignRight; text: "List Size:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    TvPopup { x: 200; y: 299.5; width: 96; currentText: root.listSize }

    Rectangle { x: 20; y: 332.5; width: 600; height: 1; color: root.ruleColor }

    // Section 3: Appearance
    Text { x: 20; y: 345; width: 172; horizontalAlignment: Text.AlignRight; text: "Appearance:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    TvRadio { x: 200; y: 345; selected: root.appearanceMode === 0; label: "System Appearance"; onPicked: root.appearanceMode = 0 }
    TvRadio { x: 200; y: 369; selected: root.appearanceMode === 1; label: "Light"; onPicked: root.appearanceMode = 1 }
    TvRadio { x: 200; y: 393; selected: root.appearanceMode === 2; label: "Dark"; onPicked: root.appearanceMode = 2 }

    Rectangle { x: 20; y: 419.5; width: 600; height: 1; color: root.ruleColor }

    // Section 4: Playback & Sports
    TvCheck { x: 200; y: 432; checked: root.autoPlayNext; label: "Auto-Play Next Video"; onToggled: root.autoPlayNext = !root.autoPlayNext }
    Text { x: 220; y: 458; text: "Automatically start the next episode or trailer on this device."; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11 }

    TvCheck { x: 200; y: 492; checked: root.showSportsScores; label: "Show Sports Scores"; onToggled: root.showSportsScores = !root.showSportsScores }
    Text {
        x: 220; y: 519; width: 360; wrapMode: Text.WordWrap
        text: "Show live Sports scores in the Apple TV app. This setting only affects scores shown on this device."
        color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11
    }

    Rectangle { x: 20; y: 557.5; width: 600; height: 1; color: root.ruleColor }

    Text {
        x: 220; y: 570
        text: root.privacyLinkText
        color: "#007aff"
        font.family: Theme.uiFont
        font.pixelSize: 13
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.privacyLinkClicked() }
    }

    // Footer
    Rectangle { x: 0; y: 596.5; width: root.width; height: 1; color: root.ruleColor }

    Rectangle {
        x: 20; y: 607; width: 24; height: 24; radius: 12
        color: hlpMa.pressed ? root.ctrlPressed : root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: -0.5; text: "?"; color: root.controlText; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { id: hlpMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    TvBtn { x: 476; y: 607; width: 66; height: 24; label: "Cancel"; onClicked: root.cancelled() }
    TvBtn { x: 554; y: 607; width: 66; height: 24; label: "OK"; onClicked: root.accepted() }
}
