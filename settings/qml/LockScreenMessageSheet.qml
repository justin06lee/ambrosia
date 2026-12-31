// LockScreenMessageSheet.qml — macOS 27.3 Lock Screen / Login Window Message editor sheet
// Nib: Computer Name.appex/EditMessagePanel.nib (405x122)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 405
    implicitHeight: 122
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool hostedInSheet: false
    property bool matchNib: false

    property string messageText: ""
    onMessageTextChanged: if (msgEdit.text !== messageText) msgEdit.text = messageText
    property string placeholderText: matchNib ? "This is a placeholder to test things" : qsTr("Enter a lock screen message\u2026")
    function focusInput() {
        msgEdit.forceActiveFocus();
        msgEdit.cursorPosition = msgEdit.text.length;
    }

    signal cancelled()
    signal messageEdited(string message)
    signal accepted(string message)

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.hostedInSheet) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelled()
    }
    Shortcut {
        sequences: ["Ctrl+Return", "Meta+Return", "Ctrl+Enter", "Meta+Enter"]
        enabled: root.visible
        onActivated: root.accepted(msgEdit.text)
    }

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color placeholderColor: "#b7b7b7"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    color: bgColor

    Text {
        anchors.left: parent.left; anchors.leftMargin: 18; y: 24; width: 63
        horizontalAlignment: Text.AlignRight
        text: qsTr("Message:")
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    // Outer-1pt multi-line field (x=86..386, y=19..59)
    Canvas {
        id: msgBox
        anchors.left: parent.left; anchors.leftMargin: 86; y: 19; width: 300; height: 40
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldFill
            ctx.strokeStyle = root.fieldBorder
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, 299.0, 39.0, 6.5, 6.5)
            ctx.fill()
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { msgBox.requestPaint() }
        }

        Text {
            visible: msgEdit.text.length === 0
            anchors.left: parent.left; anchors.leftMargin: 5; y: 5; width: 290
            text: root.placeholderText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderColor
        }

        TextEdit {
            id: msgEdit
            objectName: "lockMsgInput"
            anchors.left: parent.left; anchors.leftMargin: 5; y: 5; width: 290; height: 30
            text: root.messageText
            textFormat: TextEdit.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, root.dark)
            color: root.labelColor
            wrapMode: TextEdit.Wrap
            clip: true
            onTextChanged: {
                if (!root.hostedInSheet && root.messageText !== text)
                    root.messageText = text;
                root.messageEdited(text);
            }
        }
    }

    Rectangle {
        objectName: "lockMsgCancelBtn"
        anchors.left: parent.left; anchors.leftMargin: 229; y: 78; width: 72; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, root.dark)
            renderType: Text.NativeRendering
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        objectName: "lockMsgOkBtn"
        anchors.left: parent.left; anchors.leftMargin: 313; y: 78; width: 72; height: 24; radius: 6
        color: okMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: qsTr("OK")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: Theme.axesFor(13, root.dark)
            renderType: Text.NativeRendering
            color: root.controlTextColor
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted(msgEdit.text)
        }
    }
}
