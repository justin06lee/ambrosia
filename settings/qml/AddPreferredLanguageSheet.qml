// macOS 27.3 Golden Gate System Settings Add Preferred Language sheet (IntlPreferences).
// Pixel-matched against macOS 27.3 IPAddLanguageSheet-win-515x408 (515×408 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 515
    implicitHeight: 408
    width: implicitWidth
    height: implicitHeight

    property bool hostedInSheet: false
    property string searchQuery: ""
    property bool showUnsupportedNotice: false
    property var items: []
    property string selectedValue: ""
    function submit() {
        if (root.selectedItem !== null)
            root.languageAdded(root.selectedItem.value);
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

    signal helpRequested()
    signal cancelled()
    signal addRequested()
    signal languageAdded(string code)

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelled()
    }

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color buttonInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color placeholderColor: dark ? "#adadad" : "#898989"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"

    onDarkChanged: {
        searchGlyph.requestPaint()
        warnGlyph.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 20
        anchors.right: searchBox.left
        anchors.rightMargin: 8
        y: 24.5
        text: qsTr("Select a preferred language to add")
        elide: Text.ElideRight
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.letterSpacing: Theme.trackingFor(13, text)
        font.variableAxes: Theme.axesFor(13, root.dark)
        renderType: Text.NativeRendering
    }

    // Search field (x:334 y:19 w:162 h:26 r:13)
    Rectangle {
        id: searchBox
        anchors.left: parent.left
        anchors.leftMargin: 334
        y: 19
        width: 162
        height: 26
        radius: 13
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: searchGlyph
            anchors.left: parent.left
            anchors.leftMargin: 8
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
            anchors.left: parent.left
            anchors.leftMargin: 24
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
            objectName: "addLangSearchField"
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

    // Language list well (x:20 y:52 w:475 h:268)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 52
        width: 475
        height: 268
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
        clip: true

        ListView {
            id: langList
            objectName: "addLangList"
            anchors.fill: parent
            anchors.margins: 1
            model: root.filteredItems
            ScrollKeeper { scopeKey: root.searchQuery }
            clip: true
            delegate: Rectangle {
                required property var modelData
                required property int index
                objectName: "addLangRow_" + modelData.value
                width: langList.width
                height: 24
                readonly property bool selected: root.selectedItem !== null && root.selectedItem.value === modelData.value
                color: selected ? Theme.accent.bg : "transparent"
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.right: parent.right
                    anchors.rightMargin: 10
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
                        root.languageAdded(modelData.value);
                        root.addRequested();
                    }
                }
            }
        }
    }

    // Caution triangle badge (x:20 y:329 w:16 h:15)
    Canvas {
        id: warnGlyph
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 329
        width: 16
        height: 15
        visible: root.showUnsupportedNotice
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.beginPath()
            ctx.moveTo(8.0, 1.2)
            ctx.lineTo(14.8, 13.6)
            ctx.lineTo(1.2, 13.6)
            ctx.closePath()
            ctx.fillStyle = "#f5c211"
            ctx.fill()
            ctx.strokeStyle = root.dark ? "#e8e8e8" : "#d6d6d6"
            ctx.lineWidth = 1.1
            ctx.lineJoin = "round"
            ctx.stroke()

            ctx.fillStyle = "#ffffff"
            ctx.fillRect(7.3, 5.0, 1.4, 4.4)
            ctx.beginPath()
            ctx.arc(8.0, 11.2, 0.85, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 44
        anchors.right: parent.right
        anchors.rightMargin: 20
        y: 329
        visible: root.showUnsupportedNotice
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        text: qsTr("While some applications and web pages can use the selected language, it is not fully\nsupported by Ambrosia.")
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    // Circular Help button (x:20 y:364 w:24 h:24)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 364
        width: 24
        height: 24
        radius: 12
        color: helpArea.pressed ? (root.dark ? "#464545" : "#dfdfdf") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.buttonInk
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.variableAxes: ({ opsz: 14 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpArea
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }

    // Cancel button (x:343 y:364 w:70 h:24)
    Rectangle {
        objectName: "addLangCancelBtn"
        anchors.left: parent.left
        anchors.leftMargin: 343
        y: 364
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

    // Add button (x:425 y:364 w:70 h:24)
    Rectangle {
        objectName: "addLangAddBtn"
        anchors.left: parent.left
        anchors.leftMargin: 425
        y: 364
        width: 70
        height: 24
        radius: 6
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
                    root.languageAdded(root.selectedItem.value);
                root.addRequested();
            }
        }
    }
}
