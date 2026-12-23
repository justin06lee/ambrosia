import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string destinationPath: ""
    property string movieDuration: ""
    property string movieWidth: ""
    property string movieHeight: ""

    implicitWidth: 320
    implicitHeight: 108
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component InputBox: Rectangle {
        property string value: ""
        signal edited(string t)
        radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                text: parent.parent.value
                onTextEdited: parent.parent.edited(text)
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }

    Text {
        x: 8; y: 18; width: 62.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Convert To:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 78.5; y: 15; width: 231.5; height: 20; radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: root.destinationPath; color: root.btnText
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

    Text {
        x: 8; y: 50; width: 102; height: 20
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignTop
        text: "Movie Duration:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    InputBox {
        x: 117; y: 49; width: 122; height: 22
        value: root.movieDuration; onEdited: function(t) { root.movieDuration = t }
    }
    Text {
        x: 243; y: 53; width: 65; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Seconds"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }

    Text {
        x: 8; y: 78; width: 102; height: 20
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignTop
        text: "Movie Dimensions:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    InputBox {
        x: 117; y: 77; width: 52; height: 22
        value: root.movieWidth; onEdited: function(t) { root.movieWidth = t }
    }
    Text {
        x: 171; y: 81; width: 14; height: 14
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: "x"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    InputBox {
        x: 187; y: 77; width: 52; height: 22
        value: root.movieHeight; onEdited: function(t) { root.movieHeight = t }
    }
    Text {
        x: 243; y: 81; width: 65; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Pixels"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
}
