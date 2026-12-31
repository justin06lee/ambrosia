// macOS 27.3 Golden Gate System Settings Keyboard Add Input Source sheet (IntlPreferences).
// Pixel-matched against macOS 27.3 IPAddInputSourceSheet-win-523x392 (523×392 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 523
    implicitHeight: 392
    width: implicitWidth
    height: implicitHeight

    property bool hostedInSheet: false
    property string searchQuery: ""
    property var items: []
    property string selectedValue: ""
    function submit() {
        if (root.selectedItem !== null)
            root.sourceAdded(root.selectedItem.value);
        root.addRequested();
    }
    readonly property var filteredItems: {
        const q = searchQuery.trim().toLowerCase();
        const src = Array.isArray(items) ? items : [];
        if (q === "") return src;
        return src.filter(it => String(it.text || "").toLowerCase().indexOf(q) >= 0
            || String(it.value || "").toLowerCase().indexOf(q) >= 0);
    }
    readonly property var selectedItem: {
        const list = filteredItems;
        for (let i = 0; i < list.length; ++i)
            if (list[i].value === selectedValue) return list[i];
        return list.length > 0 ? list[0] : null;
    }

    signal cancelled()
    signal addRequested()
    signal sourceAdded(string code)

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelled()
    }

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color buttonInk: dark ? "#e5e5e5" : "#262626"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color grooveEdge: dark ? "#3b3b3b" : "#e7e7e7"
    readonly property color grooveMid: dark ? "#2e2e2e" : "#f2f2f2"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color placeholderColor: dark ? "#adadad" : "#898989"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"

    onDarkChanged: searchGlyph.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 20
        y: 17
        text: qsTr("Browse using language and select an input source to add")
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.letterSpacing: Theme.trackingFor(13, text)
        font.variableAxes: Theme.axesFor(13, root.dark)
        renderType: Text.NativeRendering
    }

    // Left language list well (x:20 y:40 w:183 h:296)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 20
        y: 40
        width: 183
        height: 296
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
        clip: true

        ListView {
            id: sourceList
            objectName: "inputSourceList"
            anchors.fill: parent
            anchors.margins: 1
            model: root.filteredItems
            ScrollKeeper { scopeKey: root.searchQuery }
            clip: true
            delegate: Rectangle {
                required property var modelData
                required property int index
                objectName: "inputSourceRow_" + modelData.value
                width: sourceList.width
                height: 24
                readonly property bool selected: root.selectedItem !== null && root.selectedItem.value === modelData.value
                color: selected ? Theme.accent.bg : "transparent"
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 8
                    width: parent.width - 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.text ?? ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: parent.selected ? "#ffffff" : root.textColor
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.letterSpacing: Theme.trackingFor(12, text)
                    font.variableAxes: Theme.axesFor(12, root.dark)
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedValue = modelData.value
                    onDoubleClicked: {
                        root.selectedValue = modelData.value;
                        root.sourceAdded(modelData.value);
                        root.addRequested();
                    }
                }
            }
        }
    }

    // Right preview area showing selected layout details when populated
    Column {
        visible: root.selectedItem !== null
        anchors.left: parent.left; anchors.leftMargin: 222
        y: 56
        width: 270
        spacing: 6
        Text {
            width: parent.width
            text: root.selectedItem ? String(root.selectedItem.text || "") : ""
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.DemiBold
            font.letterSpacing: Theme.trackingFor(15, text)
            font.variableAxes: Theme.axesFor(15, root.dark, 600)
            renderType: Text.NativeRendering
        }
        Text {
            width: parent.width
            text: root.selectedItem ? qsTr("Layout code: %1").arg(String(root.selectedItem.value || "")) : ""
            textFormat: Text.PlainText
            color: root.placeholderColor
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.letterSpacing: Theme.trackingFor(12, text)
            font.variableAxes: Theme.axesFor(12, root.dark)
            renderType: Text.NativeRendering
        }
    }

    // Right preview top horizontal groove (x:210 y:40 w:293 h:2)
    Rectangle { anchors.left: parent.left; anchors.leftMargin: 210; y: 40.0; width: 293; height: 0.5; color: root.grooveEdge }
    Rectangle { anchors.left: parent.left; anchors.leftMargin: 210; y: 40.5; width: 293; height: 1.0; color: root.grooveMid }
    Rectangle { anchors.left: parent.left; anchors.leftMargin: 210; y: 41.5; width: 293; height: 0.5; color: root.grooveEdge }

    // Bottom-left Search field (x:19 y:347 w:185 h:26 r:13)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 19
        y: 347
        width: 185
        height: 26
        radius: 13
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: searchGlyph
            anchors.left: parent.left; anchors.leftMargin: 8
            y: 6
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.placeholderColor.toString()
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.5, 5.5, 3.8, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(8.4, 8.4)
                ctx.lineTo(11.6, 11.6)
                ctx.stroke()
            }
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 24
            anchors.verticalCenter: parent.verticalCenter
            visible: root.searchQuery.length === 0
            text: qsTr("Search")
            color: root.placeholderColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        TextInput {
            objectName: "inputSourceSearchField"
            anchors.fill: parent
            anchors.leftMargin: 24
            anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchQuery
            onTextEdited: root.searchQuery = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            clip: true
        }
    }

    // Cancel button (x:351 y:348 w:70 h:24)
    Rectangle {
        objectName: "inputSourceCancelBtn"
        anchors.left: parent.left; anchors.leftMargin: 351
        y: 348
        width: 70
        height: 24
        radius: 6
        color: cancelArea.pressed ? (root.dark ? "#464545" : "#dfdfdf") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            color: root.buttonInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelArea
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Add button (x:433 y:348 w:70 h:24)
    Rectangle {
        objectName: "inputSourceAddBtn"
        anchors.left: parent.left; anchors.leftMargin: 433
        y: 348
        width: 70
        height: 24
        radius: 6
        opacity: (root.items.length === 0 || root.selectedItem !== null) ? 1.0 : 0.45
        color: addArea.pressed ? (root.dark ? "#464545" : "#dfdfdf") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: qsTr("Add")
            color: root.buttonInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: addArea
            anchors.fill: parent
            onClicked: {
                if (root.selectedItem !== null)
                    root.sourceAdded(root.selectedItem.value);
                root.addRequested();
            }
        }
    }
}
