import QtQuick
import Ambrosia

// Shared macOS Move Document sheet, pixel-matched to macOS 27.3
// AppKit.framework NSMovePanelContentView.nib (320×92 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 320
    implicitHeight: 92
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string destinationLabel: "Documents"

    signal destinationClicked()
    signal cancelClicked()
    signal moveClicked()

    readonly property color labelInk: dark ? "#dadada" : "#515151"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"

    Keys.onEscapePressed: root.cancelClicked()
    Keys.onReturnPressed: root.moveClicked()
    Keys.onEnterPressed: root.moveClicked()
    Keys.onPressed: event => {
        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
            root.cancelClicked();
            event.accepted = true;
        }
    }

    Text {
        x: 18; y: 24.5; width: 56.5; height: 16
        text: "Move To:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        id: destBtn
        x: 83; y: 20; width: 217; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.ComboBox
        Accessible.name: "Move To"
        Accessible.description: root.destinationLabel
        Keys.onSpacePressed: event => { root.destinationClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.destinationClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.destinationClicked(); event.accepted = true; }
        Keys.onDownPressed: event => { root.destinationClicked(); event.accepted = true; }
        Rectangle {
            visible: destBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: destBtn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            x: 12; y: 0.5; width: parent.width - 30; height: 24
            text: root.destinationLabel
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 7.5
            y: 5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 5.8); ctx.lineTo(6.0, 3.2); ctx.lineTo(8.8, 5.8)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.2, 9.2); ctx.lineTo(6.0, 11.8); ctx.lineTo(8.8, 9.2)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.destinationClicked() }
    }

    Rectangle {
        id: cancelBtn
        x: 150; y: 52; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Cancel"
        Keys.onSpacePressed: event => { root.cancelClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.cancelClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.cancelClicked(); event.accepted = true; }
        Rectangle {
            visible: cancelBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: cancelBtn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        id: moveBtn
        x: 228; y: 52; width: 72; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Move"
        Keys.onSpacePressed: event => { root.moveClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.moveClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.moveClicked(); event.accepted = true; }
        Rectangle {
            visible: moveBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: moveBtn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Move"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.moveClicked() }
    }
}
