import QtQuick
import Ambrosia

// Shared macOS Find & Replace panel, pixel-matched to macOS 26
// AppKit.framework NSFindPanel.nib (528×158 pt).
Rectangle {
    id: root

    implicitWidth: 528
    implicitHeight: 158
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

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

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color mutedInk: Theme.dark ? "#7d7d7d" : "#7b7b7b"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color comboBtnFill: Theme.dark ? "#2b2b2b" : "#e8e8e8"
    readonly property color checkOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color checkOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkOnTick: Theme.dark ? "#e1e1e1" : "#202020"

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
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: chk.checked = !chk.checked }
    }

    component ActionBtn: Rectangle {
        id: btn
        property string label: ""
        signal triggered()
        height: 24; radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: btn.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: btn.triggered() }
    }

    Text { x: 18; y: 16; width: 72.5; height: 14; text: "Find:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    ComboBoxField { x: 97.5; y: 9; value: root.findText; onValueChanged: root.findText = value }

    Text { x: 18; y: 48; width: 72.5; height: 14; text: "Replace with:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    ComboBoxField { x: 97.5; y: 41; value: root.replaceText; onValueChanged: root.replaceText = value }

    Text {
        x: 18; y: 84; width: 74.5; height: 14
        text: root.statusText
        color: root.mutedInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    CheckRow { x: 98.5; y: 82; width: 92.5; label: "Ignore case"; checked: root.ignoreCase; onCheckedChanged: root.ignoreCase = checked }
    CheckRow { x: 199; y: 82; width: 100; label: "Wrap around"; checked: root.wrapAround; onCheckedChanged: root.wrapAround = checked }

    Rectangle {
        x: 358; y: 78; width: 150; height: 24; radius: 6
        color: root.ctrlFill
        Text {
            x: 12; y: 0; width: parent.width - 30; height: 24
            text: root.matchMode
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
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
    }

    ActionBtn { x: 20; y: 118; width: 91; label: "Replace All"; onTriggered: root.replaceAllClicked() }
    ActionBtn { x: 119; y: 118; width: 72.5; label: "Replace"; onTriggered: root.replaceClicked() }
    ActionBtn { x: 199.5; y: 118; width: 115; label: "Replace & Find"; onTriggered: root.replaceAndFindClicked() }
    ActionBtn { x: 347; y: 118; width: 76.5; label: "Previous"; onTriggered: root.previousClicked() }
    ActionBtn { x: 431.5; y: 118; width: 76.5; label: "Next"; onTriggered: root.nextClicked() }
}
