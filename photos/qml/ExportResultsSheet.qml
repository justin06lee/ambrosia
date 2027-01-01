import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import Ambrosia

// Export Results failure report sheet, pixel-matched to macOS 27.3 Photos'
// IPXExportFailureWindow.nib (680×535 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 680
    implicitHeight: 535
    property var window: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: !matchNib
    property alias cardItem: card

    property string dialogTitle: matchNib ? "" : "Export Failed"
    property string dialogMessage: matchNib ? "" : "Some files could not be exported from your Photos library."
    property string tableMessage: matchNib ? "" : "The following files encountered errors during export:"
    property var items: [] // [{ filename, error }]
    property var onReveal: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"
    readonly property color bezelColor: dark ? "#353535" : "#e5e5e5"
    readonly property color headerDivColor: dark ? "#424242" : "#e5e5e5"
    readonly property color headerLineTop: dark ? "#383838" : "#e5e5e5"
    readonly property color headerLineBot: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color rowAlt: dark ? "#292929" : "#f4f5f5"

    function open(title, msg, tblMsg, failures, revealCb) {
        if (title !== undefined) dialogTitle = title;
        if (msg !== undefined) dialogMessage = msg;
        if (tblMsg !== undefined) tableMessage = tblMsg;
        items = failures || [];
        onReveal = revealCb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onReveal = null;
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        visible: !sheet.matchNib
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 680
        height: 535
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Top 3 message blocks (20, 20 / 20, 62 / 20, 104, 13pt Regular).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20
            width: 640
            height: 34
            text: sheet.dialogTitle
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 62
            width: 628
            height: 34
            text: sheet.dialogMessage
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 104
            width: 628
            height: 34
            text: sheet.tableMessage
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: sheet.labelInk
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        // Failure table (20, 146, 640×312 pt).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 146
            width: 640
            height: 312
            color: sheet.tableFill
            border.width: 1
            border.color: sheet.bezelColor

            // Column headers (28pt tall).
            Item {
                anchors.left: parent.left
                anchors.leftMargin: 1
                y: 1
                width: parent.width - 2
                height: 27

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    y: 0
                    width: 145
                    height: 27
                    text: qsTr("Filenames")
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: sheet.labelInk
                    verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                    font.variableAxes: ({ "opsz": 11 })
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 157
                    y: 6
                    width: 1
                    height: 16
                    color: sheet.headerDivColor
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 163
                    y: 0
                    width: parent.width - 170
                    height: 27
                    text: qsTr("Errors")
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: sheet.labelInk
                    verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                    font.variableAxes: ({ "opsz": 11 })
                }
            }

            // Header bottom hairline (y = 28 -> 174pt).
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 1
                y: 28
                width: parent.width - 2
                height: 1
                color: sheet.headerLineTop
            }
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 1
                y: 29
                width: parent.width - 2
                height: 0.5
                color: sheet.headerLineBot
            }

            ListView {
                anchors.left: parent.left
                anchors.leftMargin: 1
                y: 30
                width: parent.width - 2
                height: parent.height - 31
                model: sheet.items
                clip: true
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 17
                    color: index % 2 === 1 ? sheet.rowAlt : "transparent"

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        y: 0
                        width: 145
                        height: parent.height
                        text: modelData.filename || ""
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        color: sheet.labelInk
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        renderType: Text.NativeRendering
                        font.variableAxes: ({ "opsz": 11 })
                    }
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 163
                        y: 0
                        width: parent.width - 170
                        height: parent.height
                        text: modelData.error || ""
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        color: sheet.labelInk
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        renderType: Text.NativeRendering
                        font.variableAxes: ({ "opsz": 11 })
                    }
                }
            }
        }

        // Show in Files button (443, 491, 120×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 443
            y: 491
            width: 120
            height: 24
            radius: 7
            color: revArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: qsTr("Show in Files")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.btnInk
                renderType: Text.NativeRendering
                font.variableAxes: ({ "opsz": 13 })
            }

            MouseArea {
                id: revArea
                anchors.fill: parent
                onClicked: {
                    if (sheet.onReveal) sheet.onReveal();
                    sheet.dismiss();
                }
            }
        }

        // OK primary button (575, 491, 85×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 575
            y: 491
            width: 85
            height: 24
            radius: 7
            color: okArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                text: qsTr("OK")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                color: sheet.primaryInk
                renderType: Text.NativeRendering
                font.variableAxes: ({ "opsz": 13 })
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
