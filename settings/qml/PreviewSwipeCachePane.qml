import QtQuick
import Ambrosia

// Preview Swipe Layer Cache Settings pane (PVSwipeParams-win-458x283, 458x283).
// Pixel-matched against macOS 27.3 Preview.app (PVSwipeParams.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 458
    implicitHeight: 283
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool disableLayerGeneration: false
    property bool prioritizeForwardSwipes: true
    property bool allowMainThreadPdf: true
    property bool enableCachePruning: true
    property string oneUpCacheSize: "4"
    property string twoUpCacheSize: "8"
    property bool logLayerLifecycle: true

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"
    readonly property color phText: dark ? "#9e9e9e" : "#767676"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    component CheckRow: Item {
        id: chk
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 20; height: 16; width: 320
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: chk.checked ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: chkCv
                anchors.fill: parent; visible: chk.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke();
                }
            }
        }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: chk.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: chk.toggled() }
    }

    CheckRow { y: 20; label: "Disable all layer generation"; checked: root.disableLayerGeneration; onToggled: root.disableLayerGeneration = !root.disableLayerGeneration }
    Text { x: 39; y: 38; text: "If checked, the window will blank out during a swipe animation."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }

    CheckRow { y: 72; label: "Layer preloading prioritizes forward swipes"; checked: root.prioritizeForwardSwipes; onToggled: root.prioritizeForwardSwipes = !root.prioritizeForwardSwipes }
    Text { x: 39; y: 90; text: "If checked, more layers will be cached in the forward direction."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }

    CheckRow { y: 124; label: "Allow PDF layer creation on the main thread"; checked: root.allowMainThreadPdf; onToggled: root.allowMainThreadPdf = !root.allowMainThreadPdf }
    Text { x: 39; y: 142; text: "If unchecked, layers created on the main thread will be blank placeholders."; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }

    CheckRow { y: 174; label: "Enable layer cache pruning"; checked: root.enableCachePruning; onToggled: root.enableCachePruning = !root.enableCachePruning }
    Text { x: 39; y: 194; text: "If unchecked, memory growth will be unbounded. For debugging only!"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }

    Text { x: 39; y: 213; text: "One-up layer cache size:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle {
        x: 176.5; y: 208; width: 42; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        Text {
            visible: root.oneUpCacheSize === ""
            anchors.fill: parent; anchors.rightMargin: 5
            verticalAlignment: Text.AlignVCenter; horizontalAlignment: Text.AlignRight
            text: "-1"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.phText
        }
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; horizontalAlignment: TextInput.AlignRight
            text: root.oneUpCacheSize; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText
            onTextEdited: root.oneUpCacheSize = text
        }
    }

    Text { x: 259.5; y: 213; text: "Two-up layer cache size:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle {
        x: 397; y: 208; width: 42; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; horizontalAlignment: TextInput.AlignRight
            text: root.twoUpCacheSize; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText
            onTextEdited: root.twoUpCacheSize = text
        }
    }

    CheckRow { y: 247; label: "Log layer creation and deletion"; checked: root.logLayerLifecycle; onToggled: root.logLayerLifecycle = !root.logLayerLifecycle }
}
