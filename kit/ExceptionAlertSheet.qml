import QtQuick
import Ambrosia

// Shared macOS Internal Error / Exception Alert sheet, pixel-matched to macOS 26
// AppKit.framework NSExceptionAlert.nib (479×333 pt).
Rectangle {
    id: root

    implicitWidth: 479
    implicitHeight: 333
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string heading: "Internal Error"
    property string message: "An uncaught exception was raised. Choose \"Continue\" to continue running in an inconsistent state. Choose \"Crash\" to halt the application and file a bug with Crash Reporter. Choosing \"Crash\" will result in the loss of all unsaved data."
    property string detailsText: ""
    property bool showingDetails: true

    signal showDetailsToggled()
    signal crashClicked()
    signal continueClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color boxBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color boxFill: Theme.dark ? "#1e1e1e" : "#ffffff"

    // App icon slot (64×64)
    Canvas {
        x: 20; y: 20; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            // Folder back tab
            ctx.fillStyle = "#3ba9ea"
            ctx.beginPath()
            ctx.roundedRect(3, 9, 58, 45, 5, 5)
            ctx.fill()
            // Folder front face
            var g = ctx.createLinearGradient(0, 16, 0, 54)
            g.addColorStop(0, "#66c8fa")
            g.addColorStop(1, "#3ba7e8")
            ctx.fillStyle = g
            ctx.beginPath()
            ctx.roundedRect(3, 16, 58, 38, 5, 5)
            ctx.fill()
        }
    }

    Text {
        x: 92; y: 20; width: 367; height: 16
        text: root.heading
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 92; y: 44; width: 367; height: 56
        text: root.message
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 92; y: 108; width: 367; height: 161
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
        clip: true

        Flickable {
            anchors.fill: parent
            anchors.margins: 6
            contentHeight: detailsLabel.implicitHeight
            clip: true
            Text {
                id: detailsLabel
                width: parent.width
                text: root.detailsText
                color: root.labelInk
                font.family: Theme.monoFont
                font.pixelSize: 11
                wrapMode: Text.WrapAnywhere
            }
        }
    }

    Rectangle {
        x: 92; y: 289; width: 102.5; height: 24; radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Show Details"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.showDetailsToggled() }
    }

    Rectangle {
        x: 308.5; y: 289; width: 60; height: 24; radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Crash"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.crashClicked() }
    }

    Rectangle {
        x: 380.5; y: 289; width: 78.5; height: 24; radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Continue"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueClicked() }
    }
}
