import QtQuick
import Ambrosia

// Shared macOS Certificate Group Viewer sheet, pixel-matched to macOS 27.3
// SecurityInterface.framework CertGroupDisplay.nib (484×280 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 484
    implicitHeight: 280
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var certificates: []
    property string selectedDetails: ""

    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color boxBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"

    Keys.onEscapePressed: root.cancelClicked()
    Keys.onReturnPressed: root.okClicked()
    Keys.onEnterPressed: root.okClicked()
    Keys.onPressed: event => {
        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
            root.cancelClicked();
            event.accepted = true;
        }
    }

    Rectangle {
        x: 20; y: 20; width: 444; height: 70
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
        clip: true
    }

    Rectangle {
        visible: !root.dark
        x: 239; y: 91.5; width: 6; height: 6; radius: 3
        color: "#e6e6e6"
    }

    Rectangle {
        x: 20; y: 99; width: 444; height: 117
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
        clip: true

        Text {
            anchors.fill: parent
            anchors.margins: 8
            text: root.selectedDetails
            textFormat: Text.PlainText
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 12 })
            renderType: Text.NativeRendering
            wrapMode: Text.WordWrap
        }
    }

    Rectangle {
        id: helpBtn
        x: 22; y: 236; width: 24; height: 24; radius: 12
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
        id: cancelBtn
        x: 292; y: 236; width: 80; height: 24; radius: 7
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
        id: okBtn
        x: 384; y: 236; width: 80; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "OK"
        Keys.onSpacePressed: event => { root.okClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.okClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.okClicked(); event.accepted = true; }
        Rectangle { visible: okBtn.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: okBtn.radius + 3; color: "transparent"; border.width: 2.5; border.color: root.focusRing }
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
