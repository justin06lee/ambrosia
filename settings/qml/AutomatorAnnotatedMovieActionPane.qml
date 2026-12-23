import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string outputFolder: ""
    property bool sameAsSource: true
    property bool deleteSource: true

    signal selectAllClicked()
    signal selectNoneClicked()
    signal clearAllClicked()

    implicitWidth: 506
    implicitHeight: 287
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellAlt: root.dark ? "#292929" : "#f4f5f5"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"
    readonly property color wellPocketEdge: root.dark ? "#222222" : "#fbfbfb"
    readonly property color hdrRule: root.dark ? "#383838" : "#e5e5e5"
    readonly property color hdrSubRule: root.dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color hdrTick: root.dark ? "#424242" : "#e5e5e5"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component CheckBoxRow: Item {
        property bool checked: true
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

    Text {
        x: 15; y: 10; width: 485; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Select the annotations to apply, and enter their corresponding values:"
        color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    // Annotation / Value table well
    Item {
        x: 10; y: 32; width: 486; height: 149

        Rectangle { x: 1; y: 1; width: 484; height: 147; color: root.wellFill }
        // 19pt alternating rows
        Rectangle { x: 1; y: 48;  width: 484; height: 19; color: root.wellAlt }
        Rectangle { x: 1; y: 86;  width: 484; height: 19; color: root.wellAlt }
        Rectangle { x: 1; y: 124; width: 484; height: 19; color: root.wellAlt }

        Rectangle { x: 24; y: 7.5; width: 1; height: 15.5; color: root.hdrTick }
        Text {
            x: 30; y: 8; width: 130; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Annotation"; color: root.primaryText
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }
        Rectangle { x: 167; y: 7.5; width: 1; height: 15.5; color: root.hdrTick }
        Text {
            x: 173; y: 8; width: 200; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Value"; color: root.primaryText
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }
        Rectangle { x: 484; y: 7.5; width: 1; height: 15.5; color: root.hdrTick }

        Rectangle { x: 1; y: 28; width: 484; height: 1; color: root.hdrRule }
        Rectangle { x: 1; y: 29; width: 484; height: 0.5; color: root.hdrSubRule }

        // Scroll-pocket top/left-header border + regular body borders
        Rectangle { x: 0;   y: 0;   width: 486; height: 1;   color: root.wellPocketEdge }
        Rectangle { x: 0;   y: 1;   width: 1;   height: 28;  color: root.wellPocketEdge }
        Rectangle { x: 0;   y: 29;  width: 1;   height: 119; color: root.wellBorder }
        Rectangle { x: 485; y: 1;   width: 1;   height: 147; color: root.wellBorder }
        Rectangle { x: 0;   y: 148; width: 486; height: 1;   color: root.wellBorder }
    }

    // All / None / Clear All Values buttons
    Rectangle {
        x: 10; y: 189; width: 54; height: 20; radius: 5
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "All"; color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; onClicked: root.selectAllClicked() }
    }
    Rectangle {
        x: 72; y: 189; width: 54; height: 20; radius: 5
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "None"; color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; onClicked: root.selectNoneClicked() }
    }
    Rectangle {
        x: 134; y: 189; width: 102; height: 20; radius: 5
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Clear All Values"; color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; onClicked: root.clearAllClicked() }
    }

    // Output section header + rule
    Text {
        x: 10; y: 216; width: 44; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Output:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 58; y: 222.5; width: 436; height: 1
        color: root.ruleColor
    }

    // Folder row
    Text {
        x: 12; y: 241; width: 48; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Folder:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 68; y: 234; width: 168; height: 20; radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: root.outputFolder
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
    CheckBoxRow {
        x: 244; y: 241; width: 130
        checked: root.sameAsSource
        label: "Same as source file"
        onToggled: root.sameAsSource = !root.sameAsSource
    }
    CheckBoxRow {
        x: 68; y: 262; width: 220
        checked: root.deleteSource
        label: "Delete source files after processing"
        onToggled: root.deleteSource = !root.deleteSource
    }
}
