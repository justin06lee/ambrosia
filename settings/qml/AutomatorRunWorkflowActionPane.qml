import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string workflowPath: ""
    property string batchMode: "as a group"
    property string batchSize: "1"
    property string concurrencyCount: "1"
    property bool waitForFinish: false
    property string outputBehavior: "Return action input"

    signal openClicked()

    implicitWidth: 550
    implicitHeight: 125
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnDisFill: root.dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color btnDisText: root.dark ? "#6d6d6d" : "#b0b0b0"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component PopupBtn: Rectangle {
        property string label: ""
        property bool enabledBtn: true
        height: 20
        radius: 5
        color: enabledBtn ? root.btnFill : root.btnDisFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: parent.label
            color: parent.enabledBtn ? root.btnText : root.btnDisText
            font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering; elide: Text.ElideRight
        }
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
            width: 8; height: 12
            property color ink: parent.enabledBtn ? root.btnText : root.btnDisText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(1.5, 4.4); ctx.lineTo(4.0, 2.0); ctx.lineTo(6.5, 4.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(1.5, 7.6); ctx.lineTo(4.0, 10.0); ctx.lineTo(6.5, 7.6); ctx.stroke()
            }
        }
    }

    // Row 1: Workflow
    Text {
        x: 8; y: 13; width: 54.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Workflow:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    PopupBtn { x: 70.5; y: 10; width: 180; label: root.workflowPath }
    Rectangle {
        x: 258.5; y: 10; width: 68; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Open"
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.openClicked() }
    }

    // Row 2: Input
    Text {
        x: 8; y: 43; width: 54.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Input:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Text {
        x: 68.5; y: 43; width: 76; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Process items"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    PopupBtn { x: 151.5; y: 40; width: 95; label: root.batchMode }
    Text {
        x: 253.5; y: 43; width: 15; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "of"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 270.5; y: 38; width: 42; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
                verticalAlignment: Text.AlignVCenter
                text: root.batchSize
                onTextEdited: root.batchSize = text
                color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }
    Text {
        x: 318.5; y: 43; width: 84; height: 14
        verticalAlignment: Text.AlignVCenter
        text: " at a time using"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    PopupBtn { x: 401; y: 39; width: 65.5; label: root.concurrencyCount }
    Text {
        x: 471.5; y: 42; width: 58; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "workflows"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }

    // Row 3: Output
    Text {
        x: 8; y: 73; width: 54.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Output:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Item {
        x: 69.5; y: 73; width: 165; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.waitForFinish ? root.checkOn : root.checkOff
            Canvas {
                anchors.fill: parent
                visible: root.waitForFinish
                property color ink: root.checkTick
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(5.8, 9.8); ctx.lineTo(10.4, 4.3); ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 0; width: 147; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Wait for workflow to finish"
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.waitForFinish = !root.waitForFinish }
    }
    PopupBtn {
        x: 69.5; y: 95; width: 163.5
        enabledBtn: root.waitForFinish
        label: root.outputBehavior
    }
}
