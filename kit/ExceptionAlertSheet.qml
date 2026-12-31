import QtQuick
import Ambrosia

// Shared macOS Internal Error / Exception Alert sheet, pixel-matched to macOS 27.3
// AppKit.framework NSExceptionAlert.nib (479×333 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 479
    implicitHeight: 333
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool showIcon: true
    property string heading: qsTr("Internal Error")
    property string message: "An uncaught exception was raised. Choose \"Continue\" to continue running in an inconsistent state. Choose \"Crash\" to halt the application and file a bug with Crash Reporter. Choosing \"Crash\" will result in the loss of all unsaved data."
    property string detailsText: ""
    property bool showingDetails: true

    signal showDetailsToggled()
    signal crashClicked()
    signal continueClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color boxBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"

    Keys.onEscapePressed: root.continueClicked()
    Keys.onReturnPressed: root.continueClicked()
    Keys.onEnterPressed: root.continueClicked()
    Keys.onPressed: event => {
        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
            root.continueClicked();
            event.accepted = true;
        }
    }

    // App icon slot (64×64)
    Canvas {
        visible: root.showIcon
        x: 20; y: 20; width: 64; height: 64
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

    Text {
        x: 92; y: 20.5; width: 367; height: 16
        text: root.heading
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.letterSpacing: Theme.trackingFor(13, text)
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 92; y: 44.5; width: 367; height: 58
        text: root.message
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.letterSpacing: Theme.trackingFor(11, text)
        font.variableAxes: ({ "opsz": 11 })
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        renderType: Text.NativeRendering
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 92; y: 108; width: 367; height: 161
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
        clip: true

        Flickable {
            anchors.fill: parent
            anchors.margins: 6
            contentHeight: detailsLabel.implicitHeight
            clip: true
            Text {
                id: detailsLabel
                width: parent.width
                text: root.detailsText
                textFormat: Text.PlainText
                color: root.labelInk
                font.family: Theme.monoFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
                wrapMode: Text.WrapAnywhere
            }
        }
    }

    Rectangle {
        id: detailsBtn
        x: 92; y: 289; width: 102.5; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Show Details"
        Keys.onSpacePressed: event => { root.showDetailsToggled(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.showDetailsToggled(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.showDetailsToggled(); event.accepted = true; }
        Rectangle {
            visible: detailsBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: detailsBtn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: qsTr("Show Details")
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.showDetailsToggled() }
    }

    Rectangle {
        id: crashBtn
        x: 308.5; y: 289; width: 60; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Crash"
        Keys.onSpacePressed: event => { root.crashClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.crashClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.crashClicked(); event.accepted = true; }
        Rectangle {
            visible: crashBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: crashBtn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: qsTr("Crash")
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.crashClicked() }
    }

    Rectangle {
        id: continueBtn
        x: 380.5; y: 289; width: 78.5; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Continue"
        Keys.onSpacePressed: event => { root.continueClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.continueClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.continueClicked(); event.accepted = true; }
        Rectangle {
            visible: continueBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: continueBtn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: qsTr("Continue")
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueClicked() }
    }
}
