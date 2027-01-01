import QtQuick
import Ambrosia

// AppKit Ruler Accessibility Marker Input Sheet (AppKit.framework/NSRulerViewAccessibilityPanel.nib, 349x128).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    implicitWidth: 349
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool matchNib: false
    property bool hostedInSheet: false

    property var markerTypes: ["Left Tab Stop", "First Line Indent", "Left Indent", "Right Indent"]
    property string markerType: matchNib ? "Right Tab Stop" : "Left Tab Stop"
    property string markerValue: ""
    property string errorText: ""
    property bool typeMenuOpen: false
    property alias valueInput: markerValInput

    function markerTypeLabel(kind) {
        if (kind === "Left Tab Stop") return qsTr("Left Tab Stop");
        if (kind === "Right Tab Stop") return qsTr("Right Tab Stop");
        if (kind === "First Line Indent") return qsTr("First Line Indent");
        if (kind === "Left Indent") return qsTr("Left Indent");
        if (kind === "Right Indent") return qsTr("Right Indent");
        return kind;
    }

    signal markerTypeClicked()
    signal cancelClicked()
    signal okClicked()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: root.visible && !root.matchNib && !root.hostedInSheet
        onActivated: {
            if (root.typeMenuOpen) root.typeMenuOpen = false;
            else root.cancelClicked();
        }
    }

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color fieldRim: dk ? "#383636" : "#d9d9d9"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color chevronColor: dk ? "#d6d6d6" : "#2b2b2b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 24
        width: 151.5
        height: 16
        text: qsTr("Ruler marker type:")
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Marker type popup (175.5, 20, 153.5x24)
    Rectangle {
        objectName: "rulerMarkerTypePopup"
        anchors.left: parent.left
        anchors.leftMargin: 175.5
        y: 20
        width: 153.5
        height: 24
        radius: 6
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 22
            anchors.verticalCenter: parent.verticalCenter
            text: root.markerTypeLabel(root.markerType)
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            property color ink: root.chevronColor
            onInkChanged: requestPaint()
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.4)
                ctx.lineTo(5.0, 1.8)
                ctx.lineTo(7.8, 4.4)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.6)
                ctx.lineTo(5.0, 10.2)
                ctx.lineTo(7.8, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (!root.matchNib)
                    root.typeMenuOpen = !root.typeMenuOpen;
                root.markerTypeClicked();
            }
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 56
        width: 151.5
        height: 16
        text: qsTr("Input ruler marker value:")
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Marker value text field (175.5, 52, 153.5x24)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 174.5
        y: 51
        width: 155.5
        height: 26
        radius: 6
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            TextInput {
                id: markerValInput
                objectName: "rulerMarkerValueInput"
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                text: root.markerValue
                onTextEdited: { root.markerValue = text; root.errorText = ""; }
                onAccepted: root.okClicked()
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                color: root.textPrimary
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                renderType: Text.NativeRendering
            }
        }
    }

    Text {
        objectName: "rulerMarkerErrorLabel"
        visible: !root.matchNib && root.errorText !== ""
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 88
        width: 158
        text: root.errorText
        elide: Text.ElideRight
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.dk ? "#ff6961" : "#c9342b"
        renderType: Text.NativeRendering
    }

    // Cancel (185, 84, 66x24)
    Rectangle {
        objectName: "rulerMarkerCancelBtn"
        anchors.left: parent.left
        anchors.leftMargin: 185
        y: 84
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.typeMenuOpen = false;
                root.cancelClicked();
            }
        }
    }

    // OK (263, 84, 66x24)
    Rectangle {
        objectName: "rulerMarkerOkBtn"
        anchors.left: parent.left
        anchors.leftMargin: 263
        y: 84
        width: 66
        height: 24
        radius: 6
        color: okMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: qsTr("OK")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.typeMenuOpen = false;
                root.okClicked();
            }
        }
    }

    // Marker type inline menu overlay
    Rectangle {
        objectName: "rulerMarkerTypeMenu"
        visible: root.typeMenuOpen && !root.matchNib
        anchors.left: parent.left
        anchors.leftMargin: 175.5
        y: 46
        width: 153.5
        height: Math.min(80, markerTypeCol.implicitHeight + 6)
        radius: 6
        z: 10
        clip: true
        color: root.dk ? "#323030" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#4b4949" : "#d8d8d8"

        Flickable {
            anchors.fill: parent
            anchors.margins: 3
            contentHeight: markerTypeCol.implicitHeight
            clip: true
            Column {
                id: markerTypeCol
                width: parent.width
                spacing: 1
                Repeater {
                    model: root.markerTypes
                    Rectangle {
                        required property string modelData
                        required property int index
                        objectName: "rulerMarkerOpt_" + index
                        width: parent.width
                        height: 20
                        radius: 4
                        color: optMa.containsMouse ? Theme.accent.bg : "transparent"
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.right: parent.right
                            anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.markerTypeLabel(parent.modelData)
                            color: optMa.containsMouse ? "#ffffff" : root.textControl
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            elide: Text.ElideRight
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            id: optMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.markerType = parent.modelData;
                                root.typeMenuOpen = false;
                                root.errorText = "";
                            }
                        }
                    }
                }
            }
        }
    }
    FocusTrap {
        active: root.visible && !root.matchNib && !root.hostedInSheet
        paused: root.typeMenuOpen
        target: root
        initialFocus: markerValInput
    }
}
