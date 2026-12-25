import QtQuick
import Ambrosia

// Shared macOS Choose Identity sheet, pixel-matched to macOS 27.3
// SecurityInterface.framework ChooseIdentityPanel.nib (535×496 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 535
    implicitHeight: 496
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool showIcon: true
    property string heading: ""
    property string message: ""
    property bool showingCertificate: true

    signal helpClicked()
    signal toggleCertificateClicked()
    signal cancelClicked()
    signal chooseClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color boxBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"

    Keys.onEscapePressed: root.cancelClicked()
    Keys.onReturnPressed: root.chooseClicked()
    Keys.onEnterPressed: root.chooseClicked()
    Keys.onPressed: event => {
        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
            root.cancelClicked();
            event.accepted = true;
        }
    }

    Canvas {
        visible: root.showIcon
        x: 16; y: 9; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = "#3ba9ea"
            ctx.beginPath()
            ctx.roundedRect(3, 9, 58, 45, 5, 5)
            ctx.fill()
            var g = ctx.createLinearGradient(0, 16, 0, 54)
            g.addColorStop(0, "#66c8fa")
            g.addColorStop(1, "#3ba7e8")
            ctx.fillStyle = g
            ctx.beginPath()
            ctx.roundedRect(3, 16, 58, 38, 5, 5)
            ctx.fill()
        }
    }

    Text { x: 106; y: 9; width: 413; height: 15; text: root.heading; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Bold; font.variableAxes: ({ "opsz": 12 }); renderType: Text.NativeRendering }
    Text { x: 106; y: 29; width: 413; height: 55; text: root.message; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 11 }); lineHeightMode: Text.FixedHeight; lineHeight: 14; renderType: Text.NativeRendering; wrapMode: Text.WordWrap }

    Rectangle {
        x: 16; y: 92; width: 503; height: 102
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
    }

    Text {
        x: 17; y: 213; width: 200; height: 14
        text: "Certificate Information:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 17; y: 230; width: 501; height: 197
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
    }

    Rectangle {
        id: helpBtn
        x: 18; y: 457; width: 24; height: 24; radius: 12
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Help"
        Keys.onSpacePressed: event => { root.helpClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.helpClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.helpClicked(); event.accepted = true; }
        Rectangle { visible: helpBtn.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: helpBtn.radius + 3; color: "transparent"; border.width: 2.5; border.color: root.focusRing }
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; font.variableAxes: ({ "opsz": 15 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        id: certBtn
        x: 106; y: 457; width: 119; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: root.showingCertificate ? "Hide Certificate" : "Show Certificate"
        Keys.onSpacePressed: event => { root.toggleCertificateClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.toggleCertificateClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.toggleCertificateClicked(); event.accepted = true; }
        Rectangle { visible: certBtn.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: certBtn.radius + 3; color: "transparent"; border.width: 2.5; border.color: root.focusRing }
        Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: -0.5; anchors.verticalCenterOffset: 0.5; text: root.showingCertificate ? "Hide Certificate" : "Show Certificate"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.toggleCertificateClicked() }
    }

    Rectangle {
        id: cancelBtn
        x: 366; y: 457; width: 70.5; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Cancel"
        Keys.onSpacePressed: event => { root.cancelClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.cancelClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.cancelClicked(); event.accepted = true; }
        Rectangle { visible: cancelBtn.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: cancelBtn.radius + 3; color: "transparent"; border.width: 2.5; border.color: root.focusRing }
        Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: 0.5; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        id: chooseBtn
        x: 448.5; y: 457; width: 70.5; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Choose"
        Keys.onSpacePressed: event => { root.chooseClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.chooseClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.chooseClicked(); event.accepted = true; }
        Rectangle { visible: chooseBtn.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: chooseBtn.radius + 3; color: "transparent"; border.width: 2.5; border.color: root.focusRing }
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Choose"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.chooseClicked() }
    }
}
