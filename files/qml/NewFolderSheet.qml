import QtQuick
import Ambrosia

// Finder New Folder prompt sheet (320x182 pt, measured offscreen from
// macOS 27.3 Finder.app NewFolderWindow.nib).
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: qsTr("New Folder")
    property string parentFolderName: matchNib ? "^0" : ""
    property string folderName: ""
    property string errorText: matchNib ? "Error Message" : ""

    function focusInput() {
        folderInput.forceActiveFocus();
        folderInput.selectAll();
    }
    function submit() {
        const clean = folderName.trim();
        if (clean === "") {
            errorText = qsTr("Enter a name for the new folder.");
            return;
        }
        if (clean === "." || clean === ".." || clean.indexOf("/") >= 0) {
            errorText = qsTr("Folder names can’t contain “/”.");
            return;
        }
        errorText = "";
        accepted(clean);
    }

    signal accepted(string name)
    signal cancelled()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.matchNib) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelled()
    }

    implicitWidth: 320
    implicitHeight: 182

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#484747" : "#dcdcdc"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 20.5
            width: 280
            text: root.headingText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 46.5
            width: 280
            elide: Text.ElideRight
            text: qsTr("Name of new folder inside “%1”:").arg(root.parentFolderName)
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        // Folder name text field (19, 69, 282x26, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 19; y: 69
            width: 282; height: 26
            radius: 7
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldRim
            TextInput {
                id: folderInput
                objectName: "newFolderNameInput"
                anchors.fill: parent
                anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: root.folderName
                onTextEdited: { root.folderName = text; root.errorText = ""; }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } root.submit(); event.accepted = true; }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } root.submit(); event.accepted = true; }
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                clip: true
            }
        }

        Text {
            visible: root.errorText.length > 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: 104.5
            text: root.errorText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Rectangle {
            id: cancelBtn
            anchors.left: parent.left; anchors.leftMargin: 161.5; y: 138; width: 66; height: 24; radius: 7
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Cancel")
            Keys.onSpacePressed: (event) => { root.cancelled(); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.cancelled(); event.accepted = true; }
            Rectangle {
                visible: cancelBtn.activeFocus
                anchors.fill: parent; anchors.margins: -3; radius: 10
                color: "transparent"; border.width: 2.5
                border.color: root.dark ? "#286d9b" : "#97b7fb"
            }
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Cancel"); color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; objectName: "newFolderCancelBtn"; anchors.fill: parent; onClicked: root.cancelled() }
        }

        Rectangle {
            id: createBtn
            anchors.left: parent.left; anchors.leftMargin: 235.5; y: 138; width: 64.5; height: 24; radius: 7
            color: createMa.pressed ? root.btnPressed : root.btnBg
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Create")
            Keys.onSpacePressed: (event) => { root.submit(); event.accepted = true; }
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } root.submit(); event.accepted = true; }
            Rectangle {
                visible: createBtn.activeFocus
                anchors.fill: parent; anchors.margins: -3; radius: 10
                color: "transparent"; border.width: 2.5
                border.color: root.dark ? "#286d9b" : "#97b7fb"
            }
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Create"); color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea { id: createMa; objectName: "newFolderCreateBtn"; anchors.fill: parent; onClicked: root.submit() }
        }
    }

    FocusTrap {
        target: root
        active: root.visible && !root.matchNib
        initialFocus: folderInput
        selectInitialText: true
    }
}
