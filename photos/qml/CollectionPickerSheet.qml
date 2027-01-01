import QtQuick
import Ambrosia

// Photos "Add X Photos to Item" collection picker sheet, pixel-matched to
// macOS 27.3's IPXCollectionPicker.nib (418×169 pt) in Dark & Light.
Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool matchNib: false
    property string heading: qsTr("Add X Photos to Item")
    property string itemLabel: qsTr("Item:")
    property string nameLabel: qsTr("Item Name:")
    property var items: matchNib ? ["Item 1", "Item 2", "Item 3"] : []
    property int currentIndex: 0
    // Index in `items` that enables the free-text `itemName` field (-1 = always enabled).
    property int newItemIndex: -1
    property string itemName: ""
    property string errorText: ""
    property bool menuOpen: false

    readonly property bool nameEditable: newItemIndex < 0 || currentIndex === newItemIndex

    signal accepted(int index, string name)
    signal cancelled()

    function submit() {
        if (newItemIndex >= 0 && currentIndex === newItemIndex && String(itemName || "").trim() === "") {
            errorText = qsTr("Enter a name for the new album.");
            return;
        }
        errorText = "";
        menuOpen = false;
        accepted(currentIndex, String(itemName || "").trim());
    }

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: root.visible && !root.matchNib
        onActivated: {
            if (root.menuOpen)
                root.menuOpen = false;
            else
                root.cancelled();
        }
    }
    Shortcut {
        sequences: ["Return", "Enter"]
        enabled: root.visible && !root.matchNib && !root.menuOpen
        onActivated: root.submit()
    }

    implicitWidth: 418
    implicitHeight: 169
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 25
        y: 20.5
        width: 370
        text: root.heading
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 16
        width: 103
        horizontalAlignment: Text.AlignRight
        y: 56.5
        text: root.itemLabel
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        id: popupBtn
        objectName: "collectionPickerPopup"
        anchors.left: parent.left
        anchors.leftMargin: 127.5
        y: 52
        width: 220.5
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 22
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: root.items[root.currentIndex] || ""
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 8
            y: 4.5
            width: 12
            height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.8, 6.0);
                ctx.lineTo(6.0, 2.8);
                ctx.lineTo(9.2, 6.0);
                ctx.moveTo(2.8, 9.4);
                ctx.lineTo(6.0, 12.6);
                ctx.lineTo(9.2, 9.4);
                ctx.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.menuOpen = !root.menuOpen
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 16
        width: 103.5
        horizontalAlignment: Text.AlignRight
        y: 89.5
        text: root.nameLabel
        opacity: root.nameEditable ? 1.0 : 0.45
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 126.5
        y: 85
        width: 222.5
        height: 24
        radius: 7
        opacity: root.nameEditable ? 1.0 : 0.45
        color: root.fieldFill
        border.width: nameInput.activeFocus ? 2 : 1
        border.color: nameInput.activeFocus ? Theme.accent.bg : root.fieldBorder

        TextInput {
            id: nameInput
            objectName: "collectionPickerNameInput"
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            enabled: root.nameEditable
            text: root.itemName
            onTextEdited: { root.itemName = text; root.errorText = ""; }
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            selectByMouse: true
            clip: true
        }
    }

    Text {
        objectName: "collectionPickerErrorLabel"
        visible: root.errorText !== ""
        anchors.left: parent.left
        anchors.leftMargin: 25
        y: 128
        width: 220
        elide: Text.ElideRight
        text: root.errorText
        color: Theme.color.palette.red
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 254
        y: 125
        width: 66
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: qsTr("Cancel")
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            objectName: "collectionPickerCancelBtn"
            anchors.fill: parent
            onClicked: { root.menuOpen = false; root.cancelled(); }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 332
        y: 125
        width: 66
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: qsTr("OK")
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            objectName: "collectionPickerOkBtn"
            anchors.fill: parent
            onClicked: root.submit()
        }
    }

    // Real dropdown menu for selecting album / "New Album…"
    Rectangle {
        id: popupDropdown
        objectName: "collectionPickerMenu"
        visible: root.menuOpen
        z: 10
        anchors.left: popupBtn.left
        y: popupBtn.y + popupBtn.height + 2
        width: popupBtn.width
        height: Math.min(130, root.items.length * 22 + 8)
        radius: 7
        color: root.dark ? "#2f2d2d" : "#ffffff"
        border.width: 1
        border.color: root.fieldBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 4
            clip: true
            model: root.items
                ScrollKeeper { scopeKey: "collections" }
            delegate: Item {
                required property string modelData
                required property int index
                objectName: "collectionPickerOption_" + index
                width: ListView.view ? ListView.view.width : popupBtn.width - 8
                height: 22
                Rectangle {
                    anchors.fill: parent
                    radius: 4
                    color: index === root.currentIndex ? Theme.accent.bg : "transparent"
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    elide: Text.ElideRight
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: index === root.currentIndex ? "#ffffff" : root.inkPrimary
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.currentIndex = index;
                        root.errorText = "";
                        root.menuOpen = false;
                    }
                }
            }
        }
    }
    FocusTrap {
        active: root.visible && !root.matchNib
        paused: root.menuOpen
        target: root
    }
}
