import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int cardCount: 0
    property string searchQuery: ""

    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    implicitWidth: 500
    implicitHeight: 220
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color tableFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color zebraFill: root.dark ? "#292929" : "#f4f5f5"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color headerText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color placeholderText: root.dark ? "#8b8a8a" : "#767676"
    readonly property color sepColor: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color hdrRuleColor: root.dark ? "#363636" : "#e5e5e5"
    readonly property color tickColor: root.dark ? "#424242" : "#dedede"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component ActionBtn: Rectangle {
        property string label: ""
        signal clicked()
        height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            text: parent.label; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.clicked() }
    }

    // Card counter + Search capsule
    Text {
        x: 266; y: 12; width: 64; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: root.cardCount + (root.cardCount === 1 ? " card" : " cards")
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }

    Rectangle {
        x: 341; y: 5.5; width: 132; height: 25.5; radius: 12.75
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 11.75
            color: root.fieldFill
            Canvas {
                x: 8; y: 5.5; width: 12; height: 12
                property color ink: root.placeholderText
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.3; ctx.lineCap = "round"
                    ctx.beginPath(); ctx.arc(5.2, 5.2, 3.8, 0, Math.PI * 2); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(8.0, 8.0); ctx.lineTo(10.8, 10.8); ctx.stroke()
                }
            }
            Text {
                x: 24; y: 0; width: parent.width - 30; height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: "Search"; visible: root.searchQuery.length === 0
                color: root.placeholderText
                font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
            }
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 24; anchors.rightMargin: 8
                verticalAlignment: Text.AlignVCenter
                text: root.searchQuery; onTextEdited: root.searchQuery = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering; clip: true
            }
        }
    }

    // Split Group | Name ABPeoplePickerView (x=20..480, y=37..136)
    Item {
        x: 20; y: 37; width: 460; height: 99
        clip: true
        Rectangle { anchors.fill: parent; color: root.tableFill }

        // Column header texts
        Text {
            x: 29; y: 6; width: 100; height: 16
            verticalAlignment: Text.AlignVCenter
            text: "Group"; color: root.headerText
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }
        Text {
            x: 165; y: 6; width: 120; height: 16
            verticalAlignment: Text.AlignVCenter
            text: "Name"; color: root.headerText
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
        }

        // Header vertical separator ticks
        Rectangle { x: 9.5;   y: 6.5; width: 0.5; height: 15.5; color: root.tickColor }
        Rectangle { x: 135.5; y: 6.5; width: 0.5; height: 15.5; color: root.tickColor }
        Rectangle { x: 154.5; y: 6.5; width: 0.5; height: 15.5; color: root.tickColor }
        Rectangle { x: 358.0; y: 6.5; width: 0.5; height: 15.5; color: root.tickColor }
        Rectangle { x: 449.5; y: 6.5; width: 0.5; height: 15.5; color: root.tickColor }
        Rectangle { x: 459.5; y: 6.5; width: 0.5; height: 15.5; color: root.tickColor }

        // Header bottom rule
        Rectangle { x: 0; y: 27.0; width: parent.width; height: 1; color: root.hdrRuleColor }

        // Vertical split divider between Group (w=145) and Name (w=315)
        Rectangle { x: 145; y: 0; width: 1; height: parent.height; color: root.sepColor }

        // Inset rounded zebra row pills in right pane
        Rectangle { x: 155; y: 52; width: 295; height: 19; radius: 6; color: root.zebraFill }
        Rectangle { x: 155; y: 90; width: 295; height: 19; radius: 6; color: root.zebraFill }
    }

    // Explanatory note
    Text {
        x: 18; y: 144; width: 440; height: 28
        wrapMode: Text.WordWrap
        text: "Bold highlighting indicates the email, phone, or address that will be used for a group member."
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }

    // Circular ? help button (20x20)
    Rectangle {
        x: 20; y: 179; width: 20; height: 20; radius: 10
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 12; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    ActionBtn { x: 359.5; y: 176; width: 66; label: "Cancel"; onClicked: root.cancelClicked() }
    ActionBtn { x: 437.5; y: 176; width: 42.5; label: "OK"; onClicked: root.okClicked() }
}
