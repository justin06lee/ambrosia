import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// AppKit Add Favorite Style Sheet (AppKit.framework/NSFontOptionsPanel.nib, 251x158).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    implicitWidth: 251
    implicitHeight: 158
    visible: false
    z: 45
    clip: true

    property var window: null
    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool matchNib: false
    property bool forceFocus: false
    property alias cardItem: card

    property string styleName: ""
    property bool includeFont: false
    property bool includeRuler: false
    property var takenNames: []
    property var onDone: null

    signal cancelClicked()
    signal addClicked()

    function ask(taken, cb) {
        takenNames = taken || [];
        styleName = "";
        includeFont = false;
        includeRuler = false;
        onDone = cb || null;
        visible = true;
        styleNameInput.forceActiveFocus();
    }

    function dismiss() {
        const cb = onDone;
        visible = false;
        onDone = null;
        cancelClicked();
        if (cb) cb(null);
    }

    function submit() {
        const trimmed = styleName.trim();
        if (trimmed === "") return;
        const cb = onDone;
        const res = { name: trimmed, font: includeFont, ruler: includeRuler };
        visible = false;
        onDone = null;
        addClicked();
        if (cb) cb(res);
    }

    readonly property bool canAdd: root.styleName.trim() !== ""
    readonly property color bgColor: dk ? "#2a2727" : "#ffffff"
    readonly property color textPrimary: dk ? "#e2e1e1" : "#2c2c2c"
    readonly property color textControl: dk ? "#e4e4e4" : "#282828"
    readonly property color disabledFill: dk ? "#333131" : "#f6f6f6"
    readonly property color disabledInk: dk ? "#6e6c6c" : "#c3c3c3"
    readonly property color fieldRim: dk ? "#383636" : "#d9d9d9"
    readonly property color fieldFill: dk ? "#191919" : "#ffffff"
    readonly property color focusRing: dk ? "#286d9c" : "#97b7fb"
    readonly property color cbOff: dk ? "#424141" : "#e9e9e9"
    readonly property color cbOn: dk ? "#4d4b4b" : "#dedede"
    readonly property color ctrlFill: dk ? "#3d3a3a" : "#efefef"
    readonly property color ctrlPressed: dk ? "#4a4747" : "#dedede"

    Rectangle {
        visible: !root.matchNib
        anchors.fill: parent
        color: root.dk ? "#40000000" : "#26000000"
    }
    MouseArea {
        visible: !root.matchNib
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: root.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: root.matchNib ? undefined : parent
        anchors.left: root.matchNib ? parent.left : undefined
        anchors.top: root.matchNib ? parent.top : undefined
        width: 251
        height: 158
        radius: root.matchNib ? 0 : 17
        color: root.bgColor
        border.width: root.matchNib ? 0 : 1
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (root.dk ? "#9a9a9a" : "#444444") : (root.dk ? "#3a3a3a" : "#e0e0e0")
        layer.enabled: !root.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: root.dk ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: (mouse) => mouse.accepted = true
        }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 20
        width: 211
        height: 14
        text: qsTr("Type a name for the style:")
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(11, text)
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Style name text field (20, 42, 211x22)
    Rectangle {
        readonly property bool focused: styleNameInput.activeFocus || root.forceFocus
        anchors.left: parent.left
        anchors.leftMargin: 19
        y: 41
        width: 213
        height: 24
        radius: 6
        color: focused ? root.focusRing : ((Theme.increaseContrast || Theme.showBorders) ? (root.dk ? "#9a9a9a" : "#444444") : root.fieldRim)

        Rectangle {
            visible: parent.focused
            anchors.fill: parent
            anchors.margins: -2
            radius: 8
            color: "transparent"
            border.width: 3
            border.color: root.focusRing
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            TextInput {
                id: styleNameInput
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                text: root.styleName
                onTextEdited: root.styleName = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.variableAxes: ({ "opsz": 11 })
                color: root.textPrimary
                selectionColor: Theme.textHighlight
                selectedTextColor: root.textPrimary
                selectByMouse: true
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                renderType: Text.NativeRendering
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } root.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } root.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } root.dismiss(); }
                Keys.onPressed: (event) => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        root.dismiss();
                        event.accepted = true;
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; styleNameMenu.open(); }
                }
                Platform.Menu {
                    id: styleNameMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: styleNameInput.canUndo; onTriggered: { styleNameInput.undo(); root.styleName = styleNameInput.text; } }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: styleNameInput.canRedo; onTriggered: { styleNameInput.redo(); root.styleName = styleNameInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: styleNameInput.selectedText.length > 0; onTriggered: { styleNameInput.cut(); root.styleName = styleNameInput.text; } }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: styleNameInput.selectedText.length > 0; onTriggered: styleNameInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: styleNameInput.canPaste; onTriggered: { styleNameInput.paste(); root.styleName = styleNameInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: styleNameInput.text.length > 0; onTriggered: styleNameInput.selectAll() }
                    Platform.MenuItem { text: qsTr("Clear"); enabled: styleNameInput.text.length > 0; onTriggered: { styleNameInput.text = ""; root.styleName = ""; } }
                }
            }
        }
    }

    component SmallCheck: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        anchors.left: parent.left
        anchors.leftMargin: 20
        width: 211
        height: 14

        Rectangle {
            anchors.left: parent.left
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: parent.checked ? root.cbOn : root.cbOff

            Canvas {
                visible: parent.parent.checked
                property color ink: root.textControl
                onInkChanged: requestPaint()
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
            }
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 18
            y: 0
            height: 14
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(11, text)
            font.variableAxes: ({ "opsz": 11 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    SmallCheck {
        y: 72
        label: qsTr("Include the font as part of the style")
        checked: root.includeFont
        onToggled: root.includeFont = !root.includeFont
    }

    SmallCheck {
        y: 92
        label: qsTr("Include the ruler as part of the style")
        checked: root.includeRuler
        onToggled: root.includeRuler = !root.includeRuler
    }

    // Cancel (79, 122, 72x20)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 79
        y: 122
        width: 72
        height: 20
        radius: 5
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.dk ? "#9a9a9a" : "#444444"

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: qsTr("Cancel")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.dismiss()
        }
    }

    // Add (159, 122, 72x20)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 159
        y: 122
        width: 72
        height: 20
        radius: 5
        color: !root.canAdd ? root.disabledFill : (addMa.pressed ? root.ctrlPressed : root.ctrlFill)
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.dk ? "#9a9a9a" : "#444444"

        Text {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: -0.5
            anchors.verticalCenterOffset: 0.5
            text: qsTr("Add")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            color: root.canAdd ? root.textControl : root.disabledInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: addMa
            anchors.fill: parent
            enabled: root.canAdd
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.submit()
        }
    }
    }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: root.visible && !root.matchNib
        onActivated: root.dismiss()
    }


    FocusTrap {
        active: root.visible && !root.matchNib
        target: card
    }
}
