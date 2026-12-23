import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool kindText: false
    property bool kindFreeText: false
    property bool kindHighlight: false
    property bool fieldPageLabel: false
    property bool fieldUserName: false
    property bool fieldModDate: false
    property bool fieldContents: false
    property bool prependFilePath: false

    implicitWidth: 372
    implicitHeight: 160
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color boxFill: root.dark ? "#2b2929" : "#f7f7f7"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color boxCheckOff: root.dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color boxCheckOn: root.dark ? "#484646" : "#d5d5d5"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component CheckBoxRow: Item {
        property bool checked: false
        property bool inBox: true
        property string label: ""
        signal toggled()
        height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked
                   ? (parent.inBox ? root.boxCheckOn : root.checkOn)
                   : (parent.inBox ? root.boxCheckOff : root.checkOff)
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
            text: parent.label
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    // Left box: Annotation Kinds
    Text {
        x: 18; y: 11; width: 97.5; height: 14
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: "Annotation Kinds"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 11; y: 23; width: 164; height: 103; radius: 12
        color: root.boxFill
    }
    CheckBoxRow { x: 25; y: 36; width: 140; checked: root.kindText; label: "Text"; onToggled: root.kindText = !root.kindText }
    CheckBoxRow { x: 25; y: 59; width: 140; checked: root.kindFreeText; label: "Free Text"; onToggled: root.kindFreeText = !root.kindFreeText }
    CheckBoxRow { x: 25; y: 82; width: 140; checked: root.kindHighlight; label: "Highlight"; onToggled: root.kindHighlight = !root.kindHighlight }

    // Right box: Fields to Extract
    Text {
        x: 201; y: 11; width: 93.1; height: 14
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: "Fields to Extract"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 194; y: 23; width: 164; height: 103; radius: 12
        color: root.boxFill
    }
    CheckBoxRow { x: 214; y: 36; width: 136; checked: root.fieldPageLabel; label: "Page Label"; onToggled: root.fieldPageLabel = !root.fieldPageLabel }
    CheckBoxRow { x: 214; y: 59; width: 136; checked: root.fieldUserName; label: "User Name"; onToggled: root.fieldUserName = !root.fieldUserName }
    CheckBoxRow { x: 214; y: 82; width: 136; checked: root.fieldModDate; label: "Modification Date"; onToggled: root.fieldModDate = !root.fieldModDate }
    CheckBoxRow { x: 214; y: 104; width: 136; checked: root.fieldContents; label: "Contents"; onToggled: root.fieldContents = !root.fieldContents }

    // Bottom checkbox
    CheckBoxRow {
        x: 12; y: 137; width: 185
        inBox: false
        checked: root.prependFilePath
        label: "Prepend output with file path"
        onToggled: root.prependFilePath = !root.prependFilePath
    }
}
