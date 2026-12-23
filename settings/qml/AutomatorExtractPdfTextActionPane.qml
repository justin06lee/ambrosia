import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int outputFormat: 0
    property bool addHeader: false
    property string headerText: ""
    property bool addFooter: false
    property string footerText: ""
    property string saveDirectory: ""
    property int fileNameMode: 0
    property string customFileName: ""
    property bool replaceExisting: false

    implicitWidth: 486
    implicitHeight: 219
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color boxFill: root.dark ? "#2b2929" : "#f7f7f7"
    readonly property color boxRadioOff: root.dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color boxRadioOn: root.dark ? "#484646" : "#d5d5d5"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"
    readonly property color boxFieldRim: root.dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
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
            text: parent.label
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    component RadioRow: Item {
        property bool selected: false
        property bool inBox: false
        property string label: ""
        signal chosen()
        height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: parent.selected
                   ? (parent.inBox ? root.boxRadioOn : root.checkOn)
                   : (parent.inBox ? root.boxRadioOff : root.checkOff)
            Rectangle {
                anchors.centerIn: parent
                width: 5; height: 5; radius: 2.5
                visible: parent.parent.selected
                color: root.checkTick
            }
        }
        Text {
            x: 18; y: 0; width: parent.width - 18; height: 14
            verticalAlignment: Text.AlignVCenter
            text: parent.label
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.chosen() }
    }

    // Output: Plain Text / Rich Text
    Text {
        x: 10; y: 15; width: 44; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Output:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    RadioRow {
        x: 55; y: 16; width: 72
        selected: root.outputFormat === 0
        label: "Plain Text"
        onChosen: root.outputFormat = 0
    }
    RadioRow {
        x: 127.5; y: 16; width: 72
        selected: root.outputFormat === 1
        label: "Rich Text"
        onChosen: root.outputFormat = 1
    }

    // Add Page Header + field
    CheckBoxRow {
        x: 11; y: 45; width: 116
        checked: root.addHeader
        label: "Add Page Header"
        onToggled: root.addHeader = !root.addHeader
    }
    Rectangle {
        x: 134.5; y: 40; width: 334.5; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.headerText
                onTextEdited: root.headerText = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }

    // Add Page Footer + field
    CheckBoxRow {
        x: 11; y: 75; width: 116
        checked: root.addFooter
        label: "Add Page Footer"
        onToggled: root.addFooter = !root.addFooter
    }
    Rectangle {
        x: 134.5; y: 70; width: 334.5; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.footerText
                onTextEdited: root.footerText = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }

    // Horizontal rule
    Rectangle {
        x: 7; y: 103.5; width: 465; height: 1
        color: root.ruleColor
    }

    // Save Output to:
    Text {
        x: 8; y: 117; width: 84; height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Save Output to:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    Rectangle {
        x: 98; y: 115; width: 222; height: 20; radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: root.saveDirectory
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering; elide: Text.ElideRight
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

    // Output File Name group box
    Text {
        x: 18; y: 145; width: 99.4; height: 14
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "Output File Name"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    Rectangle {
        x: 11; y: 157; width: 309; height: 46; radius: 12
        color: root.boxFill
    }

    RadioRow {
        x: 25; y: 165; width: 128
        selected: root.fileNameMode === 0
        inBox: true
        label: "Same as Input Name"
        onChosen: root.fileNameMode = 0
    }
    RadioRow {
        x: 25; y: 181; width: 128
        selected: root.fileNameMode === 1
        inBox: true
        label: "Custom Name"
        onChosen: root.fileNameMode = 1
    }

    Rectangle {
        x: 155; y: 172; width: 159; height: 24; radius: 7
        color: root.boxFieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.customFileName
                onTextEdited: root.customFileName = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }

    CheckBoxRow {
        x: 331; y: 173; width: 140
        checked: root.replaceExisting
        label: "Replace Existing Files"
        onToggled: root.replaceExisting = !root.replaceExisting
    }
}
