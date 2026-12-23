import QtQuick
import Ambrosia

// macOS 27.3 Contacts Card Action Bar — pixel-matched to ABCleanWindow.nib (661×438 pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    signal addField()
    signal addContact()
    signal ignoreContact()
    signal markUnknown()
    signal addToContacts()
    signal editContact()
    signal shareContact()

    width: 661
    height: 438
    implicitWidth: 661
    implicitHeight: 438
    color: dark ? "#1e1e1e" : "#ffffff"

    component ActionPill: Rectangle {
        id: pill
        property string label: ""
        signal triggered()
        y: 395.5
        height: 24
        radius: 6
        color: ma.pressed
            ? (root.dark ? "#3e3e3e" : "#dbdbdb")
            : (root.dark ? "#303030" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: pill.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: pill.triggered()
        }
    }

    // Add (+) icon button
    Rectangle {
        x: 20
        y: 397
        width: 38
        height: 21
        radius: 5
        color: plusMa.pressed
            ? (root.dark ? "#3e3e3e" : "#dbdbdb")
            : (root.dark ? "#303030" : "#ebebeb")

        Canvas {
            id: plusIcon
            anchors.fill: parent
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.fillStyle = isDark ? "#e0e0e0" : "#242424"
                ctx.fillRect(14, 10, 10, 1.2)
                ctx.fillRect(18.4, 5.5, 1.2, 10)
            }
        }

        MouseArea {
            id: plusMa
            anchors.fill: parent
            onClicked: root.addField()
        }
    }

    ActionPill { x: 66;    width: 100;   label: "Add Contact";     onTriggered: root.addContact() }
    ActionPill { x: 174;   width: 72;    label: "Ignore";          onTriggered: root.ignoreContact() }
    ActionPill { x: 254;   width: 132;   label: "Mark as Unknown"; onTriggered: root.markUnknown() }
    ActionPill { x: 394.5; width: 122.5; label: "Add to Contacts"; onTriggered: root.addToContacts() }
    ActionPill { x: 525;   width: 70;    label: "Edit";            onTriggered: root.editContact() }

    // Share icon button
    Rectangle {
        x: 603
        y: 397
        width: 38
        height: 21
        radius: 5
        color: shareMa.pressed
            ? (root.dark ? "#3e3e3e" : "#dbdbdb")
            : (root.dark ? "#303030" : "#ebebeb")

        Canvas {
            id: shareIcon
            anchors.fill: parent
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = isDark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // Tray box (open top center)
                ctx.beginPath()
                ctx.moveTo(16.5, 8.2)
                ctx.lineTo(14.5, 8.2)
                ctx.lineTo(14.5, 16.5)
                ctx.lineTo(23.5, 16.5)
                ctx.lineTo(23.5, 8.2)
                ctx.lineTo(21.5, 8.2)
                ctx.stroke()
                // Up arrow
                ctx.beginPath()
                ctx.moveTo(19.0, 12.2)
                ctx.lineTo(19.0, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(16.6, 6.9)
                ctx.lineTo(19.0, 4.5)
                ctx.lineTo(21.4, 6.9)
                ctx.stroke()
            }
        }

        MouseArea {
            id: shareMa
            anchors.fill: parent
            onClicked: root.shareContact()
        }
    }
}
