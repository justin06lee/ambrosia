import QtQuick
import QtQuick.Effects
import Ambrosia

// macOS 27.3 Golden Gate Finder Quick Actions > Convert Image sheet:
// Format (JPEG, PNG, HEIF), Image Size (Small, Medium, Large, Actual Size),
// Preserve Metadata checkbox (checked by default), and Cancel / Convert to <Format>.
Rectangle {
    id: convert
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var finder
    property var urls: []
    property string format: "jpeg"
    property int longest: 0
    property bool preserveMetadata: true
    signal accepted(var urls, string format, int longest, bool preserveMetadata)

    readonly property var formats: [
        { text: "JPEG", value: "jpeg" },
        { text: "PNG",  value: "png"  },
        { text: "HEIF", value: "heif" },
    ]
    readonly property var sizes: [
        { text: qsTr("Small"),       value: 320  },
        { text: qsTr("Medium"),      value: 640  },
        { text: qsTr("Large"),       value: 1280 },
        { text: qsTr("Actual Size"), value: 0    },
    ]

    readonly property string formatLabel: formats.find(each => each.value === format)?.text ?? "JPEG"
    readonly property color sheetBg: Theme.dark ? "#242222" : "#ffffff"
    readonly property color sheetRim: Theme.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color ruleColor: Theme.dark ? "#383636" : "#eaeaea"
    readonly property color inkPrimary: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color inkControl: Theme.dark ? "#e5e5e5" : "#222222"
    readonly property color chkOnBg: Theme.dark ? "#424141" : "#dbdbdb"
    readonly property color chkOffBg: Theme.dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: Theme.dark ? "#e3e2e2" : "#212121"

    function ask(urls) {
        convert.urls = urls;
        convert.preserveMetadata = true;
        visible = true;
        card.forceActiveFocus();
    }
    function dismiss() {
        visible = false;
        if (finder && finder.panelFocus)
            finder.panelFocus();
    }
    function accept() {
        const urls = convert.urls;
        const fmt = convert.format;
        const maxSide = convert.longest;
        const keepMeta = convert.preserveMetadata;
        dismiss();
        accepted(urls, fmt, maxSide, keepMeta);
    }

    visible: false
    radius: Finder.windowRadius
    color: Theme.dark ? "#33000000" : "#2d000000"
    // Nothing under the card takes a click while it asks.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onWheel: (wheel) => wheel.accepted = true }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 348
        height: 206
        radius: 16
        color: convert.sheetBg
        border.width: 1
        border.color: convert.sheetRim
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.42 : 0.24
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } convert.accept(); }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } convert.accept(); }
        Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } convert.dismiss(); }
        Keys.onPressed: (event) => {
            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                convert.dismiss();
                event.accepted = true;
            }
        }

        // Title ("Convert Image", 13pt Bold centered)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 18
            height: 16
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Convert Image")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            color: convert.inkPrimary
        }

        // Format row (y=50)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 54
            width: 96
            height: 16
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Format:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: convert.inkControl
        }
        PopupButton {
            anchors.left: parent.left
            anchors.leftMargin: 124
            y: 50
            width: 204
            height: 24
            radius: 6
            fontSize: 13
            color: Theme.dark ? "#353333" : "#ebebeb"
            items: convert.formats
            current: convert.format
            onChosen: (value) => convert.format = value
        }

        // Image Size row (y=84)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 88
            width: 96
            height: 16
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Image Size:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: convert.inkControl
        }
        PopupButton {
            anchors.left: parent.left
            anchors.leftMargin: 124
            y: 84
            width: 204
            height: 24
            radius: 6
            fontSize: 13
            color: Theme.dark ? "#353333" : "#ebebeb"
            items: convert.sizes
            current: convert.longest
            onChosen: (value) => convert.longest = value
        }

        // Preserve Metadata checkbox row (y=120, aligned with controls column)
        Item {
            id: metaRow
            anchors.left: parent.left
            anchors.leftMargin: 124
            y: 120
            width: 200
            height: 16
            activeFocusOnTab: true
            Accessible.role: Accessible.CheckBox
            Accessible.name: qsTr("Preserve Metadata")
            Accessible.checked: convert.preserveMetadata
            Keys.onSpacePressed: (ev) => { ev.accepted = true; convert.preserveMetadata = !convert.preserveMetadata; }
            Keys.onReturnPressed: (ev) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { ev.accepted = false; return; } ev.accepted = true; convert.preserveMetadata = !convert.preserveMetadata; }

            Rectangle {
                anchors.left: parent.left
                y: 0
                width: 16
                height: 16
                radius: 4.5
                color: convert.preserveMetadata ? convert.chkOnBg : convert.chkOffBg
                border.width: metaRow.activeFocus ? 2 : 0
                border.color: Theme.accent.bg

                Canvas {
                    id: metaCheck
                    anchors.fill: parent
                    visible: convert.preserveMetadata
                    onPaint: {
                        var ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = convert.chkMark;
                        ctx.lineWidth = 1.75;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.1, 8.4);
                        ctx.lineTo(6.9, 11.4);
                        ctx.lineTo(12.0, 4.7);
                        ctx.stroke();
                    }
                    Connections {
                        target: Theme
                        function onDarkChanged() { metaCheck.requestPaint(); }
                    }
                    Connections {
                        target: convert
                        function onPreserveMetadataChanged() { metaCheck.requestPaint(); }
                    }
                }
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 22
                anchors.right: parent.right
                y: 0
                height: 16
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                text: qsTr("Preserve Metadata")
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: convert.inkControl
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: convert.preserveMetadata = !convert.preserveMetadata
            }
        }

        // Subtle divider rule above action row (y=151)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 151
            height: 1
            color: convert.ruleColor
        }

        // Action row (Cancel + Convert to <Format>, y=164, h=24)
        PushButton {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 164
            width: 148
            text: qsTr("Cancel")
            onClicked: convert.dismiss()
        }
        PushButton {
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 164
            width: 148
            primary: true
            text: qsTr("Convert to %1").arg(convert.formatLabel)
            onClicked: convert.accept()
        }
    }
    FocusTrap {
        active: convert.visible
        target: card
    }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: convert.visible
        onActivated: convert.dismiss()
    }
}
