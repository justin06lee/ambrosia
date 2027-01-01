import QtQuick
import Ambrosia
import Mail

// Mail Message Headers sheet (346x231 pt, measured offscreen from macOS 27.3
// Mail.app RulesPreferences.nib).
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool matchNib: false
    property var headers: []
    property int selectedIndex: -1
    property string errorText: ""

    signal addHeaderRequested()
    signal accepted(var headers)
    signal cancelled()

    implicitWidth: 346
    implicitHeight: 231

    function isValidHeaderName(raw) {
        const s = String(raw || "").trim();
        if (s.length === 0 || s.length > 128)
            return false;
        for (let i = 0; i < s.length; ++i) {
            const c = s.charCodeAt(i);
            if (c < 33 || c > 126 || c === 58) // printable ASCII except ':'
                return false;
        }
        return true;
    }

    function commitDraftHeader() {
        const clean = headerInput.text.trim();
        if (clean === "") {
            errorText = "Enter a header name (for example, X-Mailer).";
            return false;
        }
        if (!isValidHeaderName(clean)) {
            errorText = "Header names cannot contain spaces or colons.";
            return false;
        }
        errorText = "";
        const cur = Array.isArray(headers) ? headers.slice() : [];
        if (!cur.some(h => String(h).toLowerCase() === clean.toLowerCase()))
            cur.push(clean);
        headers = cur;
        selectedIndex = cur.length - 1;
        headerInput.text = "";
        return true;
    }

    function removeSelected() {
        if (!Array.isArray(headers) || selectedIndex < 0 || selectedIndex >= headers.length)
            return;
        const cur = headers.slice();
        cur.splice(selectedIndex, 1);
        headers = cur;
        selectedIndex = cur.length > 0 ? Math.min(selectedIndex, cur.length - 1) : -1;
    }

    function submitAll() {
        // Never silently drop a header typed in the field when OK/Return is pressed.
        if (!matchNib && headerInput.text.trim() !== "") {
            if (!commitDraftHeader())
                return;
        }
        accepted(headers);
    }

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.matchNib) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelled()
    }
    Shortcut {
        sequences: ["Return", "Enter"]
        enabled: root.visible && !root.matchNib && !headerInput.activeFocus
        onActivated: root.submitAll()
    }

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e5e5e5" : "#262626"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableRim: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color hdrSep: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrSubSep: dark ? "#323232" : "#e8e8e8"
    readonly property color colTick: dark ? "#444444" : "#e5e5e5"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // Table box (20, 20, 306x130 when live so inline add field fits cleanly; 306x157 in matchNib)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20
            width: 306; height: root.matchNib ? 157 : 124
            color: root.tableBg
            border.width: 1
            border.color: root.tableRim

            // Header label
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 10
                y: 8.5
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Header")
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            // Column divider tick
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 260
                y: 7
                width: 1; height: 16
                color: root.colTick
            }

            // Header bottom hairline
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 1
                anchors.right: parent.right
                anchors.rightMargin: 1
                y: 28
                height: 1
                color: root.hdrSep
            }
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 1
                anchors.right: parent.right
                anchors.rightMargin: 1
                y: 29
                height: 0.5
                color: root.hdrSubSep
            }

            ListView {
                anchors.left: parent.left
                anchors.leftMargin: 1
                anchors.right: parent.right
                anchors.rightMargin: 1
                y: 30
                height: parent.height - 31
                clip: true
                model: root.headers
                ScrollKeeper { scopeKey: "headers"; keyRole: "$self" }
                delegate: Item {
                    required property string modelData
                    required property int index
                    objectName: "msgHeaderRow_" + index
                    width: ListView.view ? ListView.view.width : 304
                    height: 20
                    Rectangle {
                        anchors.fill: parent
                        color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                    }
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 9
                        anchors.right: parent.right
                        anchors.rightMargin: 9
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData
                        color: index === root.selectedIndex ? "#ffffff" : root.ink
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }

        // Inline new-header input (live mode only; hidden in matchNib)
        Rectangle {
            visible: !root.matchNib
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 150
            width: 306; height: 22
            radius: 5
            color: root.tableBg
            border.width: headerInput.activeFocus ? 2 : 1
            border.color: headerInput.activeFocus ? Theme.accent.bg : root.tableRim
            TextInput {
                id: headerInput
                objectName: "msgHeaderAddInput"
                anchors { fill: parent; leftMargin: 7; rightMargin: 7 }
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: TextInput.AlignVCenter
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 12
                clip: true
                selectByMouse: true
                onTextEdited: root.errorText = ""
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } root.commitDraftHeader(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } root.commitDraftHeader(); }
                Text {
                    visible: headerInput.text === ""
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    text: qsTr("Add header (e.g. X-Mailer, List-Id)")
                    color: root.dark ? "#7a7a7a" : "#8c8c8c"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                }
            }
        }

        Text {
            objectName: "msgHeaderErrorLabel"
            visible: !root.matchNib && root.errorText !== ""
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 173
            width: 306
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: root.errorText
            color: Theme.color.palette.red
            font.family: Theme.uiFont
            font.pixelSize: 10
            renderType: Text.NativeRendering
        }

        // "+" button (20, 187, 37.5x24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 187
            width: 37.5; height: 24
            radius: 7
            color: addMa.pressed ? root.btnPressed : root.btnBg

            Rectangle {
                anchors.centerIn: parent
                width: 10; height: 1.15
                radius: 0.5
                color: root.ink
            }
            Rectangle {
                anchors.centerIn: parent
                width: 1.15; height: 10
                radius: 0.5
                color: root.ink
            }

            MouseArea {
                id: addMa
                objectName: "msgHeaderAddBtn"
                anchors.fill: parent
                onClicked: {
                    if (root.matchNib)
                        root.addHeaderRequested();
                    else
                        root.commitDraftHeader();
                }
            }
        }

        // "-" remove button (live mode only)
        Rectangle {
            visible: !root.matchNib
            anchors.left: parent.left
            anchors.leftMargin: 63
            y: 187
            width: 37.5; height: 24
            radius: 7
            opacity: root.selectedIndex >= 0 ? 1.0 : 0.45
            color: remMa.pressed ? root.btnPressed : root.btnBg
            Rectangle {
                anchors.centerIn: parent
                width: 10; height: 1.15
                radius: 0.5
                color: root.ink
            }
            MouseArea {
                id: remMa
                objectName: "msgHeaderRemoveBtn"
                anchors.fill: parent
                enabled: root.selectedIndex >= 0
                onClicked: root.removeSelected()
            }
        }

        // Cancel button (174, 187, 70x24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 174
            y: 187
            width: 70; height: 24
            radius: 7
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: cancelMa
                objectName: "msgHeaderCancelBtn"
                anchors.fill: parent
                onClicked: root.cancelled()
            }
        }

        // OK button (256, 187, 70x24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 256
            y: 187
            width: 70; height: 24
            radius: 7
            color: okMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                objectName: "msgHeaderOkBtn"
                anchors.fill: parent
                onClicked: root.submitAll()
            }
        }
    }
    FocusTrap {
        active: root.visible && !root.matchNib
        target: root
    }
}
