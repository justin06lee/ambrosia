import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool syncCloudLibrary: false
    property bool automaticDownloads: false
    property bool checkAvailableDownloads: true
    property bool showAppleMusic: false
    property bool showItunesStore: false
    property bool showStarRatings: false
    property bool showSongsCheckboxes: true
    property string listSize: "Small"
    property bool notifySongChanges: false
    property string privacyLinkText: "See how your data is managed (DO NOT LOCALIZE)"

    signal privacyLinkClicked()
    signal helpClicked()
    signal cancelled()
    signal accepted()

    implicitWidth: 537
    implicitHeight: 448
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

    component GenCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        width: 310
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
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

        Text {
            x: 22
            y: -0.5
            text: label
            color: root.controlText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: toggled()
        }
    }

    component GenBtn: Rectangle {
        property string label: ""
        signal clicked()
        radius: 6
        color: ma.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -0.5
            text: label
            color: root.controlText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    // Library section
    Text { x: 18; y: 20; width: 154; horizontalAlignment: Text.AlignRight; text: "Library:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    GenCheck { x: 180; y: 20; checked: root.syncCloudLibrary; label: "Sync Cloud Music Library"; onToggled: root.syncCloudLibrary = !root.syncCloudLibrary }
    Text {
        x: 200; y: 44; width: 317; wrapMode: Text.WordWrap
        text: "Show all the music you’ve added, purchased, and uploaded. The music on this computer will appear on your other devices after syncing with the cloud."
        color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11
    }

    GenCheck { x: 180; y: 94; checked: root.automaticDownloads; label: "Automatic Downloads"; onToggled: root.automaticDownloads = !root.automaticDownloads }
    Text {
        x: 200; y: 118; width: 317; wrapMode: Text.WordWrap
        text: "Automatically download music when added to your Library so you can play it offline."
        color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11
    }

    GenCheck { x: 180; y: 154; checked: root.checkAvailableDownloads; label: "Always check for available downloads"; onToggled: root.checkAvailableDownloads = !root.checkAvailableDownloads }

    Rectangle { x: 20; y: 177.5; width: 497; height: 1; color: root.ruleColor }

    // Show section
    Text { x: 18; y: 188; width: 154; horizontalAlignment: Text.AlignRight; text: "Show:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    GenCheck { x: 180; y: 188; checked: root.showAppleMusic; label: "Apple Music"; onToggled: root.showAppleMusic = !root.showAppleMusic }

    Text { x: 18; y: 214; width: 154; horizontalAlignment: Text.AlignRight; text: "Show:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    GenCheck { x: 180; y: 214; checked: root.showItunesStore; label: "iTunes Store"; onToggled: root.showItunesStore = !root.showItunesStore }

    Text { x: 18; y: 240; width: 154; horizontalAlignment: Text.AlignRight; text: "Show:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    GenCheck { x: 180; y: 240; checked: root.showStarRatings; label: "Star ratings"; onToggled: root.showStarRatings = !root.showStarRatings }

    GenCheck { x: 180; y: 266; checked: root.showSongsCheckboxes; label: "Songs list checkboxes"; onToggled: root.showSongsCheckboxes = !root.showSongsCheckboxes }

    Text { x: 18; y: 295; width: 154; horizontalAlignment: Text.AlignRight; text: "List Size:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    Rectangle {
        x: 180
        y: 289.5
        width: 96
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -0.5
            text: root.listSize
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

    Rectangle { x: 20; y: 319.5; width: 497; height: 1; color: root.ruleColor }

    // Notifications
    Text { x: 18; y: 330; width: 154; horizontalAlignment: Text.AlignRight; text: "Notifications:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 13 }
    GenCheck { x: 180; y: 330; checked: root.notifySongChanges; label: "When song changes"; onToggled: root.notifySongChanges = !root.notifySongChanges }

    Rectangle { x: 20; y: 354.5; width: 517; height: 1; color: root.ruleColor }

    Text {
        x: 200
        y: 364
        text: root.privacyLinkText
        color: "#007aff"
        font.family: Theme.uiFont
        font.pixelSize: 13

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.privacyLinkClicked()
        }
    }

    // Footer
    Rectangle { x: 0; y: 387.5; width: root.width; height: 1; color: root.ruleColor }

    Rectangle {
        x: 20; y: 401; width: 24; height: 24; radius: 12
        color: hlpMa.pressed ? root.ctrlPressed : root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: -0.5; text: "?"; color: root.controlText; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { id: hlpMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    GenBtn { x: 373; y: 401; width: 66; height: 24; label: "Cancel"; onClicked: root.cancelled() }
    GenBtn { x: 451; y: 401; width: 66; height: 24; label: "OK"; onClicked: root.accepted() }
}
