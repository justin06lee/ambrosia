import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool matchDefaultFont: false
    property string fontNoticeText: ""
    property string chooseSignature: "At Random"
    property bool placeAboveQuoted: false

    signal addSignatureClicked()
    signal removeSignatureClicked()
    signal helpClicked()

    implicitWidth: 550
    implicitHeight: 500
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: root.dark ? "#353535" : "#e5e5e5"
    readonly property color editorBoxBorder: root.dark ? "#5a5959" : "#bdbdbd"
    readonly property color dimpleColor: root.dark ? "#3a3939" : "#e5e5e5"
    readonly property color sepColor: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color segDivider: root.dark ? "#5b5959" : "#b8b8b8"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component CheckRow: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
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
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.75; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.7, 11.2); ctx.lineTo(12.0, 4.8); ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; width: parent.width - 22; height: 16
            verticalAlignment: Text.AlignVCenter
            text: parent.label; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    // Column 1: Accounts list well
    Rectangle {
        x: 10; y: 16; width: 140; height: 350
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }

    // Split dimple 1
    Rectangle { x: 152; y: 212; width: 5.5; height: 5.5; radius: 2.75; color: root.dimpleColor }

    // Column 2: Signatures list well
    Rectangle {
        x: 159; y: 16; width: 103.5; height: 350
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }

    // + | - segmented control
    Rectangle {
        x: 161; y: 374; width: 48; height: 25; radius: 6
        color: root.btnFill
        Rectangle { x: 23.5; y: 5; width: 1; height: 15; color: root.segDivider }
        // + glyph
        Rectangle { x: 7.5; y: 12; width: 9; height: 1.2; radius: 0.5; color: root.btnText }
        Rectangle { x: 11.4; y: 8; width: 1.2; height: 9; radius: 0.5; color: root.btnText }
        // - glyph
        Rectangle { x: 31.5; y: 12; width: 9; height: 1.2; radius: 0.5; color: root.btnText }
        MouseArea {
            anchors.fill: parent
            onClicked: function(m) {
                if (m.x < width / 2) root.addSignatureClicked()
                else root.removeSignatureClicked()
            }
        }
    }

    // Split dimple 2
    Rectangle { x: 264.5; y: 212; width: 5.5; height: 5.5; radius: 2.75; color: root.dimpleColor }

    // Column 3: HTML signature editor box (1pt outer border + 1pt ground gap + white HTML canvas)
    Rectangle {
        x: 271.5; y: 16; width: 268.5; height: 350
        color: root.groundColor
        border.width: 1
        border.color: root.editorBoxBorder
        Rectangle {
            x: 2; y: 2; width: parent.width - 4; height: parent.height - 3
            color: "#ffffff"
        }
    }

    CheckRow {
        x: 271.5; y: 374; width: 264
        checked: root.matchDefaultFont
        label: "Always match my default message font"
        onToggled: root.matchDefaultFont = !root.matchDefaultFont
    }

    Text {
        x: 287.5; y: 393; width: 248.5; height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "< do not localize >" : root.fontNoticeText
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }

    // Full-width horizontal divider
    Rectangle { x: 0; y: 418.5; width: 550; height: 1; color: root.sepColor }

    // Bottom Choose Signature bar
    Text {
        x: 100.5; y: 436; width: 115.5; height: 16
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Choose Signature:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
    }

    Rectangle {
        x: 220; y: 432; width: 164.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            x: 11; y: 0; width: parent.width - 28; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: root.chooseSignature; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering; elide: Text.ElideRight
        }
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
            width: 9; height: 14
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(1.8, 5.2); ctx.lineTo(4.5, 2.5); ctx.lineTo(7.2, 5.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(1.8, 8.8); ctx.lineTo(4.5, 11.5); ctx.lineTo(7.2, 8.8); ctx.stroke()
            }
        }
    }

    CheckRow {
        x: 221; y: 464; width: 235
        checked: root.placeAboveQuoted
        label: "Place signature above quoted text"
        onToggled: root.placeAboveQuoted = !root.placeAboveQuoted
    }

    // Circular ? help button
    Rectangle {
        x: 510; y: 456; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }
}
