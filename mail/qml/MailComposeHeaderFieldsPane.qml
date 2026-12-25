import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 Mail.app ComposeViewControllerWK2.nib (1234x731).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string subjectText: ""
    property string priorityText: "!!"
    property string fromText: ""
    property string signatureText: "Edit Signatures"
    property string imageSizeText: "Small"
    property string webContentText: "Reader"
    property bool signed: true

    signal priorityClicked()
    signal fromClicked()
    signal signatureClicked()
    signal imageSizeClicked()
    signal webContentClicked()
    signal signedToggled(bool signed)

    implicitWidth: 1234
    implicitHeight: 731

    readonly property color bg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color labelInk: dark ? "#d1d1d1" : "#404040"
    readonly property color popupFill: dark ? "#303030" : "#ebebeb"
    readonly property color popupPress: dark ? "#404040" : "#dcdcdc"
    readonly property color popupInk: dark ? "#dfdfdf" : "#242424"
    readonly property color signIconInk: dark ? "#9a9a9a" : "#7f7f7f"

    Rectangle { anchors.fill: parent; color: root.bg }

    component ComposePopup: Rectangle {
        id: pop
        property string label: ""
        signal clicked()
        height: 24; radius: 6
        color: pMa.pressed ? root.popupPress : root.popupFill
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: pop.label
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.popupInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        Canvas {
            id: chev
            x: parent.width - 19; y: 5; width: 14; height: 14
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popupInk;
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.0, 5.4); ctx.lineTo(7.0, 2.4); ctx.lineTo(10.0, 5.4);
                ctx.moveTo(4.0, 8.8); ctx.lineTo(7.0, 11.8); ctx.lineTo(10.0, 8.8);
                ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { chev.requestPaint(); } }
        }
        MouseArea { id: pMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pop.clicked() }
    }

    // Left header row labels
    Repeater {
        model: [
            { y: 7, txt: "To:" },
            { y: 540, txt: "Cc:" },
            { y: 573, txt: "Bcc:" },
            { y: 606, txt: "Reply To:" },
            { y: 639, txt: "Subject:" },
            { y: 672, txt: "From:" },
            { y: 705, txt: "Message Size:" }
        ]
        delegate: Text {
            required property var modelData
            x: 24; y: modelData.y; height: 16
            text: modelData.txt
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    // Subject input
    TextInput {
        x: 78; y: 639; width: 990; height: 16
        text: root.subjectText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.popupInk
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        onTextEdited: root.subjectText = text
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // Subject row: Priority popup + Signed/Encryption icons
    ComposePopup {
        x: 1074; y: 636.5; width: 61
        label: root.priorityText
        onClicked: root.priorityClicked()
    }
    Item {
        x: 1139; y: 638.5; width: 71; height: 20
        // Padlock + seal vector emblems
        Canvas {
            id: signBadges
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.signIconInk;
                ctx.fillStyle = root.signIconInk;
                // Open/closed padlock at x=10..22
                ctx.lineWidth = 1.3;
                ctx.beginPath();
                ctx.arc(16.0, 6.0, 3.0, Math.PI, 0);
                ctx.stroke();
                ctx.beginPath();
                ctx.roundedRect(11.5, 7.2, 9.0, 7.2, 1.8, 1.8);
                ctx.stroke();
                // Seal badge at x=47..63
                ctx.beginPath();
                ctx.arc(55.0, 9.5, 6.2, 0, Math.PI * 2);
                ctx.fill();
                ctx.strokeStyle = root.bg;
                ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(52.2, 9.6); ctx.lineTo(54.2, 11.7); ctx.lineTo(58.0, 7.6);
                ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { signBadges.requestPaint(); } }
        }
        Text {
            x: 15; y: 2.5; height: 15
            text: "Signed"
            font.family: Theme.uiFont; font.pixelSize: 12
            color: root.labelInk
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 12 })
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.signed = !root.signed; root.signedToggled(root.signed); }
        }
    }

    // From row: From popup + Signature label & popup
    ComposePopup {
        x: 63; y: 668; width: 100
        label: root.fromText
        onClicked: root.fromClicked()
    }
    Text {
        x: 1004.5; y: 672; height: 16
        text: "Signature:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk; verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    ComposePopup {
        x: 1070.5; y: 668; width: 139.5
        label: root.signatureText
        onClicked: root.signatureClicked()
    }

    // Message Size row: Image Size + Send Web Content As
    Text {
        x: 748; y: 706.5; height: 16
        text: "Image Size:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk; verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    ComposePopup {
        x: 822; y: 702.5; width: 135
        label: root.imageSizeText
        onClicked: root.imageSizeClicked()
    }
    Text {
        x: 961; y: 706.5; height: 16
        text: "Send Web Content As:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk; verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    ComposePopup {
        x: 1101.5; y: 702.5; width: 108.5
        label: root.webContentText
        onClicked: root.webContentClicked()
    }
}
