import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool actionClean: false
    property bool actionBuild: true
    property bool actionInstall: false
    property string targetOption: "None"
    property string targetCustom: ""
    property string buildStyleOption: "None"
    property string buildStyleCustom: ""
    property string outputPath: ""
    property bool appendOutput: false
    property bool useSudo: false

    signal addVariableClicked()
    signal removeVariableClicked()

    implicitWidth: 490
    implicitHeight: 194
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
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellAlt: root.dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"
    readonly property color hdrRule: root.dark ? "#383838" : "#e5e5e5"
    readonly property color hdrCornerRule: root.dark ? "#343434" : "#e5e5e5"
    readonly property color hdrSubRule: root.dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color hdrTick: root.dark ? "#424242" : "#e5e5e5"
    readonly property color hdrCornerTick: root.dark ? "#3e3e3e" : "#e5e5e5"
    readonly property color hdrRightEdge: root.dark ? "#222222" : "#fbfbfb"
    readonly property color hdrRightJoin: root.dark ? "#434343" : "#cecece"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component PopupBtn: Rectangle {
        property string label: ""
        height: 20
        radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: parent.label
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
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    // Actions column
    Text {
        x: 8; y: 13; width: 57.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Actions:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    CheckBoxRow { x: 73.5; y: 13; width: 65; checked: root.actionClean;   label: "Clean";   onToggled: root.actionClean = !root.actionClean }
    CheckBoxRow { x: 73.5; y: 33; width: 65; checked: root.actionBuild;   label: "Build";   onToggled: root.actionBuild = !root.actionBuild }
    CheckBoxRow { x: 73.5; y: 55; width: 65; checked: root.actionInstall; label: "Install"; onToggled: root.actionInstall = !root.actionInstall }

    // Target + Build Style
    Text {
        x: 169; y: 13; width: 61.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Target:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    PopupBtn { x: 238.5; y: 10; width: 89; label: root.targetOption }
    Rectangle {
        x: 334.5; y: 8; width: 146.5; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.targetCustom
                onTextEdited: root.targetCustom = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }

    Text {
        x: 169; y: 41; width: 61.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Build Style:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    PopupBtn { x: 238.5; y: 38; width: 89; label: root.buildStyleOption }
    Rectangle {
        x: 334.5; y: 36; width: 146.5; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.buildStyleCustom
                onTextEdited: root.buildStyleCustom = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }

    // Variables table well
    Text {
        x: 8; y: 81; width: 57.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Variables:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }

    Item {
        x: 73.5; y: 81; width: 384.5; height: 75

        Rectangle { x: 1; y: 1; width: 382.5; height: 73; color: root.wellFill }
        // Alternating zebra row (width 369.5 inside scroller gutter)
        Rectangle { x: 1; y: 45; width: 369.5; height: 16; color: root.wellAlt }

        Text {
            x: 11; y: 8; width: 76; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Variable"; color: root.primaryText
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }
        Rectangle { x: 88; y: 7.5; width: 1; height: 15.5; color: root.hdrTick }
        Text {
            x: 94; y: 8; width: 200; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Value"; color: root.primaryText
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }
        Rectangle { x: 369.5; y: 7.5; width: 1; height: 15.5; color: root.hdrTick }
        Rectangle { x: 382.5; y: 7.5; width: 1; height: 15.5; color: root.hdrCornerTick }

        Rectangle { x: 1; y: 28; width: 369.5; height: 1; color: root.hdrRule }
        Rectangle { x: 370.5; y: 28; width: 13; height: 1; color: root.hdrCornerRule }
        Rectangle { x: 1; y: 29; width: 382.5; height: 0.5; color: root.hdrSubRule }

        Rectangle { x: 0; y: 0; width: 384.5; height: 1; color: root.wellBorder }
        Rectangle { x: 0; y: 1; width: 1; height: 73; color: root.wellBorder }
        Rectangle { x: 383.5; y: 1; width: 1; height: 28; color: root.hdrRightEdge }
        Rectangle { x: 383.5; y: 29; width: 1; height: 1; color: root.hdrRightJoin }
        Rectangle { x: 383.5; y: 30; width: 1; height: 44; color: root.wellBorder }
        Rectangle { x: 0; y: 74; width: 384.5; height: 1; color: root.wellBorder }
    }

    // Circular + / - buttons
    Rectangle {
        x: 466; y: 105.5; width: 15; height: 15; radius: 7.5
        color: root.btnFill
        Canvas {
            anchors.fill: parent
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(7.5, 4.3); ctx.lineTo(7.5, 10.7)
                ctx.moveTo(4.3, 7.5); ctx.lineTo(10.7, 7.5)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.addVariableClicked() }
    }
    Rectangle {
        x: 466.5; y: 138; width: 13.5; height: 13.5; radius: 6.75
        color: root.btnFill
        Canvas {
            anchors.fill: parent
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 6.75); ctx.lineTo(9.5, 6.75)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.removeVariableClicked() }
    }

    // Output To row
    Text {
        x: 8; y: 167; width: 57.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Output To:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    PopupBtn { x: 73.5; y: 164; width: 180; label: root.outputPath }
    CheckBoxRow { x: 261.5; y: 167; width: 70; checked: root.appendOutput; label: "Append"; onToggled: root.appendOutput = !root.appendOutput }
    CheckBoxRow { x: 390.5; y: 167; width: 80; checked: root.useSudo; label: "Use sudo"; onToggled: root.useSudo = !root.useSudo }
}
