import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 SharingPrefsExtension.appex MediaSharingPrefsViewController.nib (423x287).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string statusText: "media sharing: status"
    property string topExplanation: "media sharing explanation"
    property string libraryName: ""
    property bool homeSharingEnabled: true
    property string accountText: "steve.apple@me.com"
    property string homeExplanation: "media sharing explanation"
    property bool updatePlayCounts: true
    property bool sharePhotosAppleTv: true
    property bool shareWithGuests: true
    property string guestsStatusText: "(0 connected)"

    signal photosOptionsClicked()
    signal guestOptionsClicked()
    signal libraryNameEdited(string name)

    implicitWidth: 423
    implicitHeight: 287

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color mutedInk: dark ? "#d2d2d2" : "#404040"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color fieldInk: dark ? "#e1e1e1" : "#212121"
    readonly property color chkFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPress: dark ? "#464444" : "#dcdcdc"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"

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

    Text {
        x: 28; y: 0; width: 390; height: 16
        text: root.statusText
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.mutedInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 4; y: 26; width: 415; height: 16
        text: root.topExplanation
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.ink
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 4; y: 58; width: 83; height: 16
        text: "library name:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.ink
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 90; y: 53; width: 330; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; y: 5; width: parent.width - 12; height: 16
            text: root.libraryName
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.fieldInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
            onTextEdited: { root.libraryName = text; root.libraryNameEdited(text); }
        }
    }

    Rectangle { x: 6; y: 97.5; width: 413; height: 1; color: root.ruleColor }

    CheckRow {
        x: 6; y: 107; width: 105
        checked: root.homeSharingEnabled; label: "home sharing"
        onToggled: function(v) { root.homeSharingEnabled = v; }
    }
    Text {
        x: 118.5; y: 107; width: 200; height: 16
        text: root.accountText
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.mutedInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 26; y: 131; width: 390; height: 16
        text: root.homeExplanation
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.ink
        verticalAlignment: Text.AlignVCenter
    }

    CheckRow {
        x: 26; y: 155; width: 260
        checked: root.updatePlayCounts; label: "connected devices update play counts"
        onToggled: function(v) { root.updatePlayCounts = v; }
    }
    CheckRow {
        x: 26; y: 177; width: 220
        checked: root.sharePhotosAppleTv; label: "also share photos with apple tv"
        onToggled: function(v) { root.sharePhotosAppleTv = v; }
    }
    Rectangle {
        x: 334; y: 173; width: 85; height: 24; radius: 6
        color: opt1Ma.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "options..."; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: opt1Ma; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.photosOptionsClicked() }
    }

    Rectangle { x: 6; y: 216.5; width: 413; height: 1; color: root.ruleColor }

    CheckRow {
        x: 6; y: 227; width: 170
        checked: root.shareWithGuests; label: "share media with guests"
        onToggled: function(v) { root.shareWithGuests = v; }
    }
    Text {
        x: 177; y: 227; width: 120; height: 16
        text: root.guestsStatusText
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.ink
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 334; y: 223; width: 85; height: 24; radius: 6
        color: opt2Ma.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "options..."; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: opt2Ma; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.guestOptionsClicked() }
    }
}
