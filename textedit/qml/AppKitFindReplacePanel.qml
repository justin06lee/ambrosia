import QtQuick
import Ambrosia

// AppKit Classic Find & Replace Panel (AppKit.framework/NSFindPanel.nib, 528x158).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 528
    implicitHeight: 158
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool matchNib: false

    property string findText: ""
    property string replaceText: ""
    property string statusBadge: "x"
    property bool ignoreCase: true
    property bool wrapAround: true
    property var matchModes: ["Contains", "Starts with", "Full Word", "Ends with"]
    property int matchModeIndex: 0

    signal replaceAllClicked()
    signal replaceClicked()
    signal replaceAndFindClicked()
    signal previousClicked()
    signal nextClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textMuted: dk ? "#888787" : "#787878"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"
    readonly property color comboPillFill: dk ? "#2c2c2c" : "#e9e9e9"
    readonly property color chkOff: dk ? "#393838" : "#e6e6e6"
    readonly property color chkOn: matchNib ? (dk ? "#434141" : "#dbdbdb") : "#017aff"
    readonly property color chkTick: matchNib ? textControl : "#ffffff"
    readonly property color chkText: dk ? "#e3e3e3" : "#343434"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component PatternCombo: Rectangle {
        property string value: ""
        signal edited(string v)
        x: 97.5
        width: 411.5
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8
            y: 5
            width: parent.width - 42
            height: 16
            text: parent.value
            onTextEdited: parent.edited(text)
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textPrimary
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: parent.width - 28
            y: 4
            width: 23
            height: 18
            radius: 5
            color: root.comboPillFill

            Canvas {
                anchors.fill: parent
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
                    ctx.moveTo(7.8, 7.2);
                    ctx.lineTo(11.5, 11.0);
                    ctx.lineTo(15.2, 7.2);
                    ctx.stroke();
                }
            }
        }
    }

    // Find:
    Text {
        x: 18
        y: 16
        width: 72.5
        height: 14
        text: "Find:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    PatternCombo {
        y: 9
        value: root.findText
        onEdited: function(v) { root.findText = v; }
    }

    // Replace with:
    Text {
        x: 18
        y: 48
        width: 72.5
        height: 14
        text: "Replace with:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    PatternCombo {
        y: 41
        value: root.replaceText
        onEdited: function(v) { root.replaceText = v; }
    }

    // Status label "x"
    Text {
        x: 18
        y: 84
        width: 74.5
        height: 14
        text: root.statusBadge
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textMuted
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Ignore case checkbox (98.5, 82)
    Item {
        x: 98.5
        y: 82
        width: 96
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.ignoreCase ? root.chkOn : root.chkOff

            Canvas {
                anchors.fill: parent
                visible: root.ignoreCase
                property color ink: root.chkTick
                onInkChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.8;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.2);
                    ctx.lineTo(12.2, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22
            y: 0
            width: 74
            height: 16
            text: "Ignore case"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.chkText
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.ignoreCase = !root.ignoreCase
        }
    }

    // Wrap around checkbox (199, 82)
    Item {
        x: 199
        y: 82
        width: 105
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.wrapAround ? root.chkOn : root.chkOff

            Canvas {
                anchors.fill: parent
                visible: root.wrapAround
                property color ink: root.chkTick
                onInkChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.8;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.2);
                    ctx.lineTo(12.2, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22
            y: 0
            width: 83
            height: 16
            text: "Wrap around"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.chkText
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.wrapAround = !root.wrapAround
        }
    }

    // Contains popup (358, 78, 150x24)
    Rectangle {
        x: 358
        y: 78
        width: 150
        height: 24
        radius: 6
        color: modeMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 12
            y: 0
            width: parent.width - 34
            height: parent.height
            text: root.matchModes[root.matchModeIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 20
            y: 5
            width: 12
            height: 14
            property color ink: root.textControl
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3.0, 5.2);
                ctx.lineTo(6.0, 2.2);
                ctx.lineTo(9.0, 5.2);
                ctx.moveTo(3.0, 8.8);
                ctx.lineTo(6.0, 11.8);
                ctx.lineTo(9.0, 8.8);
                ctx.stroke();
            }
        }

        MouseArea {
            id: modeMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.matchModeIndex = (root.matchModeIndex + 1) % root.matchModes.length
        }
    }

    component ActionBtn: Rectangle {
        property string label: ""
        signal clicked()
        y: 118
        height: 24
        radius: 6
        color: btnMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: btnMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    ActionBtn { x: 20; width: 91; label: "Replace All"; onClicked: root.replaceAllClicked() }
    ActionBtn { x: 119; width: 72.5; label: "Replace"; onClicked: root.replaceClicked() }
    ActionBtn { x: 199.5; width: 115; label: "Replace & Find"; onClicked: root.replaceAndFindClicked() }
    ActionBtn { x: 347; width: 76.5; label: "Previous"; onClicked: root.previousClicked() }
    ActionBtn { x: 431.5; width: 76.5; label: "Next"; onClicked: root.nextClicked() }
}
