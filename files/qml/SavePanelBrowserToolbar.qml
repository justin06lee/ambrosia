import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 Finder.app BrowserOverlayStackView.nib (800x65).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string whereLabel: "Where:"
    property string locationText: "populate me"
    property string searchText: ""
    property string searchPlaceholder: "Search"
    property bool expanded: true

    signal backClicked()
    signal forwardClicked()
    signal viewModeClicked()
    signal arrangeClicked()
    signal locationClicked()
    signal expandToggled(bool expanded)
    signal searchEdited(string text)

    implicitWidth: 800
    implicitHeight: 65

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPress: dark ? "#464444" : "#dcdcdc"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color segDivider: dark ? "#646363" : "#b4b4b4"
    readonly property color labelInk: dark ? "#d2d2d2" : "#404040"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderInk: dark ? "#9e9e9e" : "#777777"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Back / Forward segmented control (20, 20, 46x24)
    Rectangle {
        x: 20; y: 20; width: 46; height: 24; radius: 6
        color: root.ctrlFill
        Rectangle {
            x: 22.5; y: 4; width: 1; height: 16
            color: root.segDivider
        }
        Canvas {
            id: navIcons
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.ctrlInk;
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                // Left chevron
                ctx.beginPath();
                ctx.moveTo(13.2, 7.8); ctx.lineTo(8.8, 12.0); ctx.lineTo(13.2, 16.2);
                ctx.stroke();
                // Right chevron
                ctx.beginPath();
                ctx.moveTo(32.8, 7.8); ctx.lineTo(37.2, 12.0); ctx.lineTo(32.8, 16.2);
                ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { navIcons.requestPaint(); } }
        }
        MouseArea { x: 0; y: 0; width: 23; height: 24; cursorShape: Qt.PointingHandCursor; onClicked: root.backClicked() }
        MouseArea { x: 23; y: 0; width: 23; height: 24; cursorShape: Qt.PointingHandCursor; onClicked: root.forwardClicked() }
    }

    // List-view popup button (74, 20, 63.5x24)
    Rectangle {
        x: 74; y: 20; width: 63.5; height: 24; radius: 6
        color: listMa.pressed ? root.ctrlPress : root.ctrlFill
        Canvas {
            id: listIcon
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.fillStyle = root.ctrlInk;
                ctx.strokeStyle = root.ctrlInk;
                // 3 bulleted rows
                var ys = [8.2, 12.0, 15.8];
                ctx.lineWidth = 1.3; ctx.lineCap = "round";
                for (var i = 0; i < 3; i++) {
                    ctx.beginPath();
                    ctx.arc(14.8, ys[i], 0.9, 0, Math.PI * 2);
                    ctx.fill();
                    ctx.beginPath();
                    ctx.moveTo(18.2, ys[i]); ctx.lineTo(27.0, ys[i]);
                    ctx.stroke();
                }
                // Down disclosure chevron
                ctx.lineWidth = 1.35; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(47.2, 10.6); ctx.lineTo(50.5, 13.9); ctx.lineTo(53.8, 10.6);
                ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { listIcon.requestPaint(); } }
        }
        MouseArea { id: listMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.viewModeClicked() }
    }

    // Group/Arrange popup button (145.5, 20, 64.5x24)
    Rectangle {
        x: 145.5; y: 20; width: 64.5; height: 24; radius: 6
        color: arrMa.pressed ? root.ctrlPress : root.ctrlFill
        Canvas {
            id: arrIcon
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.ctrlInk;
                ctx.lineWidth = 1.2; ctx.lineCap = "round"; ctx.lineJoin = "round";
                // Top horizontal line + 3 small boxes + mid line + 3 small boxes
                ctx.beginPath();
                ctx.moveTo(13.5, 6.2); ctx.lineTo(28.5, 6.2);
                ctx.moveTo(13.5, 12.0); ctx.lineTo(28.5, 12.0);
                ctx.stroke();
                ctx.lineWidth = 1.05;
                var xs = [14.0, 19.3, 24.6];
                for (var i = 0; i < 3; i++) {
                    ctx.beginPath(); ctx.roundedRect(xs[i], 7.8, 3.4, 2.7, 0.5, 0.5); ctx.stroke();
                    ctx.beginPath(); ctx.roundedRect(xs[i], 13.8, 3.4, 2.7, 0.5, 0.5); ctx.stroke();
                }
                // Down disclosure chevron
                ctx.lineWidth = 1.35;
                ctx.beginPath();
                ctx.moveTo(47.8, 10.6); ctx.lineTo(51.1, 13.9); ctx.lineTo(54.4, 10.6);
                ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { arrIcon.requestPaint(); } }
        }
        MouseArea { id: arrMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.arrangeClicked() }
    }

    // Where: label
    Text {
        x: 257.5; y: 24; width: 45.5; height: 16
        text: root.whereLabel
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Location popup button (311, 20, 198x24)
    Rectangle {
        x: 311; y: 20; width: 198; height: 24; radius: 6
        color: locMa.pressed ? root.ctrlPress : root.ctrlFill
        Text {
            x: 11; anchors.verticalCenter: parent.verticalCenter
            text: root.locationText
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlInk
        }
        Canvas {
            id: locChev
            x: parent.width - 20; y: 5; width: 14; height: 14
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.ctrlInk;
                ctx.lineWidth = 1.45; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.0, 5.4); ctx.lineTo(7.0, 2.4); ctx.lineTo(10.0, 5.4);
                ctx.moveTo(4.0, 8.8); ctx.lineTo(7.0, 11.8); ctx.lineTo(10.0, 8.8);
                ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { locChev.requestPaint(); } }
        }
        MouseArea { id: locMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.locationClicked() }
    }

    // Disclosure button (517, 20, 24x24)
    Rectangle {
        x: 517; y: 20; width: 24; height: 24; radius: 6
        color: expMa.pressed ? root.ctrlPress : root.ctrlFill
        Canvas {
            id: expChev
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.ctrlInk;
                ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                if (root.expanded) {
                    ctx.moveTo(7.8, 14.0); ctx.lineTo(12.0, 9.8); ctx.lineTo(16.2, 14.0);
                } else {
                    ctx.moveTo(7.8, 10.0); ctx.lineTo(12.0, 14.2); ctx.lineTo(16.2, 10.0);
                }
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { expChev.requestPaint(); }
                function onExpandedChanged() { expChev.requestPaint(); }
            }
        }
        MouseArea {
            id: expMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.expanded = !root.expanded; root.expandToggled(root.expanded); }
        }
    }

    // Search field (589, 18.5, 192x26.5)
    Rectangle {
        x: 589; y: 18.5; width: 192; height: 26.5; radius: 6
        color: root.fieldFill
        border.width: 1; border.color: root.fieldBorder
        Canvas {
            id: srchIcon
            x: 6; y: 5.5; width: 16; height: 15
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.placeholderInk;
                ctx.lineWidth = 1.35; ctx.lineCap = "round";
                ctx.beginPath();
                ctx.arc(6.8, 6.5, 4.3, 0, Math.PI * 2);
                ctx.stroke();
                ctx.beginPath();
                ctx.moveTo(10.0, 9.7); ctx.lineTo(13.3, 13.0);
                ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { srchIcon.requestPaint(); } }
        }
        TextInput {
            id: srchInput
            x: 24; y: 5; width: parent.width - 30; height: 16.5
            text: root.searchText
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextEdited: { root.searchText = text; root.searchEdited(text); }
            Text {
                anchors.fill: parent
                visible: srchInput.text.length === 0
                text: root.searchPlaceholder
                font: srchInput.font
                color: root.placeholderInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Bottom separator rule
    Rectangle {
        x: 0; y: 63.5; width: parent.width; height: 1
        color: root.ruleColor
    }
}
