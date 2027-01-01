import QtQuick
import QtQuick.Effects
import Ambrosia

// The window asking before it does something that can't be taken back (a
// Save panel writing over a file, a tag deleted): the window dims and a
// card asks, Cancel the default as on a Mac.
Rectangle {
    id: alert
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var finder
    property string name
    property string title
    property string detail
    property string acceptText
    // What the other button does; replaced() when it is null.
    property var then: null
    // The default button's own words and what it does besides closing the
    // card ("Keep .txt" for a changed extension); Cancel and nothing.
    property string cancelText: qsTr("Cancel")
    property var otherwise: null
    property int focusedBtn: -1
    signal replaced()

    function accept() {
        const then = alert.then;
        alert.then = null;
        alert.otherwise = null;
        focusedBtn = -1;
        if (then) {
            alert.dismiss();
            then();
        } else {
            alert.visible = false;
            alert.replaced();
        }
    }

    function ask(name, folderName) {
        alert.name = name;
        question(qsTr("“%1” already exists. Do you want to replace it?").arg(name),
                 qsTr("A file or folder with the same name already exists in the folder %1. Replacing it will overwrite its current contents.").arg(folderName),
                 qsTr("Replace"), null);
    }
    function question(title, detail, acceptText, then, cancelText, otherwise) {
        alert.title = title;
        alert.detail = detail;
        alert.acceptText = acceptText;
        alert.then = then;
        alert.cancelText = cancelText ?? qsTr("Cancel");
        alert.otherwise = otherwise ?? null;
        alert.focusedBtn = -1;
        visible = true;
        card.forceActiveFocus();
    }
    function dismiss() {
        focusedBtn = -1;
        visible = false;
        finder.panelFocus();
        const otherwise = alert.otherwise;
        alert.otherwise = null;
        if (otherwise)
            otherwise();
    }

    visible: false
    radius: Finder.windowRadius
    color: Theme.dark ? "#20000000" : "#2d000000"
    // Nothing under the card takes a click while it asks.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onWheel: (wheel) => wheel.accepted = true }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 260
        height: column.y + column.height + 16
        radius: 26
        color: Theme.dark ? "#464646" : "#f2f2f2"
        border.width: 1
        border.color: Theme.dark ? "#797979" : "#ffffff"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 48
        }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } alert.dismiss(); }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } alert.dismiss(); }
        Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } alert.dismiss(); }
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
                alert.focusedBtn = alert.focusedBtn === 0 ? 1 : 0;
                event.accepted = true;
                return;
            }
            if (event.key === Qt.Key_Space && alert.focusedBtn >= 0) {
                if (alert.focusedBtn === 0) alert.accept();
                else alert.dismiss();
                event.accepted = true;
                return;
            }
            if (!(event.modifiers & (Qt.ControlModifier | Qt.MetaModifier))) return;
            if (event.key === Qt.Key_Period) {
                alert.dismiss();
                event.accepted = true;
            } else if (event.key === Qt.Key_C) {
                copyHelper.text = [alert.title, alert.detail].filter(s => s && s.length > 0).join("\n\n");
                copyHelper.selectAll();
                copyHelper.copy();
                event.accepted = true;
            }
        }
        TextEdit { id: copyHelper; visible: false }

        Column {
            id: column
            readonly property bool centered: titleText.lineCount <= 1 && (alert.detail === "" || detailText.lineCount <= 1)
            anchors.left: parent.left
            anchors.leftMargin: 22
            anchors.right: parent.right
            anchors.rightMargin: 22
            y: 20
            spacing: 0
            Label {
                id: titleText
                width: parent.width
                wrapMode: Text.Wrap
                horizontalAlignment: column.centered ? Text.AlignHCenter : Text.AlignLeft
                text: alert.title
                style: Theme.text.headline
                font.weight: 700
                lineHeight: Theme.hasArabicScript(text) ? 20 : 16
                lineHeightMode: Text.FixedHeight
                color: Theme.dark ? "#e4e4e4" : "#272727"
            }
            Item { visible: alert.detail !== ""; width: 1; height: 10 }
            Label {
                id: detailText
                width: parent.width
                visible: alert.detail !== ""
                wrapMode: Text.Wrap
                horizontalAlignment: column.centered ? Text.AlignHCenter : Text.AlignLeft
                text: alert.detail
                style: Theme.text.body
                lineHeight: Theme.hasArabicScript(text) ? 20 : 16
                lineHeightMode: Text.FixedHeight
                color: Theme.dark ? "#e4e4e4" : "#272727"
            }
            Item { width: 1; height: 16 }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8
                PushButton {
                    width: 110
                    height: 28
                    radius: 14
                    onAlert: true
                    text: alert.acceptText
                    onClicked: alert.accept()
                    Rectangle {
                        visible: alert.focusedBtn === 0
                        anchors.fill: parent
                        anchors.margins: -3
                        radius: 17
                        color: "transparent"
                        border.width: 2.5
                        border.color: Qt.alpha(Theme.accent.bg, 0.75)
                    }
                }
                PushButton {
                    width: 110
                    height: 28
                    radius: 14
                    onAlert: true
                    primary: true
                    text: alert.cancelText
                    onClicked: alert.dismiss()
                    Rectangle {
                        visible: alert.focusedBtn === 1
                        anchors.fill: parent
                        anchors.margins: -3
                        radius: 17
                        color: "transparent"
                        border.width: 2.5
                        border.color: Qt.alpha(Theme.accent.bg, 0.75)
                    }
                }
            }
        }
    }
}
