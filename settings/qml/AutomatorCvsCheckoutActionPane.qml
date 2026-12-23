import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string cvsRoot: ""
    property string cvsModules: ""
    property string cvsTag: ""
    property bool pruneEmpty: false
    property bool dryRun: false
    property string outputPath: ""
    property bool appendOutput: false

    implicitWidth: 407
    implicitHeight: 171
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component FieldRow: Item {
        property string label: ""
        property string value: ""
        signal edited(string t)
        width: 407; height: 24
        Text {
            x: 8; y: 5; width: 57.5; height: 14
            horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            text: parent.label; color: root.primaryText
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }
        Rectangle {
            x: 72.5; y: 0; width: 323.5; height: 24; radius: 7
            color: root.fieldRim
            Rectangle {
                x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
                color: root.fieldFill
                TextInput {
                    anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                    verticalAlignment: Text.AlignVCenter
                    text: parent.parent.parent.value
                    onTextEdited: parent.parent.parent.edited(text)
                    color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                    renderType: Text.NativeRendering; clip: true
                }
            }
        }
    }

    component CheckBoxRow: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked ? root.checkOn : root.checkOff
            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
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
            x: 18; y: 0; width: parent.width - 18; height: 14
            verticalAlignment: Text.AlignVCenter
            text: parent.label; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    FieldRow { x: 0; y: 9;  label: "CVS Root:"; value: root.cvsRoot;    onEdited: function(t) { root.cvsRoot = t } }
    FieldRow { x: 0; y: 36; label: "Modules:";  value: root.cvsModules; onEdited: function(t) { root.cvsModules = t } }
    FieldRow { x: 0; y: 66; label: "Tag:";      value: root.cvsTag;     onEdited: function(t) { root.cvsTag = t } }

    CheckBoxRow { x: 73.5; y: 98;  width: 160; checked: root.pruneEmpty; label: "Prune Empty Directories";   onToggled: root.pruneEmpty = !root.pruneEmpty }
    CheckBoxRow { x: 73.5; y: 120; width: 165; checked: root.dryRun;     label: "Do Not Run (Report Only)"; onToggled: root.dryRun = !root.dryRun }

    Text {
        x: 10; y: 145; width: 59.5; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Output To:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 73.5; y: 142; width: 253.5; height: 20; radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: root.outputPath; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering; elide: Text.ElideRight
        }
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
            width: 8; height: 12
            property color ink: root.btnText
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
    CheckBoxRow { x: 335; y: 145; width: 65; checked: root.appendOutput; label: "Append"; onToggled: root.appendOutput = !root.appendOutput }
}
