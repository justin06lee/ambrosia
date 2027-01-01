import QtQuick
import Qt.labs.platform as Platform
import Ambrosia

// Shared macOS Document Titlebar Rename/Move/Lock popover, pixel-matched to
// macOS 27.3 Golden Gate AppKit.framework NSDocumentTitlebarPopoverView.nib
// (320×124 pt without message, 320×150 pt with message).
Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property string message: ""
    property string documentName: ""
    onDocumentNameChanged: if (nameInput.text !== documentName) nameInput.text = documentName
    property string tags: ""
    onTagsChanged: if (tagsInput.text !== tags) tagsInput.text = tags
    property string locationLabel: "Documents"
    property bool locked: false
    property bool canMove: true
    property bool forceFocus: false
    property bool nameSelected: false

    readonly property real yShift: message.length > 0 ? 25 : 0

    implicitWidth: 320
    implicitHeight: 124 + yShift
    width: implicitWidth
    height: implicitHeight
    radius: 17
    color: Theme.dark ? "#464545" : "#faf9f9"
    border.width: 1
    border.color: (Theme.increaseContrast || Theme.showBorders) ? (Theme.dark ? "#a4a2a2" : "#8c8c8c") : (Theme.dark ? "#6d6b6b" : "#f0f0f0")

    Platform.Menu {
        id: editMenu
        property var field: null
        onAboutToShow: { const w = root.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen++; }
        onAboutToHide: { const w = root.Window.window; if (w && w.menusOpen !== undefined) w.menusOpen = Math.max(0, w.menusOpen - 1); }
        Platform.MenuItem { text: qsTr("Undo"); enabled: editMenu.field !== null && Boolean(editMenu.field.canUndo); onTriggered: if (editMenu.field) editMenu.field.undo() }
        Platform.MenuItem { text: qsTr("Redo"); enabled: editMenu.field !== null && Boolean(editMenu.field.canRedo); onTriggered: if (editMenu.field) editMenu.field.redo() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Cut"); enabled: editMenu.field !== null && !editMenu.field.readOnly && editMenu.field.selectedText.length > 0; onTriggered: if (editMenu.field) editMenu.field.cut() }
        Platform.MenuItem { text: qsTr("Copy"); enabled: editMenu.field !== null && editMenu.field.selectedText.length > 0; onTriggered: if (editMenu.field) editMenu.field.copy() }
        Platform.MenuItem { text: qsTr("Paste"); enabled: editMenu.field !== null && !editMenu.field.readOnly && editMenu.field.canPaste; onTriggered: if (editMenu.field) editMenu.field.paste() }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Select All"); enabled: editMenu.field !== null && editMenu.field.text.length > 0; onTriggered: if (editMenu.field) editMenu.field.selectAll() }
    }

    signal locationClicked()
    signal committed()
    signal cancelled()
    signal lockToggled(bool locked)

    function focusName() {
        nameInput.forceActiveFocus();
        nameInput.selectAll();
    }

    readonly property color titleInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color labelInk: Theme.dark ? "#bebdbd" : "#787878"
    readonly property color ctrlFill: Theme.dark ? "#565555" : "#f5f5f5"
    readonly property color ctrlInk: Theme.dark ? "#e8e8e8" : "#1c1c1c"
    readonly property color ctrlMutedInk: Theme.dark ? "#8e8e8e" : "#9d9d9d"
    readonly property color fieldFill: Theme.dark ? "#201e1e" : "#ffffff"
    readonly property color tagsFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color fieldBorder: (Theme.increaseContrast || Theme.showBorders) ? (Theme.dark ? "#969595" : "#8c8c8c") : (Theme.dark ? "#555454" : "#e2e2e2")
    readonly property color focusOuter: Theme.dark ? "#4182b0" : "#92b2f6"
    readonly property color focusInner: Theme.dark ? "#4b89b6" : "#84a5ea"
    readonly property color selFill: Theme.dark ? "#3f638b" : "#b3d7ff"

    Text {
        visible: root.message.length > 0
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 10; width: 280; height: 16
        horizontalAlignment: Text.AlignLeft
        text: root.message
        textFormat: Text.PlainText
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(13, text)
        font.variableAxes: Theme.axesFor(13, Theme.dark)
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Name row
    Text {
        anchors.left: parent.left
        anchors.leftMargin: 17
        y: root.yShift + 23; width: 45.5; height: 16
        text: qsTr("Name:")
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(13, text)
        font.variableAxes: Theme.axesFor(13, Theme.dark)
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
    Rectangle {
        id: nameBox
        readonly property bool focused: nameInput.activeFocus || root.forceFocus
        anchors.left: parent.left
        anchors.leftMargin: 70.5
        y: root.yShift + 18; width: 230.5; height: 25; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: focused ? root.focusInner : root.fieldBorder

        Rectangle {
            visible: nameBox.focused
            anchors.fill: parent
            anchors.margins: -2.5
            radius: 9.5
            color: "transparent"
            border.width: 3
            border.color: root.focusOuter
        }

        // Visual selection highlight when requested by sheet/shot harness
        Rectangle {
            visible: root.nameSelected && root.documentName.length > 0
            anchors.left: parent.left
            anchors.leftMargin: 7
            y: 4.5
            width: Math.min(parent.width - 14, nameMetrics.advanceWidth - 0.5)
            height: parent.height - 9.0
            radius: 0
            color: root.selFill
        }
        TextMetrics {
            id: nameMetrics
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, Theme.dark)
            text: root.documentName
        }

        TextInput {
            id: nameInput
            objectName: "nameInput"
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.right: parent.right
            anchors.rightMargin: 7
            y: 0; height: parent.height
            horizontalAlignment: TextInput.AlignLeft
            topPadding: 0.5
            text: root.documentName
            onTextChanged: root.documentName = text
            color: Theme.dark ? "#ffffff" : "#000000"
            selectionColor: root.selFill
            selectedTextColor: Theme.dark ? "#ffffff" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, Theme.dark)
            verticalAlignment: TextInput.AlignVCenter
            renderType: Text.NativeRendering
            selectByMouse: true
            clip: true
            Accessible.role: Accessible.EditableText
            Accessible.name: qsTr("Name")
            KeyNavigation.tab: tagsInput
            onAccepted: root.committed()
            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } root.cancelled(); }
            Keys.onPressed: event => {
                if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                    root.cancelled();
                    event.accepted = true;
                }
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => { mouse.accepted = true; editMenu.field = nameInput; editMenu.open(); }
            }
        }
    }

    // Tags row
    Text {
        anchors.left: parent.left
        anchors.leftMargin: 17
        y: root.yShift + 56; width: 45.5; height: 16
        text: qsTr("Tags:")
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(13, text)
        font.variableAxes: Theme.axesFor(13, Theme.dark)
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
    Rectangle {
        id: tagsBox
        anchors.left: parent.left
        anchors.leftMargin: 70.5
        y: root.yShift + 52; width: 230.5; height: 24; radius: 7
        color: root.tagsFill
        border.width: 1
        border.color: tagsInput.activeFocus ? root.focusInner : root.fieldBorder
        Rectangle {
            visible: tagsInput.activeFocus
            anchors.fill: parent
            anchors.margins: -2.5
            radius: 9.5
            color: "transparent"
            border.width: 3
            border.color: root.focusOuter
        }
        TextInput {
            id: tagsInput
            objectName: "tagsInput"
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.right: parent.right
            anchors.rightMargin: 8
            y: 0; height: parent.height
            horizontalAlignment: TextInput.AlignLeft
            text: root.tags
            onTextChanged: root.tags = text
            color: root.ctrlInk
            selectionColor: root.selFill
            selectedTextColor: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, Theme.dark)
            verticalAlignment: TextInput.AlignVCenter
            renderType: Text.NativeRendering
            selectByMouse: true
            clip: true
            Accessible.role: Accessible.EditableText
            Accessible.name: qsTr("Tags")
            KeyNavigation.backtab: nameInput
            KeyNavigation.tab: whereBtn.enabled ? whereBtn : lockBtn
            onAccepted: root.committed()
            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } root.cancelled(); }
            Keys.onPressed: event => {
                if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                    root.cancelled();
                    event.accepted = true;
                }
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => { mouse.accepted = true; editMenu.field = tagsInput; editMenu.open(); }
            }
        }
    }

    // Where row
    Text {
        anchors.left: parent.left
        anchors.leftMargin: 17.5
        y: root.yShift + 88.5; width: 45.5; height: 16
        text: qsTr("Where:")
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(13, text)
        font.variableAxes: Theme.axesFor(13, Theme.dark)
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
    Rectangle {
        id: whereBtn
        objectName: "whereBtn"
        anchors.left: parent.left
        anchors.leftMargin: 71.5
        y: root.yShift + 85; width: 196.5; height: 24; radius: 6
        color: root.ctrlFill
        enabled: root.canMove
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.fieldBorder
        activeFocusOnTab: root.canMove
        KeyNavigation.backtab: tagsInput
        KeyNavigation.tab: lockBtn
        Accessible.role: Accessible.ComboBox
        Accessible.name: qsTr("Where: %1").arg(root.locationLabel)
        Keys.onSpacePressed: event => { if (root.canMove) { root.locationClicked(); event.accepted = true; } }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (root.canMove) { root.locationClicked(); event.accepted = true; } }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (root.canMove) { root.locationClicked(); event.accepted = true; } }
        Keys.onDownPressed: event => { if (root.canMove) { root.locationClicked(); event.accepted = true; } }
        Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.cancelled(); event.accepted = true; }
        Keys.onPressed: event => {
            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                root.cancelled();
                event.accepted = true;
            }
        }
        Rectangle {
            visible: whereBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: 9
            color: "transparent"
            border.width: 3
            border.color: root.focusOuter
        }

        // Blue folder icon matching macOS 27.3 Where popup (169..209, y=181..205 at 2x)
        Canvas {
            anchors.left: parent.left
            anchors.leftMargin: 12.5
            y: 5.0; width: 15.5; height: 13.5
            property bool darkMode: Theme.dark
            property bool active: root.canMove
            onDarkModeChanged: requestPaint()
            onActiveChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.globalAlpha = 1.0
                // Back tab (desaturated faded palette when Where is disabled / canMove=false)
                ctx.fillStyle = active
                    ? (darkMode ? "#4c88c4" : "#78baf0")
                    : (darkMode ? "#7693a2" : "#cce5f2")
                ctx.beginPath()
                ctx.moveTo(1.5, 0.75)
                ctx.lineTo(5.8, 0.75)
                ctx.lineTo(7.4, 2.35)
                ctx.lineTo(13.8, 2.35)
                ctx.quadraticCurveTo(14.8, 2.35, 14.8, 3.35)
                ctx.lineTo(14.8, 11.75)
                ctx.quadraticCurveTo(14.8, 12.75, 13.8, 12.75)
                ctx.lineTo(1.5, 12.75)
                ctx.quadraticCurveTo(0.5, 12.75, 0.5, 11.75)
                ctx.lineTo(0.5, 1.75)
                ctx.quadraticCurveTo(0.5, 0.75, 1.5, 0.75)
                ctx.closePath()
                ctx.fill()
                // Front flap
                ctx.fillStyle = active
                    ? (darkMode ? "#5c9bd8" : "#9bd0f7")
                    : (darkMode ? "#5a8ca3" : "#afdcf1")
                ctx.beginPath()
                ctx.roundedRect(0.5, 3.35, 14.3, 9.4, 1.6, 1.6)
                ctx.fill()
            }
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 30
            anchors.right: parent.right
            anchors.rightMargin: 18
            horizontalAlignment: Text.AlignLeft
            y: -0.5; height: 24
            text: root.locationLabel
            textFormat: Text.PlainText
            color: root.canMove ? root.ctrlInk : root.ctrlMutedInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, Theme.dark)
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 9
            y: 5.25; width: 10; height: 14
            property color ink: root.canMove ? root.ctrlInk : root.ctrlMutedInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.38
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.1, 5.4); ctx.lineTo(5.0, 2.5); ctx.lineTo(7.9, 5.4)
                ctx.moveTo(2.1, 8.6); ctx.lineTo(5.0, 11.5); ctx.lineTo(7.9, 8.6)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canMove
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.locationClicked()
        }
    }

    // Padlock toggle
    Canvas {
        id: lockBtn
        objectName: "lockBtn"
        anchors.left: parent.left
        anchors.leftMargin: 278.5
        y: root.yShift + 88; width: 16; height: 16
        property bool isLocked: root.locked
        property color ink: Theme.dark ? "#7d7c7c" : "#c5c5c5"
        activeFocusOnTab: true
        KeyNavigation.backtab: whereBtn.enabled ? whereBtn : tagsInput
        KeyNavigation.tab: nameInput
        Accessible.role: Accessible.CheckBox
        Accessible.name: qsTr("Locked")
        Accessible.checked: root.locked
        Keys.onSpacePressed: event => { root.locked = !root.locked; root.lockToggled(root.locked); event.accepted = true; }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.locked = !root.locked; root.lockToggled(root.locked); event.accepted = true; }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.locked = !root.locked; root.lockToggled(root.locked); event.accepted = true; }
        Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.cancelled(); event.accepted = true; }
        Keys.onPressed: event => {
            if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                root.cancelled();
                event.accepted = true;
            }
        }
        Rectangle {
            visible: lockBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: 5
            color: "transparent"
            border.width: 2.5
            border.color: root.focusOuter
        }
        onIsLockedChanged: requestPaint()
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = ink
            ctx.fillStyle = ink
            ctx.lineWidth = 1.45
            ctx.beginPath()
            if (isLocked) {
                ctx.arc(7.8, 5.6, 2.7, Math.PI, 0, false)
                ctx.lineTo(10.5, 8.2)
                ctx.moveTo(5.1, 5.6)
                ctx.lineTo(5.1, 8.2)
            } else {
                ctx.arc(11.7, 5.4, 2.8, Math.PI, 0, false)
                ctx.lineTo(14.5, 7.8)
                ctx.moveTo(8.9, 5.4)
                ctx.lineTo(8.9, 8.2)
            }
            ctx.stroke()
            ctx.beginPath()
            ctx.roundedRect(3.2, 8.2, 8.8, 6.4, 1.5, 1.5)
            ctx.fill()
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.locked = !root.locked;
                root.lockToggled(root.locked);
            }
        }
    }
}
