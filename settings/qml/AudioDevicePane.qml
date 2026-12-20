import QtQuick
import Ambrosia

// Audio MIDI Setup device configuration pane, pixel-matched to macOS 27.3 Golden Gate
// Audio MIDI Setup.app AudioDevicePanel.nib (610×412 pt).
Rectangle {
    id: root

    implicitWidth: 610
    implicitHeight: 412
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string clockSource: "None"
    property string lockLabel: "Label"
    property int activeTab: 0 // 0 = Input, 1 = Output
    property string streamLabel: "Master Stream"
    property string sourceLabel: ""
    property string formatLabel: ""
    property string staticFormat: "Static Format"
    property bool configureEnabled: false

    signal configureSpeakersClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color mutedInk: dark ? "#8b8b8b" : "#6c6c6c"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color segSelected: dark ? "#0d7eff" : "#0078fb"
    readonly property color disabledFill: dark ? "#302f2f" : "#f7f7f7"
    readonly property color disabledInk: dark ? "#6f6e6e" : "#9a9a9a"
    readonly property color dividerColor: dark ? "#474646" : "#eaeaea"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"

    component PopUp: Rectangle {
        id: pu
        property string value: ""
        height: 24; radius: 6; color: root.ctrlFill
        Text { x: 11; y: 0; width: parent.width - 28; height: 24; text: pu.value; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = ink; ctx.lineWidth = 1.45; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5); ctx.stroke()
            }
        }
    }

    Text { x: 18; y: 24; width: 86.5; height: 16; text: "Clock Source:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PopUp { x: 114.5; y: 19.5; width: 80; value: root.clockSource }

    Canvas {
        x: 92; y: 55; width: 13; height: 15
        property color ink: root.mutedInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = ink; ctx.fillStyle = ink; ctx.lineWidth = 1.3
            ctx.beginPath(); ctx.arc(6.5, 4.8, 2.6, Math.PI, 0, false); ctx.lineTo(9.1, 7.0); ctx.moveTo(3.9, 4.8); ctx.lineTo(3.9, 7.0); ctx.stroke()
            ctx.beginPath(); ctx.roundedRect(2.3, 6.8, 8.4, 6.6, 1.3, 1.3); ctx.fill()
        }
    }
    Text { x: 112.5; y: 55; height: 16; text: root.lockLabel; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle { x: 0; y: 84.5; width: 610; height: 1; color: root.dividerColor }

    // Input | Output segmented control
    Rectangle {
        x: 235; y: 98; width: 140; height: 24; radius: 6; color: root.ctrlFill
        Rectangle { x: root.activeTab === 0 ? 0 : 70; y: 0; width: 70; height: 24; radius: 6; color: root.segSelected }
        Text { x: 0; y: 0; width: 70; height: 24; text: "Input"; color: root.activeTab === 0 ? "#ffffff" : root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
        Text { x: 70; y: 0; width: 70; height: 24; text: "Output"; color: root.activeTab === 1 ? "#ffffff" : root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
        MouseArea { x: 0; y: 0; width: 70; height: 24; cursorShape: Qt.PointingHandCursor; onClicked: root.activeTab = 0 }
        MouseArea { x: 70; y: 0; width: 70; height: 24; cursorShape: Qt.PointingHandCursor; onClicked: root.activeTab = 1 }
    }

    Text { x: 18; y: 138; width: 86.5; height: 16; text: "Stream:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PopUp { x: 112.5; y: 133.5; width: 136.5; value: root.streamLabel }

    Text { x: 18; y: 173; width: 86.5; height: 16; text: "Source:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PopUp { x: 112.5; y: 168.5; width: 57.5; value: root.sourceLabel }

    Text { x: 18; y: 208; width: 86.5; height: 16; text: "Format:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PopUp { x: 112.5; y: 203.5; width: 57.5; value: root.formatLabel }
    Text { x: 178; y: 208; height: 16; text: root.staticFormat; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    // Channels table area
    Rectangle {
        x: 0; y: 239; width: 610; height: 120
        color: root.boxFill
        Rectangle { x: 0; y: 0; width: 610; height: 1; color: root.dividerColor }
        Rectangle { x: 0; y: 119; width: 610; height: 1; color: root.dividerColor }
    }

    Rectangle {
        x: 434.5; y: 367; width: 158.5; height: 28; radius: 14
        color: root.configureEnabled ? root.ctrlFill : root.disabledFill
        Text {
            anchors.centerIn: parent
            text: "Configure Speakers..."
            color: root.configureEnabled ? root.ctrlInk : root.disabledInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; enabled: root.configureEnabled; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.configureSpeakersClicked() }
    }
}
