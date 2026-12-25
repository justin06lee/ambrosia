import QtQuick
import Ambrosia

// Shared macOS Spelling Languages Setup sheet, pixel-matched to macOS 27.3
// AppKit.framework NSSpellChecker.nib (354×408 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 354
    implicitHeight: 408
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var languages: []

    signal cancelClicked()
    signal doneClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color listBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#2d2d2d" : "#f4f5f5"
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"

    Keys.onEscapePressed: root.cancelClicked()
    Keys.onReturnPressed: root.doneClicked()
    Keys.onEnterPressed: root.doneClicked()
    Keys.onPressed: event => {
        if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
            root.cancelClicked();
            event.accepted = true;
        }
    }

    Text {
        x: 20; y: 20.5; width: 314; height: 50
        text: "Drag the languages into the order you prefer, and select those that should be used when spelling is being checked automatically by language."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        renderType: Text.NativeRendering
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 20; y: 76; width: 314; height: 224
        color: root.rowEven
        border.width: 1
        border.color: root.listBorder
        clip: true

        Item {
            anchors.fill: parent
            anchors.margins: 1
            clip: true

            Repeater {
                model: 12
                Rectangle {
                    x: 0; y: index * 20; width: parent.width; height: 20
                    color: index % 2 === 0 ? root.rowEven : root.rowOdd
                }
            }

            ListView {
                anchors.fill: parent
                model: root.languages
                Accessible.role: Accessible.List
                Accessible.name: "Spelling Languages"
                delegate: Item {
                    width: ListView.view.width; height: 20
                    Accessible.role: Accessible.ListItem
                    Accessible.name: typeof modelData === "string" ? modelData : (modelData.name || "")
                    Text {
                        x: 8; anchors.verticalCenter: parent.verticalCenter
                        text: typeof modelData === "string" ? modelData : (modelData.name || "")
                        textFormat: Text.PlainText
                        color: root.labelInk
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: Font.Normal
                        font.variableAxes: ({ "opsz": 13 })
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }

    Text {
        x: 20; y: 308.5; width: 316; height: 50
        text: "To add an additional spelling dictionary, copy the dictionary files (.aff and .dic) to the Spelling folder in your Library folder."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        renderType: Text.NativeRendering
        wrapMode: Text.WordWrap
    }

    Rectangle {
        id: cancelBtn
        x: 190; y: 364; width: 66; height: 24; radius: 7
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
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        id: doneBtn
        x: 268; y: 364; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Done"
        Keys.onSpacePressed: event => { root.doneClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.doneClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.doneClicked(); event.accepted = true; }
        Rectangle {
            visible: doneBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: doneBtn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Done"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneClicked() }
    }
}
