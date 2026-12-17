import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia

// Sample Process result content view, pixel-matched to macOS 26 Activity
// Monitor's Sample.nib (750×425 pt content area).
Rectangle {
    id: root

    property bool activeControls: true
    property string displayMode: "Sample Text"
    property bool showHiddenFrames: false
    property string statusText: "<Status>"
    property string sampleText: ""
    property bool showPopupMenu: false

    signal hideSelectedRequested()
    signal symbolicateRequested()
    signal refreshRequested()
    signal saveRequested()

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color checkUnchecked: Theme.dark ? "#343434" : "#e6e6e6"
    readonly property color checkChecked: activeControls
        ? "#017aff"
        : (Theme.dark ? "#3e3e3e" : "#dbdbdb")
    readonly property color checkTick: activeControls
        ? "#ffffff"
        : (Theme.dark ? "#dfdfdf" : "#272727")
    readonly property color labelInk: Theme.dark ? "#dddddd" : "#272727"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#242424"
    readonly property color statusInk: "#919191"

    width: 750
    height: 425
    color: root.ground

    // Top control bar (y = 9..29, small 20pt controls).
    Text {
        x: 20
        y: 12
        width: 44
        height: 14
        text: "Display:"
        textFormat: Text.PlainText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    // Display mode popup ("Sample Text" / "Call Tree", 69, 9, 144×20 pt).
    Rectangle {
        id: displayPopup
        x: 69
        y: 9
        width: 144
        height: 20
        radius: 5
        color: displayArea.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 10
            y: 0
            width: parent.width - 26
            height: parent.height
            text: root.displayMode
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: root.btnInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: chevronCanvas
            x: parent.width - 15
            y: 4
            width: 10
            height: 12
            property color ink: root.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.25;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.5, 4.5);
                ctx.lineTo(5.0, 2.0);
                ctx.lineTo(7.5, 4.5);
                ctx.moveTo(2.5, 7.5);
                ctx.lineTo(5.0, 10.0);
                ctx.lineTo(7.5, 7.5);
                ctx.stroke();
            }
        }

        MouseArea {
            id: displayArea
            anchors.fill: parent
            onClicked: root.displayMode = (root.displayMode === "Sample Text" ? "Call Tree" : "Sample Text")
        }
    }

    // Hide Selected Frame button (227, 9, 129.5×20 pt).
    Rectangle {
        x: 227
        y: 9
        width: 129.5
        height: 20
        radius: 5
        color: hideArea.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Hide Selected Frame"
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: root.btnInk
        }

        MouseArea {
            id: hideArea
            anchors.fill: parent
            onClicked: root.hideSelectedRequested()
        }
    }

    // Show hidden frames checkbox (370.5, 12, 14×14 box + 11pt label).
    Item {
        x: 370.5
        y: 12
        width: 125
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: root.showHiddenFrames ? root.checkChecked : root.checkUnchecked

            Canvas {
                anchors.fill: parent
                visible: root.showHiddenFrames
                property color ink: root.checkTick
                onInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.6;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(3.5, 7.3);
                    ctx.lineTo(6.0, 9.8);
                    ctx.lineTo(10.5, 4.3);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 19
            y: 0
            height: 14
            text: "Show hidden frames"
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: root.labelInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.showHiddenFrames = !root.showHiddenFrames
        }
    }

    // Right action buttons: Symbolicate… (505.5), Refresh (607), Save… (675.5).
    Rectangle {
        x: parent.width - 244.5
        y: 9
        width: 93.5
        height: 20
        radius: 5
        color: symArea.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Symbolicate…"
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: root.btnInk
        }

        MouseArea {
            id: symArea
            anchors.fill: parent
            onClicked: root.symbolicateRequested()
        }
    }

    Rectangle {
        x: parent.width - 143
        y: 9
        width: 60.5
        height: 20
        radius: 5
        color: refArea.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Refresh"
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: root.btnInk
        }

        MouseArea {
            id: refArea
            anchors.fill: parent
            onClicked: root.refreshRequested()
        }
    }

    Rectangle {
        x: parent.width - 74.5
        y: 9
        width: 54.5
        height: 20
        radius: 5
        color: saveArea.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Save…"
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: root.btnInk
        }

        MouseArea {
            id: saveArea
            anchors.fill: parent
            onClicked: root.saveRequested()
        }
    }

    // Centered status caption (y = 34, 14pt height).
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 34
        height: 14
        text: root.statusText
        textFormat: Text.PlainText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        color: root.statusInk
        verticalAlignment: Text.AlignVCenter
    }

    // Borderless scrollable monospace trace view (y = 56..height).
    Flickable {
        id: traceFlick
        x: 0
        y: 56
        width: parent.width
        height: parent.height - 56
        contentWidth: width
        contentHeight: Math.max(height, traceEdit.implicitHeight + 16)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar {
            policy: Controls.ScrollBar.AsNeeded
        }

        TextEdit {
            id: traceEdit
            x: 12
            y: 6
            width: traceFlick.width - 24
            readOnly: true
            selectByMouse: true
            wrapMode: TextEdit.WrapAnywhere
            text: root.sampleText
            textFormat: TextEdit.PlainText
            font.family: Theme.monoFont
            font.pixelSize: 11
            color: root.labelInk
            selectionColor: Theme.accent.highlight
            selectedTextColor: root.labelInk
        }
    }
}
