import QtQuick
import Qt.labs.platform as Platform
import Ambrosia

// Shared macOS Substitutions panel, pixel-matched to macOS 27.3 Golden Gate
// AppKit.framework NSSpellChecker.nib Substitutions window (359×126 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 359
    implicitHeight: 126
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#232222" : "#ffffff"

    property bool smartDashes: true
    property bool smartLinks: false
    property bool textReplacement: true
    property bool smartQuotes: true
    property string doubleQuoteStyle: "\u201cabc\u201d"
    property string singleQuoteStyle: "\u2018abc\u2019"

    signal textSettingsClicked()
    signal replaceAllClicked()
    signal replaceInSelectionClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#373737" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#242424"
    readonly property color checkOffFill: dark ? "#3e3d3d" : "#e9e9e9"
    readonly property color checkOnFill: dark ? "#484848" : "#e0e0e0"
    readonly property color checkOnTick: dark ? "#e3e2e2" : "#212121"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"

    component SubCheck: Item {
        id: subChk
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 14
        activeFocusOnTab: true
        Accessible.role: Accessible.CheckBox
        Accessible.name: subChk.label
        Accessible.checked: subChk.checked
        Keys.onSpacePressed: event => { subChk.toggled(); event.accepted = true; }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } subChk.toggled(); event.accepted = true; }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } subChk.toggled(); event.accepted = true; }

        Rectangle {
            width: 14; height: 14; radius: 3.5
            color: subChk.checked ? root.checkOnFill : root.checkOffFill
            Rectangle {
                visible: subChk.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: 6.5
                color: "transparent"
                border.width: 2.5
                border.color: root.focusRing
            }
            Canvas {
                visible: parent.parent.checked
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.95
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.3, 7.8); ctx.lineTo(5.9, 10.6); ctx.lineTo(10.5, 4.1)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 18; y: 0; height: 14
            text: parent.label
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    component QuotePopup: Rectangle {
        id: qPop
        property string label: ""
        property string accessibleName: qsTr("Quote Style")
        property var options: []
        signal picked(string value)
        height: 20; radius: 5
        color: qArea.pressed ? (root.dark ? "#4a4848" : "#dcdcdc") : root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.dark ? "#8e8c8a" : "#707070"
        activeFocusOnTab: true
        Accessible.role: Accessible.ComboBox
        Accessible.name: qPop.accessibleName
        Accessible.description: qPop.label
        Keys.onSpacePressed: event => { qMenu.open(qPop); event.accepted = true; }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } qMenu.open(qPop); event.accepted = true; }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } qMenu.open(qPop); event.accepted = true; }
        Keys.onDownPressed: event => { qMenu.open(qPop); event.accepted = true; }
        Keys.onUpPressed: event => { qMenu.open(qPop); event.accepted = true; }
        Rectangle {
            visible: qPop.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: qPop.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }

        Text {
            x: 10; y: 0; width: parent.width - 26; height: 20
            text: qPop.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 6.5
            y: 4.5; width: 10; height: 11
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.2); ctx.lineTo(5.0, 1.8); ctx.lineTo(7.5, 4.2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.5, 6.8); ctx.lineTo(5.0, 9.2); ctx.lineTo(7.5, 6.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: qArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: qMenu.open(qPop)
        }

        Platform.Menu {
            id: qMenu
            Instantiator {
                model: qPop.options
                delegate: Platform.MenuItem {
                    required property string modelData
                    text: String(modelData ?? "").replace(/&/g, "&&")
                    checkable: true
                    checked: qPop.label === modelData
                    onTriggered: qPop.picked(modelData)
                }
                onObjectAdded: (index, object) => qMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => qMenu.removeItem(object)
            }
        }
    }

    component SubBtn: Rectangle {
        id: subBtn
        property string label: ""
        signal clicked()
        y: 90; height: 20; radius: 5
        color: subBtnArea.pressed ? (root.dark ? "#4a4848" : "#dcdcdc") : root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.dark ? "#8e8c8a" : "#707070"
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: subBtn.label
        Keys.onSpacePressed: event => { subBtn.clicked(); event.accepted = true; }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } subBtn.clicked(); event.accepted = true; }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } subBtn.clicked(); event.accepted = true; }
        Rectangle {
            visible: subBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: subBtn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
        MouseArea { id: subBtnArea; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    SubCheck { x: 20; y: 20; width: 120; label: qsTr("Smart Dashes"); checked: root.smartDashes; onToggled: root.smartDashes = !root.smartDashes }
    SubCheck { x: 20; y: 40; width: 120; label: qsTr("Smart Links"); checked: root.smartLinks; onToggled: root.smartLinks = !root.smartLinks }
    SubCheck { x: 20; y: 60; width: 130; label: qsTr("Text Replacement"); checked: root.textReplacement; onToggled: root.textReplacement = !root.textReplacement }

    SubCheck { x: 157.5; y: 20; width: 140; label: qsTr("Smart Quotes"); checked: root.smartQuotes; onToggled: root.smartQuotes = !root.smartQuotes }
    QuotePopup {
        x: 175.5; y: 42; width: 80
        accessibleName: qsTr("Double Quote Style")
        label: root.doubleQuoteStyle
        options: ["\u201cabc\u201d", "\u00ababc\u00bb", "\u201eabc\u201c", "\u201eabc\u201d", "\u00bbabc\u00ab", "\"abc\""]
        onPicked: (value) => root.doubleQuoteStyle = value
    }
    QuotePopup {
        x: 263.5; y: 42; width: 75
        accessibleName: qsTr("Single Quote Style")
        label: root.singleQuoteStyle
        options: ["\u2018abc\u2019", "\u2039abc\u203a", "\u201aabc\u2018", "\u201aabc\u2019", "'abc'"]
        onPicked: (value) => root.singleQuoteStyle = value
    }

    SubBtn { x: 20; width: 97.5; label: qsTr("Text Settings..."); onClicked: root.textSettingsClicked() }
    SubBtn { x: 125.5; width: 78.5; label: qsTr("Replace All"); onClicked: root.replaceAllClicked() }
    SubBtn { x: 212; width: 126.5; label: qsTr("Replace in Selection"); onClicked: root.replaceInSelectionClicked() }

    FocusTrap {
        active: root.visible
        target: root
    }
}
