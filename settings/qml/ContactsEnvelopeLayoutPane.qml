// macOS 27.3 Contacts Envelope Printing Layout tab pane (ABEnvelopePrinting.nib Layout tab, 384×275 pt).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 384
    implicitHeight: 275

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var layouts: ["Save", "No. 10", "DL", "Monarch", "Custom"]
    property int layoutIndex: 0
    property var units: ["Inches", "Centimeters", "Points"]
    property int unitIndex: 0

    property string envelopeWidth: ""
    property string envelopeHeight: ""
    property string recipientTop: ""
    property string recipientWidth: ""
    property string recipientLeft: ""
    property string recipientHeight: ""
    property string senderTop: ""
    property string senderWidth: ""
    property string senderLeft: ""
    property string senderHeight: ""

    signal layoutChanged(int index)
    signal unitChanged(int index)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    component PopupChip: Rectangle {
        id: pop
        property string label: ""
        signal triggered()
        height: 24
        radius: 6
        color: root.isDark ? "#363636" : "#efefef"

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: pop.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e0e0e0" : "#242424"
            font.letterSpacing: Theme.trackingFor(13)
        }

        Canvas {
            id: chevCanvas
            width: 8
            height: 12
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            property bool dk: root.isDark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.5); ctx.lineTo(4, 2); ctx.lineTo(6.5, 4.5)
                ctx.moveTo(1.5, 7.5); ctx.lineTo(4, 10); ctx.lineTo(6.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: pop.triggered()
        }
    }

    component MetricField: Rectangle {
        id: fld
        property alias text: inp.text
        width: 62
        height: 24
        radius: 6
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            id: inp
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"
            selectByMouse: true
            clip: true
            font.letterSpacing: Theme.trackingFor(13)
        }
    }

    Text {
        x: 78
        y: 21
        width: 45
        horizontalAlignment: Text.AlignRight
        text: "Layout:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(13)
    }

    PopupChip {
        x: 127
        y: 17
        width: 134
        label: root.layouts[root.layoutIndex]
        onTriggered: {
            root.layoutIndex = (root.layoutIndex + 1) % root.layouts.length
            root.layoutChanged(root.layoutIndex)
        }
    }

    PopupChip {
        x: 268
        y: 17
        width: 104
        label: root.units[root.unitIndex]
        onTriggered: {
            root.unitIndex = (root.unitIndex + 1) % root.units.length
            root.unitChanged(root.unitIndex)
        }
    }

    Text {
        x: 10.5
        y: 50
        text: "Envelope Size:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: "#797979"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Text {
        x: 78
        y: 77
        width: 45
        horizontalAlignment: Text.AlignRight
        text: "Width:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(11)
    }
    MetricField {
        x: 131
        y: 71.5
        text: root.envelopeWidth
        onTextChanged: root.envelopeWidth = text
    }

    Text {
        x: 233
        y: 77
        width: 45
        horizontalAlignment: Text.AlignRight
        text: "Height:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(11)
    }
    MetricField {
        x: 283
        y: 71.5
        text: root.envelopeHeight
        onTextChanged: root.envelopeHeight = text
    }

    Text {
        x: 10.5
        y: 101
        text: "Recipient:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: "#797979"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Text {
        x: 78
        y: 128
        width: 45
        horizontalAlignment: Text.AlignRight
        text: "Top:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(11)
    }
    MetricField {
        x: 131
        y: 122.5
        text: root.recipientTop
        onTextChanged: root.recipientTop = text
    }

    Text {
        x: 233
        y: 128
        width: 45
        horizontalAlignment: Text.AlignRight
        text: "Width:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(11)
    }
    MetricField {
        x: 283
        y: 122.5
        text: root.recipientWidth
        onTextChanged: root.recipientWidth = text
    }

    Text {
        x: 78
        y: 161
        width: 45
        horizontalAlignment: Text.AlignRight
        text: "Left:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(11)
    }
    MetricField {
        x: 131
        y: 155.5
        text: root.recipientLeft
        onTextChanged: root.recipientLeft = text
    }

    Text {
        x: 233
        y: 161
        width: 45
        horizontalAlignment: Text.AlignRight
        text: "Height:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(11)
    }
    MetricField {
        x: 283
        y: 155.5
        text: root.recipientHeight
        onTextChanged: root.recipientHeight = text
    }

    Text {
        x: 10.5
        y: 185
        text: "Sender:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: "#797979"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Text {
        x: 78
        y: 214
        width: 45
        horizontalAlignment: Text.AlignRight
        text: "Top:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(11)
    }
    MetricField {
        x: 131
        y: 208.5
        text: root.senderTop
        onTextChanged: root.senderTop = text
    }

    Text {
        x: 233
        y: 214
        width: 45
        horizontalAlignment: Text.AlignRight
        text: "Width:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(11)
    }
    MetricField {
        x: 283
        y: 208.5
        text: root.senderWidth
        onTextChanged: root.senderWidth = text
    }

    Text {
        x: 78
        y: 250
        width: 45
        horizontalAlignment: Text.AlignRight
        text: "Left:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(11)
    }
    MetricField {
        x: 131
        y: 244.5
        text: root.senderLeft
        onTextChanged: root.senderLeft = text
    }

    Text {
        x: 233
        y: 250
        width: 45
        horizontalAlignment: Text.AlignRight
        text: "Height:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.isDark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(11)
    }
    MetricField {
        x: 283
        y: 244.5
        text: root.senderHeight
        onTextChanged: root.senderHeight = text
    }
}
