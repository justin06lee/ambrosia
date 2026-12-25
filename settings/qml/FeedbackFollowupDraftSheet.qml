import QtQuick
import Ambrosia

// Feedback Assistant Follow-up Draft Sheet (FBAFollowupDraftWindowController.nib, 675x869).
// Pixel-matched against macOS 27.3 Golden Gate Feedback Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 675
    implicitHeight: 869
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string promptText: "Do you have something to add to your feedback report? Let us know in the area below. <no loc>"
    property int resolvedChoice: -1 // 0 = resolved, 1 = not resolved
    property string responseText: ""
    property string statusText: "Preparing… <no loc>"
    property bool canSend: false

    signal moreClicked()
    signal addAttachmentsClicked()
    signal cancelClicked()
    signal sendClicked()

    readonly property color bgColor: dk ? "#1e1e1e" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color textDisabled: dk ? "#666666" : "#b8b8b8"
    readonly property color linkBlue: "#007aff"
    readonly property color radioOff: dk ? "#343434" : "#e6e6e6"
    readonly property color radioOn: dk ? "#434141" : "#dbdbdb"
    readonly property color ruleColor: dk ? "#393939" : "#e5e5e5"
    readonly property color ctrlFill: dk ? "#303030" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#404040" : "#dadada"
    readonly property color ctrlDisabled: dk ? "#262626" : "#f5f5f5"
    readonly property color cornerFill: dk ? "#2b2b2b" : "#fafafa"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 40
        width: 635
        height: 14
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#d1d1d1" : "#404040"
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 615
        y: 63
        width: 40
        height: 14
        text: "more…"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 11 })
        color: root.linkBlue
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.moreClicked()
        }
    }

    // Resolution radio buttons (y=86, 16x16)
    Item {
        x: 20
        y: 86
        width: 127
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: root.resolvedChoice === 0 ? root.radioOn : root.radioOff

            Rectangle {
                visible: root.resolvedChoice === 0
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.textControl
            }
        }

        Text {
            x: 22
            y: 0
            width: 105
            height: 16
            text: "Yes, it's resolved"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resolvedChoice = 0
        }
    }

    Item {
        x: 156.5
        y: 86
        width: 146
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: root.resolvedChoice === 1 ? root.radioOn : root.radioOff

            Rectangle {
                visible: root.resolvedChoice === 1
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.textControl
            }
        }

        Text {
            x: 22
            y: 0
            width: 124
            height: 16
            text: "No, it's not resolved"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resolvedChoice = 1
        }
    }

    // Horizontal rule (20, 110.5, 655x1)
    Rectangle {
        x: 20
        y: 110.5
        width: 655
        height: 1
        color: root.ruleColor
    }

    // Editable response area
    TextEdit {
        x: 20
        y: 121
        width: 635
        height: 680
        text: root.responseText
        onTextChanged: root.responseText = text
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        wrapMode: TextEdit.Wrap
        selectByMouse: true
        renderType: Text.NativeRendering
    }

    // Bottom action bar: Add Attachments capsule popup (20, 821, 160.5x28, r=14)
    Rectangle {
        x: 20
        y: 821
        width: 160.5
        height: 28
        radius: 14
        color: attMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 14
            y: 0
            width: 120
            height: parent.height
            text: "Add Attachments"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 23
            y: 7
            width: 14
            height: 14
            property color ink: root.textControl
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.5;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3.5, 5.2);
                ctx.lineTo(7.0, 8.8);
                ctx.lineTo(10.5, 5.2);
                ctx.stroke();
            }
        }

        MouseArea {
            id: attMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addAttachmentsClicked()
        }
    }

    // Status label centered in bottom bar
    Text {
        x: 294
        y: 829
        width: 115
        height: 14
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Cancel (511, 823, 66x24)
    Rectangle {
        x: 511
        y: 823
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // Send (589, 823, 66x24)
    Rectangle {
        x: 589
        y: 823
        width: 66
        height: 24
        radius: 6
        color: !root.canSend ? root.ctrlDisabled : (sendMa.pressed ? root.ctrlPressed : root.ctrlFill)

        Text {
            anchors.centerIn: parent
            text: "Send"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.canSend ? root.textControl : root.textDisabled
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: sendMa
            anchors.fill: parent
            enabled: root.canSend
            cursorShape: root.canSend ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.sendClicked()
        }
    }

    // Scroll corner square matching NSScrollView corner (658, 852, 17x17)
    Rectangle {
        x: 658
        y: 852
        width: 17
        height: 17
        color: root.cornerFill
    }
}
