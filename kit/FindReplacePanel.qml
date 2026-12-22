import QtQuick
import Qt.labs.platform as Platform
import Ambrosia

// Shared macOS Find & Replace panel, pixel-matched to macOS 27.3
// AppKit.framework NSFindPanel.nib (528×158 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 528
    implicitHeight: 158
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string findText: ""
    property string replaceText: ""
    property string statusText: ""
    property bool ignoreCase: true
    property bool wrapAround: true
    property string matchMode: "Contains"

    signal replaceAllClicked()
    signal replaceClicked()
    signal replaceAndFindClicked()
    signal previousClicked()
    signal nextClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color mutedInk: dark ? "#7d7d7d" : "#7b7b7b"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color comboBtnFill: dark ? "#323232" : "#ececec"
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: activeControls
        ? "#007aff"
        : (dark ? "#434141" : "#dbdbdb")
    readonly property color checkOnTick: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")

    component ComboBoxField: Rectangle {
        id: cb
        property string value: ""
        width: 411.5; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8; y: 0; width: parent.width - 36; height: 26
            text: cb.value
            onTextChanged: cb.value = text
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
        }

        Rectangle {
            x: 383; y: 4; width: 23.5; height: 17.5; radius: 4.5
            color: root.comboBtnFill
            Canvas {
                anchors.centerIn: parent
                width: 10; height: 10
                property color ink: root.ctrlInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.45
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.0, 3.8); ctx.lineTo(5.0, 6.8); ctx.lineTo(8.0, 3.8)
                    ctx.stroke()
                }
            }
        }
    }

    component CheckRow: Item {
        id: chk
        property string label: ""
        property bool checked: false
        height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: chk.checked ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: chk.checked
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0; height: 16
            text: chk.label
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: chk.checked = !chk.checked }
    }

    component ActionBtn: Rectangle {
        id: btn
        property string label: ""
        signal triggered()
        height: 24; radius: 7
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: btn.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: btn.triggered() }
    }

    Text { x: 18; y: 16; width: 72.5; height: 14; text: "Find:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    ComboBoxField { x: 97.5; y: 9; value: root.findText; onValueChanged: root.findText = value }

    Text { x: 18; y: 48; width: 72.5; height: 14; text: "Replace with:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    ComboBoxField { x: 97.5; y: 41; value: root.replaceText; onValueChanged: root.replaceText = value }

    Text {
        x: 18; y: 84; width: 74.5; height: 14
        text: root.statusText
        color: root.mutedInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    CheckRow { x: 98.5; y: 82; width: 92.5; label: "Ignore case"; checked: root.ignoreCase; onCheckedChanged: root.ignoreCase = checked }
    CheckRow { x: 199; y: 82; width: 100; label: "Wrap around"; checked: root.wrapAround; onCheckedChanged: root.wrapAround = checked }

    Rectangle {
        id: matchModeBtn
        x: 358; y: 78; width: 150; height: 24; radius: 7
        color: root.ctrlFill
        Text {
            x: 12; y: 0; width: parent.width - 30; height: 24
            text: root.matchMode
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: matchModeMenu.open(matchModeBtn)
        }
        Platform.Menu {
            id: matchModeMenu
            Platform.MenuItem { text: "Contains"; checkable: true; checked: root.matchMode === "Contains"; onTriggered: root.matchMode = "Contains" }
            Platform.MenuItem { text: "Starts with"; checkable: true; checked: root.matchMode === "Starts with"; onTriggered: root.matchMode = "Starts with" }
            Platform.MenuItem { text: "Full word"; checkable: true; checked: root.matchMode === "Full word"; onTriggered: root.matchMode = "Full word" }
        }
    }

    ActionBtn { x: 20; y: 118; width: 91; label: "Replace All"; onTriggered: root.replaceAllClicked() }
    ActionBtn { x: 119; y: 118; width: 72.5; label: "Replace"; onTriggered: root.replaceClicked() }
    ActionBtn { x: 199.5; y: 118; width: 115; label: "Replace & Find"; onTriggered: root.replaceAndFindClicked() }
    ActionBtn { x: 347; y: 118; width: 76.5; label: "Previous"; onTriggered: root.previousClicked() }
    ActionBtn { x: 431.5; y: 118; width: 76.5; label: "Next"; onTriggered: root.nextClicked() }
}
