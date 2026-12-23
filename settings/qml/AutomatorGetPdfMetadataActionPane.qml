import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool extractTitle: false
    property bool extractAuthor: false
    property bool extractSubject: false
    property bool extractCreator: false
    property bool extractProducer: false
    property bool extractCreationDate: false
    property bool extractModDate: false
    property bool extractKeywords: false
    property bool writeInputFileName: false

    implicitWidth: 351
    implicitHeight: 163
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

    Text {
        x: 17; y: 6; width: 113.5; height: 14
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: "Metadata To Extract"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 10; y: 18; width: 325; height: 103; radius: 12
        color: root.boxFill
    }

    // Left column
    CheckBoxRow { x: 29; y: 29; width: 120; checked: root.extractTitle; label: "Title"; onToggled: root.extractTitle = !root.extractTitle }
    CheckBoxRow { x: 29; y: 52; width: 120; checked: root.extractAuthor; label: "Author"; onToggled: root.extractAuthor = !root.extractAuthor }
    CheckBoxRow { x: 29; y: 75; width: 120; checked: root.extractSubject; label: "Subject"; onToggled: root.extractSubject = !root.extractSubject }
    CheckBoxRow { x: 29; y: 98; width: 120; checked: root.extractCreator; label: "Content Creator"; onToggled: root.extractCreator = !root.extractCreator }

    // Right column
    CheckBoxRow { x: 177; y: 29; width: 130; checked: root.extractProducer; label: "PDF Producer"; onToggled: root.extractProducer = !root.extractProducer }
    CheckBoxRow { x: 177; y: 52; width: 130; checked: root.extractCreationDate; label: "Creation Date"; onToggled: root.extractCreationDate = !root.extractCreationDate }
    CheckBoxRow { x: 177; y: 75; width: 130; checked: root.extractModDate; label: "Modification Date"; onToggled: root.extractModDate = !root.extractModDate }
    CheckBoxRow { x: 177; y: 98; width: 130; checked: root.extractKeywords; label: "Keywords"; onToggled: root.extractKeywords = !root.extractKeywords }

    // Footer checkbox
    CheckBoxRow {
        x: 20; y: 129; width: 160
        inBox: false
        checked: root.writeInputFileName
        label: "Write Input File Name"
        onToggled: root.writeInputFileName = !root.writeInputFileName
    }
}
