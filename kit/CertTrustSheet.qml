import QtQuick
import Ambrosia

// Shared macOS Certificate Trust sheet, pixel-matched to macOS 27.3
// SecurityInterface.framework CertTrustPanel.nib (587×440 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 587
    implicitHeight: 440
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool showIcon: true
    property bool activeControls: true
    property string heading: ""
    property string message: ""
    property bool alwaysTrust: false
    property bool showingCertificate: true

    signal helpClicked()
    signal toggleCertificateClicked()
    signal cancelClicked()
    signal continueClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color boxBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: activeControls ? Theme.accent.bg : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"

    Keys.onEscapePressed: root.cancelClicked()
    Keys.onReturnPressed: root.continueClicked()
    Keys.onEnterPressed: root.continueClicked()
    Keys.onPressed: event => {
        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
            root.cancelClicked();
            event.accepted = true;
        }
    }

    Canvas {
        visible: root.showIcon
        x: 16; y: 16; width: 64; height: 64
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

    Text { x: 94; y: 16; width: 472; height: 15; text: root.heading; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Bold; font.variableAxes: ({ "opsz": 12 }); renderType: Text.NativeRendering }
    Text { x: 94; y: 39; width: 472; height: 59; text: root.message; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 11 }); lineHeightMode: Text.FixedHeight; lineHeight: 14; renderType: Text.NativeRendering; wrapMode: Text.WordWrap }

    Item {
        id: trustChk
        x: 16; y: 128; width: 300; height: 14
        activeFocusOnTab: true
        Accessible.role: Accessible.CheckBox
        Accessible.name: "Always trust these certificates"
        Accessible.checked: root.alwaysTrust
        Keys.onSpacePressed: event => { root.alwaysTrust = !root.alwaysTrust; event.accepted = true; }
        Keys.onReturnPressed: event => { root.alwaysTrust = !root.alwaysTrust; event.accepted = true; }
        Keys.onEnterPressed: event => { root.alwaysTrust = !root.alwaysTrust; event.accepted = true; }
        Rectangle {
            width: 14; height: 14; radius: 4
            color: root.alwaysTrust ? root.checkOnFill : root.checkOffFill
            Rectangle { visible: trustChk.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: 7; color: "transparent"; border.width: 2.5; border.color: root.focusRing }
            Canvas {
                visible: root.alwaysTrust
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 0; height: 14
            text: "Always trust these certificates"
            color: root.dark ? "#e3e3e3" : "#343434"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.alwaysTrust = !root.alwaysTrust }
    }

    Rectangle {
        x: 16; y: 150; width: 550; height: 98
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
    }

    Rectangle {
        visible: !root.dark
        x: 288; y: 249.5; width: 6; height: 6; radius: 3
        color: "#e6e6e6"
    }

    Rectangle {
        x: 16; y: 257; width: 550; height: 131
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
    }

    Rectangle {
        id: helpBtn
        x: 18; y: 401; width: 24; height: 24; radius: 12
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
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: 500; font.variableAxes: ({ "opsz": 15 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        id: certBtn
        x: 94; y: 401; width: 119; height: 24; radius: 7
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
        Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: -1; anchors.verticalCenterOffset: 0.5; text: root.showingCertificate ? "Hide Certificate" : "Show Certificate"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.toggleCertificateClicked() }
    }

    Rectangle {
        id: cancelBtn
        x: 409.5; y: 401; width: 66; height: 24; radius: 7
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
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        id: continueBtn
        x: 487.5; y: 401; width: 78.5; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Continue"
        Keys.onSpacePressed: event => { root.continueClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.continueClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.continueClicked(); event.accepted = true; }
        Rectangle { visible: continueBtn.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: continueBtn.radius + 3; color: "transparent"; border.width: 2.5; border.color: root.focusRing }
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Continue"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueClicked() }
    }
}
