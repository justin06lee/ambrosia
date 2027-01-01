import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia

// Sample Process result content view, pixel-matched to macOS 27.3 Activity
// Monitor's Sample.nib (750×425 pt content area).
Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool matchNib: false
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

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (dark ? "#353333" : "#ebebeb")
        : (dark ? "#2d2b2b" : "#f5f5f5")
    readonly property color ctrlPressed: dark ? "#454343" : "#dcdcdc"
    readonly property color checkUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color checkChecked: activeControls
        ? "#007aff"
        : (dark ? "#434141" : "#dbdbdb")
    readonly property color checkTick: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"
    readonly property color statusInk: dark ? "#909090" : "#767676"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color wellInnerBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color wellEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellOdd: dark ? "#292929" : "#f4f5f5"

    implicitWidth: 750
    implicitHeight: 425
    width: implicitWidth
    height: implicitHeight
    color: root.ground

    // Top control bar (y = 9..29, small 20pt controls).
    Text {
        id: displayLbl
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 12
        height: 14
        horizontalAlignment: Text.AlignLeft
        text: qsTr("Display:")
        textFormat: Text.PlainText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    // Display mode popup ("Sample Text" / "Call Tree", 69, 9, 144×20 pt).
    Rectangle {
        id: displayPopup
        anchors.left: parent.left
        anchors.leftMargin: Math.max(69, 20 + displayLbl.implicitWidth + 6)
        y: 9
        width: 144
        height: 20
        radius: 5
        color: displayArea.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 0
            height: parent.height
            horizontalAlignment: Text.AlignLeft
            text: root.displayMode === "Call Tree" ? qsTr("Call Tree") : qsTr("Sample Text")
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: root.btnInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }

        Canvas {
            id: chevronCanvas
            anchors.right: parent.right
            anchors.rightMargin: 6.5
            y: 4
            width: 10
            height: 12
            property color ink: root.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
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
        id: hideBtn
        anchors.left: displayPopup.right
        anchors.leftMargin: 14
        y: 9
        width: Math.max(129.5, hideBtnLbl.implicitWidth + 14)
        height: 20
        radius: 5
        color: hideArea.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            id: hideBtnLbl
            anchors.centerIn: parent
            text: qsTr("Hide Selected Frame")
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: root.btnInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }

        MouseArea {
            id: hideArea
            anchors.fill: parent
            onClicked: root.hideSelectedRequested()
        }
    }

    // Show hidden frames checkbox (370.5, 12, 14×14 box + 11pt label).
    Item {
        anchors.left: hideBtn.right
        anchors.leftMargin: 14
        y: 12
        width: 18 + showHiddenLbl.implicitWidth
        height: 14

        Rectangle {
            anchors.left: parent.left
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
                    if (!ctx) return;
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
            id: showHiddenLbl
            anchors.left: parent.left
            anchors.leftMargin: 18
            y: 0
            height: 14
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Show hidden frames")
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelInk
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.showHiddenFrames = !root.showHiddenFrames
        }
    }

    // Right action buttons: Symbolicate… (505.5), Refresh (607), Save… (675.5).
    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: 151
        y: 9
        width: 93.5
        height: 20
        radius: 5
        color: symArea.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: qsTr("Symbolicate…")
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: root.btnInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }

        MouseArea {
            id: symArea
            anchors.fill: parent
            onClicked: root.symbolicateRequested()
        }
    }

    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: 82.5
        y: 9
        width: 60.5
        height: 20
        radius: 5
        color: refArea.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: qsTr("Refresh")
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: root.btnInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }

        MouseArea {
            id: refArea
            anchors.fill: parent
            onClicked: root.refreshRequested()
        }
    }

    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: 20
        y: 9
        width: 54.5
        height: 20
        radius: 5
        color: saveArea.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: qsTr("Save…")
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            color: root.btnInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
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
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    // Bordered scrollable trace / call-tree outline view (y = 56..height, 1 pt border + 19 pt alternating stripes).
    Rectangle {
        id: traceWell
        anchors.left: parent.left
        anchors.right: parent.right
        y: 56
        height: parent.height - 56
        color: root.wellEven
        border.width: 0.5
        border.color: root.wellBorder
        clip: true

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            color: "transparent"
            border.width: 0.5
            border.color: root.wellInnerBorder
            z: 2
        }

        Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 1
            anchors.rightMargin: 1
            y: 1
            visible: root.displayMode === "Call Tree"
            Repeater {
                model: Math.ceil((traceWell.height - 2) / 19)
                Rectangle {
                    width: traceWell.width - 2
                    height: 19
                    color: (index % 2 === 0) ? root.wellEven : root.wellOdd
                }
            }
        }

        Flickable {
            id: traceFlick
            anchors.fill: parent
            anchors.margins: 1
            contentWidth: width
            contentHeight: Math.max(height, traceEdit.implicitHeight + 16)
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Controls.ScrollBar.vertical: Controls.ScrollBar {
                policy: Controls.ScrollBar.AsNeeded
            }

            TextEdit {
                id: traceEdit
                LayoutMirroring.enabled: false
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 11
                anchors.rightMargin: 11
                y: 5
                readOnly: true
                selectByMouse: true
                wrapMode: TextEdit.WrapAnywhere
                text: root.sampleText
                textFormat: TextEdit.PlainText
                font.family: Theme.monoFont
                font.pixelSize: 11
                color: root.labelInk
                selectionColor: Theme.textHighlight
                selectedTextColor: root.labelInk
                renderType: Text.NativeRendering
                font.variableAxes: ({ "opsz": 11 })
            }
        }
    }
}
