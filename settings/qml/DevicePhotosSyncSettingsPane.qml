import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 SharingPrefsExtension.appex DeviceSettingsPhotos.nib (700x1111).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool syncEnabled: true
    property string sourceText: "Photos"
    property int syncMode: -1
    property bool onlyFavorites: true
    property bool includeVideos: true
    property bool autoIncludeRecent: true
    property string recentWindowText: "Last week"
    property bool includeFullRes: true
    property int activeTab: 0
    property bool busy: true

    signal sourceClicked()
    signal recentWindowClicked()

    implicitWidth: 700
    implicitHeight: 1111

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color chkFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPress: dark ? "#464444" : "#dcdcdc"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color boxFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color boxBorder: dark ? "#454343" : "#ececec"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    component CheckRow: Item {
        id: cr
        property bool checked: true
        property string label: ""
        signal toggled(bool value)
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 4
            color: cr.checked ? root.chkFill : root.chkOff
            Canvas {
                id: cm
                visible: cr.checked
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkMark;
                    ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8);
                    ctx.stroke();
                }
                Connections { target: root; function onDarkChanged() { cm.requestPaint(); } }
            }
        }
        Text {
            x: 22; y: 0; height: 16; text: cr.label
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ink
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { cr.checked = !cr.checked; cr.toggled(cr.checked); }
        }
    }

    component PopupBtn: Rectangle {
        id: pb
        property string label: ""
        signal clicked()
        height: 24; radius: 6
        color: pMa.pressed ? root.ctrlPress : root.ctrlFill
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: pb.label
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        Canvas {
            id: chev
            x: parent.width - 19; y: 5; width: 14; height: 14
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.ctrlInk;
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.0, 5.4); ctx.lineTo(7.0, 2.4); ctx.lineTo(10.0, 5.4);
                ctx.moveTo(4.0, 8.8); ctx.lineTo(7.0, 11.8); ctx.lineTo(10.0, 8.8);
                ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { chev.requestPaint(); } }
        }
        MouseArea { id: pMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pb.clicked() }
    }

    // Header row: Sync photos from popup + spinner
    CheckRow {
        x: 20; y: 21; width: 222.5
        checked: root.syncEnabled
        label: "Sync photos to your device from:"
        onToggled: function(v) { root.syncEnabled = v; }
    }
    PopupBtn {
        x: 246.5; y: 17; width: 142.5
        label: root.sourceText
        onClicked: root.sourceClicked()
    }
    Canvas {
        id: spinCanvas
        visible: root.busy
        x: 664; y: 20; width: 16; height: 16
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            var shades = root.dark
                ? ["#605f5f", "#585757", "#525050", "#494747", "#424040", "#3a3838", "#333131", "#2b2929"]
                : ["#b9b9b9", "#c2c2c2", "#cacaca", "#d3d3d3", "#dcdcdc", "#e5e5e5", "#eeeeee", "#f7f7f7"];
            ctx.lineWidth = 1.6; ctx.lineCap = "round";
            for (var i = 0; i < 8; i++) {
                var ang = -Math.PI / 2 - i * (Math.PI / 4);
                ctx.strokeStyle = shades[i];
                ctx.beginPath();
                ctx.moveTo(8 + Math.cos(ang) * 3.4, 8 + Math.sin(ang) * 3.4);
                ctx.lineTo(8 + Math.cos(ang) * 6.8, 8 + Math.sin(ang) * 6.8);
                ctx.stroke();
            }
        }
        Connections { target: root; function onDarkChanged() { spinCanvas.requestPaint(); } }
    }

    Text {
        x: 20; y: 51; width: 640
        text: "You can choose which photos from your computer are copied to your iPhone. Photos from the Camera Roll of your iPhone can be imported separately into Photos or Image Capture."
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.ink
        wrapMode: Text.WordWrap
        lineHeight: 14; lineHeightMode: Text.FixedHeight
    }

    // Sync: radio group
    Text {
        x: 0; y: 120; width: 139; height: 16
        text: "Sync:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.ink
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Repeater {
        model: [
            { y: 120, txt: "All photos and albums" },
            { y: 141, txt: "Selected albums" }
        ]
        delegate: Item {
            required property int index
            required property var modelData
            x: 150; y: modelData.y; width: 220; height: 16
            Rectangle {
                width: 16; height: 16; radius: 8
                color: (root.syncMode === index) ? root.chkFill : root.chkOff
                Rectangle {
                    visible: root.syncMode === index
                    anchors.centerIn: parent; width: 6; height: 6; radius: 3
                    color: root.chkMark
                }
            }
            Text {
                x: 22; y: 0; height: 16; text: modelData.txt
                font.family: Theme.uiFont; font.pixelSize: 13; color: root.ink
                verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.syncMode = index }
        }
    }

    // Options: checkboxes + popup + footnote
    Text {
        x: 0; y: 187; width: 139; height: 16
        text: "Options:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.ink
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    CheckRow { x: 150; y: 187; width: 160; checked: root.onlyFavorites; label: "Only favorites"; onToggled: function(v) { root.onlyFavorites = v; } }
    CheckRow { x: 150; y: 208; width: 160; checked: root.includeVideos; label: "Include videos"; onToggled: function(v) { root.includeVideos = v; } }
    CheckRow { x: 150; y: 233; width: 235; checked: root.autoIncludeRecent; label: "Automatically include photos from:"; onToggled: function(v) { root.autoIncludeRecent = v; } }
    PopupBtn { x: 390.5; y: 229; width: 134; label: root.recentWindowText; onClicked: root.recentWindowClicked() }
    CheckRow { x: 150; y: 258; width: 240; checked: root.includeFullRes; label: "Include full-resolution photos"; onToggled: function(v) { root.includeFullRes = v; } }

    Text {
        x: 170; y: 274; width: 510
        text: "Copy full-resolution versions of your photos into the Photos folder on your iPod, which you can access after enabling disk use."
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.ink
        wrapMode: Text.WordWrap
        lineHeight: 14; lineHeightMode: Text.FixedHeight
    }

    // TabView box (20, 332, 660x719 r=6)
    Rectangle {
        x: 20; y: 332; width: 660; height: 719; radius: 6
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
    }

    // Top-centered NSTabViewSegmentedControl (241, 320.5, 218x24 r=6)
    Rectangle {
        x: 241; y: 320.5; width: 218; height: 24; radius: 6
        color: root.ctrlFill
        Repeater {
            model: ["", "People", "Folders"]
            delegate: Item {
                required property int index
                required property string modelData
                x: 2 + index * 71.5; y: 2; width: 71; height: 20
                Rectangle {
                    visible: root.activeTab === index
                    anchors.fill: parent; radius: 4.5
                    color: root.windowBg
                }
                Text {
                    anchors.centerIn: parent
                    text: modelData
                    font.family: Theme.uiFont; font.pixelSize: 13
                    color: root.ctrlInk
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.activeTab = index }
            }
        }
    }
}
