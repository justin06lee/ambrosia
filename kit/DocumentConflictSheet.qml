import QtQuick
import Ambrosia

// Shared macOS Document Conflict Resolution sheet, pixel-matched to macOS 27.3
// AppKit.framework NSDocumentConflictPanel.nib (440×303 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 440
    implicitHeight: 303
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string promptText: "Modifications aren’t in sync. Choose which versions to keep."
    property var versions: []

    signal cancelClicked()
    signal keepSelectedClicked()

    readonly property color titleInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color boxBorder: dark ? "#757575" : "#b8b8b8"
    readonly property color boxFill: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"

    Keys.onEscapePressed: root.cancelClicked()
    Keys.onReturnPressed: root.keepSelectedClicked()
    Keys.onEnterPressed: root.keepSelectedClicked()
    Keys.onPressed: event => {
        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
            root.cancelClicked();
            event.accepted = true;
        }
    }

    Text {
        x: 18; y: 20.5; width: 404; height: 16
        text: root.promptText
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 56; width: 400; height: 183
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
        clip: true

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            model: root.versions
            Accessible.role: Accessible.List
            Accessible.name: "Document Versions"
            delegate: Rectangle {
                width: ListView.view.width
                height: 36
                color: index % 2 === 0 ? root.boxFill : (root.dark ? "#262626" : "#eeeeee")
                Accessible.role: Accessible.ListItem
                Accessible.name: typeof modelData === "string" ? modelData : (modelData.label || "")
                Text {
                    x: 10; anchors.verticalCenter: parent.verticalCenter
                    text: typeof modelData === "string" ? modelData : (modelData.label || "")
                    textFormat: Text.PlainText
                    color: root.titleInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: 400
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    Rectangle {
        id: cancelBtn
        x: 215; y: 259; width: 79; height: 24; radius: 7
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
        id: keepBtn
        x: 306; y: 259; width: 114; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Keep Selected"
        Keys.onSpacePressed: event => { root.keepSelectedClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.keepSelectedClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.keepSelectedClicked(); event.accepted = true; }
        Rectangle {
            visible: keepBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: keepBtn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: 0.5
            anchors.verticalCenterOffset: 0.5
            text: "Keep Selected"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.keepSelectedClicked() }
    }
}
