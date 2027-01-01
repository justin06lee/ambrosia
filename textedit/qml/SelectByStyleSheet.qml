import QtQuick
import Ambrosia

// AppKit Select Similar Styles Sheet (AppKit.framework/NSFontOptionsPanel.nib, 288x148).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    implicitWidth: 288
    implicitHeight: 148
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool matchNib: false
    property bool hostedInSheet: false

    property bool byFontFamily: true
    property bool byFont: true
    property bool byStyle: true
    property bool byRuler: false
    property int scopeIndex: 0 // 0 = entire document, 1 = existing selection
    property bool hasSelection: false
    property string errorText: ""

    signal cancelClicked()
    signal selectClicked()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: (root.visible && !root.matchNib && !root.hostedInSheet) && !(root.Window.window && root.Window.window.activeFocusItem && root.Window.window.activeFocusItem.inputMethodComposing)
        onActivated: root.cancelClicked()
    }

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color cbOff: dk ? "#393838" : "#e6e6e6"
    readonly property color cbOn: matchNib ? (dk ? "#424141" : "#dbdbdb") : "#017aff"
    readonly property color cbMark: matchNib ? textControl : "#ffffff"
    readonly property color chkText: dk ? "#e3e3e3" : "#343434"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component CheckItem: Item {
        property string label: ""
        property bool checked: true
        signal toggled()
        height: 14

        Rectangle {
            anchors.left: parent.left
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: parent.checked ? root.cbOn : root.cbOff

            Canvas {
                visible: parent.parent.checked
                property color ink: root.cbMark
                onInkChanged: requestPaint()
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
            }
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 18
            y: 0
            height: 14
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.chkText
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    CheckItem { objectName: "selByFontFamily"; anchors.left: parent.left; anchors.leftMargin: 20; y: 20; width: 130; label: qsTr("Select by font family"); checked: root.byFontFamily; onToggled: { root.byFontFamily = !root.byFontFamily; root.errorText = ""; } }
    CheckItem { objectName: "selByFont"; anchors.left: parent.left; anchors.leftMargin: 20; y: 40; width: 130; label: qsTr("Select by font"); checked: root.byFont; onToggled: { root.byFont = !root.byFont; root.errorText = ""; } }
    CheckItem { objectName: "selByStyle"; anchors.left: parent.left; anchors.leftMargin: 172.5; y: 20; width: 100; label: qsTr("Select by style"); checked: root.byStyle; onToggled: { root.byStyle = !root.byStyle; root.errorText = ""; } }
    CheckItem { objectName: "selByRuler"; anchors.left: parent.left; anchors.leftMargin: 172.5; y: 40; width: 100; label: qsTr("Select by ruler"); checked: root.byRuler; onToggled: { root.byRuler = !root.byRuler; root.errorText = ""; } }

    component RadioItem: Item {
        property string label: ""
        property bool selected: false
        property bool available: true
        signal chosen()
        anchors.left: parent.left
        anchors.leftMargin: 17
        width: 220
        height: 14
        opacity: available ? 1.0 : 0.45

        Rectangle {
            anchors.left: parent.left
            y: 0
            width: 14
            height: 14
            radius: 7
            color: parent.selected ? root.cbOn : root.cbOff

            Rectangle {
                visible: parent.parent.selected
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.cbMark
            }
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 18
            y: 0
            height: 14
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.chkText
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: parent.available
            cursorShape: parent.available ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: parent.chosen()
        }
    }

    RadioItem { objectName: "selScopeDocument"; y: 66; label: qsTr("Select within entire document"); selected: root.scopeIndex === 0; onChosen: { root.scopeIndex = 0; root.errorText = ""; } }
    RadioItem { objectName: "selScopeSelection"; y: 82; label: qsTr("Select within existing selection"); selected: root.scopeIndex === 1; available: root.matchNib || root.hasSelection; onChosen: { root.scopeIndex = 1; root.errorText = ""; } }

    Text {
        objectName: "selStyleErrorLabel"
        visible: !root.matchNib && root.errorText !== ""
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 98
        width: root.width - 40
        text: root.errorText
        elide: Text.ElideRight
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.dk ? "#ff6961" : "#c9342b"
        renderType: Text.NativeRendering
    }

    // Cancel (116, 112, 72x20)
    Rectangle {
        objectName: "selStyleCancelBtn"
        anchors.left: parent.left
        anchors.leftMargin: 116
        y: 112
        width: 72
        height: 20
        radius: 5
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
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

    // Select (196, 112, 72x20)
    Rectangle {
        objectName: "selStyleOkBtn"
        anchors.left: parent.left
        anchors.leftMargin: 196
        y: 112
        width: 72
        height: 20
        radius: 5
        color: selMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: qsTr("Select")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: selMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.selectClicked()
        }
    }

    FocusTrap {
        active: root.visible && !root.matchNib && !root.hostedInSheet
        target: root
    }
}
