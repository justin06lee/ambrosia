import Quickshell
import QtQuick
import QtQuick.Shapes
import Ambrosia

// "Are you sure…?" before something that can't be undone, like restarting,
// or a question with a secret for an answer, like a Wi-Fi password. Return
// accepts and Escape cancels.
Item {
    id: dialog

    // { title, text, accept: button label, password: bool, action: function },
    // where action is given the password when there is one. Also: `glyph`,
    // an icon of ours in place of the bowl; `shown`, the answer isn't a
    // secret; `hold`, it stays up after its button is pressed until
    // Popups.finish() or Popups.refused() (which shakes it and asks again);
    // `cancel`, what to do when it is put away unanswered (Popups.qml);
    // `check`, a checkbox under the words: { text, of, property }, where
    // of[property] is the boolean it shows and sets, live (a Mac's
    // "Reopen windows when logging back in"); `countdown`,
    // { seconds, text(left) }: the words count the seconds down and the
    // button presses itself when they run out, as a Mac's Log Out does;
    // `alone`, something said, not asked: its one button, no Cancel.
    property var confirmation: null
    readonly property bool checkOn: confirmation?.check ? !!confirmation.check.of[confirmation.check.property] : false
    property int secondsLeft: 0
    function begin() {
        password.text = "";
        waiting = false;
        secondsLeft = visible ? (confirmation?.countdown?.seconds ?? 0) : 0;
    }
    onConfirmationChanged: begin()
    Timer {
        interval: 1000
        repeat: true
        running: dialog.visible && dialog.secondsLeft > 0 && !dialog.waiting
        onTriggered: {
            dialog.secondsLeft -= 1;
            if (dialog.secondsLeft === 0)
                dialog.accept();
        }
    }
    readonly property Region blurArea: Region { item: dialog; radius: 26 }
    // Held, with its answer on the way.
    property bool waiting: false

    function accept() {
        if (waiting) return;
        const action = confirmation?.action;
        const answer = password.text;
        if (confirmation?.hold) {
            waiting = true;
        } else {
            // Answered: nothing to refuse.
            Popups.finish();
        }
        action?.(answer);
    }

    onVisibleChanged: {
        begin();
        if (visible && confirmation?.password) Qt.callLater(() => password.forceActiveFocus());
    }

    Connections {
        target: Popups
        function onRefused() {
            dialog.waiting = false;
            password.text = "";
            shake.restart();
            password.forceActiveFocus();
        }
    }

    // A wrong password: the dialog shakes its head, as a Mac's does.
    SequentialAnimation {
        id: shake
        NumberAnimation { target: nudge; property: "x"; to: -12; duration: 50 }
        NumberAnimation { target: nudge; property: "x"; to: 10; duration: 70 }
        NumberAnimation { target: nudge; property: "x"; to: -7; duration: 70 }
        NumberAnimation { target: nudge; property: "x"; to: 4; duration: 70 }
        NumberAnimation { target: nudge; property: "x"; to: 0; duration: 60 }
    }
    transform: Translate { id: nudge }

    width: 260
    height: content.implicitHeight + 2 * Theme.space.s5

    Glass {
        anchors.fill: parent
        material: "clear"
        radius: 26
        tint: Theme.dark ? Qt.rgba(0.11, 0.11, 0.12, 0.68) : Qt.rgba(1, 1, 1, 0.74)
        rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.48) : Qt.rgba(1, 1, 1, 0.88)
        edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.14)
        shadow: Theme.color.shadow.popover
        ring: true
    }

    MouseArea {
        anchors.fill: parent
    }

    Column {
        id: content
        x: Theme.space.s5
        y: Theme.space.s5
        width: parent.width - 2 * Theme.space.s5
        spacing: Theme.space.s3

        Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            name: dialog.confirmation?.glyph ?? "bowl"
            size: 48
        }

        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: dialog.confirmation?.title ?? ""
            style: Theme.text.headline
        }

        Label {
            width: parent.width
            visible: text !== ""
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: dialog.confirmation?.countdown ? dialog.confirmation.countdown.text(dialog.secondsLeft) : (dialog.confirmation?.text ?? "")
            style: Theme.text.callout
            color: Theme.color.label.secondary
        }

        Item {
            visible: !!dialog.confirmation?.check
            width: parent.width
            height: 18

            Row {
                id: checkRow
                anchors.centerIn: parent
                spacing: 6

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16
                    height: 16
                    radius: 4
                    color: dialog.checkOn ? Theme.accent.bg : (Theme.dark ? "#373635" : "#e6e6e6")

                    Shape {
                        anchors.centerIn: parent
                        width: 16
                        height: 16
                        visible: dialog.checkOn
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: Theme.accent.fg
                            strokeWidth: 1.9
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin
                            PathSvg { path: "M4.2 8.4l2.6 2.7 5-6.2" }
                        }
                    }
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: dialog.confirmation?.check?.text ?? ""
                    style: Theme.text.callout
                }
            }
            MouseArea {
                anchors.fill: checkRow
                onClicked: dialog.confirmation.check.of[dialog.confirmation.check.property] = !dialog.checkOn
            }
        }

        Rectangle {
            visible: dialog.confirmation?.password === true
            width: parent.width
            height: 28
            radius: 14
            color: Theme.dark ? "#171717" : "#ffffff"
            border.width: password.activeFocus ? 2.5 : 0.75
            border.color: password.activeFocus ? Theme.accent.highlight : (Theme.dark ? "#383736" : "#d8d8d8")

            TextInput {
                id: password
                anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                verticalAlignment: TextInput.AlignVCenter
                echoMode: dialog.confirmation?.shown ? TextInput.Normal : TextInput.Password
                enabled: !dialog.waiting
                font.family: Theme.uiFont
                font.pixelSize: Theme.text.body.size
                color: Theme.color.label.primary
                selectionColor: Theme.accent.highlight
                clip: true
                onAccepted: dialog.accept()
                Keys.onEscapePressed: Popups.close()
            }
        }

        Row {
            width: parent.width
            spacing: Theme.space.s2
            topPadding: Theme.space.s1

            PushButton {
                visible: !dialog.confirmation?.alone
                width: (parent.width - parent.spacing) / 2
                text: "Cancel"
                onClicked: Popups.close()
            }
            PushButton {
                width: dialog.confirmation?.alone ? parent.width : (parent.width - parent.spacing) / 2
                text: dialog.confirmation?.accept ?? "OK"
                primary: true
                opacity: dialog.waiting ? 0.5 : 1
                onClicked: dialog.accept()
            }
        }
    }
}
