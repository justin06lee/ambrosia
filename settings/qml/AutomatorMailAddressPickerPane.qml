import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string searchQuery: ""
    property int cardCount: 0

    signal toClicked()
    signal ccClicked()
    signal bccClicked()
    signal doneClicked()

    implicitWidth: 459
    implicitHeight: 288
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color sqBorder: root.dark ? "#5b5959" : "#b4b4b4"
    readonly property color sqTop: root.dark ? "#454343" : "#fafafa"
    readonly property color sqBot: root.dark ? "#3f3d3d" : "#f5f5f5"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderText: root.dark ? "#8b8a8a" : "#767676"
    readonly property color wellFill: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellAlt: root.dark ? "#292929" : "#f4f5f5"
    readonly property color hdrTick: root.dark ? "#424242" : "#e5e5e5"
    readonly property color splitRule: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color hdrRule: root.dark ? "#383838" : "#e5e5e5"
    readonly property color hdrSubRule: root.dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color hdrText: root.dark ? "#ffffff" : "#272727"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component SquareRecipientBtn: Rectangle {
        property string label: ""
        signal triggered()
        width: 48; height: 22
        border.width: 1
        border.color: root.sqBorder
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.sqTop }
            GradientStop { position: 1.0; color: root.sqBot }
        }
        Text {
            anchors.centerIn: parent
            text: parent.label
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.triggered() }
    }

    SquareRecipientBtn { x: 20;  y: 14; label: "To:";  onTriggered: root.toClicked() }
    SquareRecipientBtn { x: 70;  y: 14; label: "Cc:";  onTriggered: root.ccClicked() }
    SquareRecipientBtn { x: 120; y: 14; label: "Bcc:"; onTriggered: root.bccClicked() }

    Text {
        x: 248; y: 55.5; width: 46; height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: root.cardCount + " cards"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    // Search capsule
    Rectangle {
        x: 300; y: 49.5; width: 132; height: 26; radius: 13
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 12
            color: root.fieldFill
            Canvas {
                x: 7; y: 5; width: 14; height: 14
                property color ink: root.placeholderText
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"
                    ctx.beginPath(); ctx.arc(5.8, 5.8, 4.1, 0, Math.PI * 2); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(8.9, 8.9); ctx.lineTo(12.2, 12.2); ctx.stroke()
                }
            }
            Text {
                x: 24; y: 0; width: parent.width - 30; height: parent.height
                verticalAlignment: Text.AlignVCenter
                text: "Search"
                visible: root.searchQuery.length === 0
                color: root.placeholderText
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 24; anchors.rightMargin: 8
                verticalAlignment: Text.AlignVCenter
                text: root.searchQuery
                onTextEdited: root.searchQuery = text
                color: root.primaryText
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
                clip: true
            }
        }
    }

    // Split people picker table well
    Item {
        x: 20; y: 81; width: 419; height: 143
        clip: true

        Rectangle { anchors.fill: parent; color: root.wellFill }

        // Rounded inset alternating row pills in Name pane
        Rectangle { x: 142; y: 52;  width: 267; height: 19; radius: 6; color: root.wellAlt }
        Rectangle { x: 142; y: 90;  width: 267; height: 19; radius: 6; color: root.wellAlt }
        Rectangle { x: 142; y: 128; width: 267; height: 19; radius: 6; color: root.wellAlt }

        // Header column divider ticks
        Rectangle { x: 9;     y: 6.5; width: 1; height: 15.5; color: root.hdrTick }
        Rectangle { x: 122;   y: 6.5; width: 1; height: 15.5; color: root.hdrTick }
        Rectangle { x: 141;   y: 6.5; width: 1; height: 15.5; color: root.hdrTick }
        Rectangle { x: 345.5; y: 6.5; width: 1; height: 15.5; color: root.hdrTick }
        Rectangle { x: 408;   y: 6.5; width: 1; height: 15.5; color: root.hdrTick }
        Rectangle { x: 418;   y: 6.5; width: 1; height: 15.5; color: root.hdrTick }

        Text {
            x: 29; y: 7; width: 90; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Group"
            color: root.hdrText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        Text {
            x: 152; y: 7; width: 180; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Name"
            color: root.hdrText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }

        // Split vertical rule & horizontal header rule
        Rectangle { x: 132; y: 0;  width: 1;   height: 143; color: root.splitRule }
        Rectangle { x: 0;   y: 27; width: 419; height: 1;   color: root.hdrRule }
        Rectangle { x: 0;   y: 28; width: 419; height: 0.5; color: root.hdrSubRule }
    }

    // Done button
    Rectangle {
        x: 383; y: 244; width: 56; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Done"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked() }
    }
}
