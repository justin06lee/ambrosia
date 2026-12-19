import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 508
    implicitHeight: 180
    clip: true

    property bool dk: Theme.dark

    signal readLicense()
    signal disagreed()
    signal agreed()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 20
        width: 468
        text: "To continue installing the software, you must agree to the terms of the software license agreement."
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Text {
        x: 20
        y: 63
        width: 468
        text: "Click Agree to continue, or click Disagree to cancel the installation and quit the Installer."
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    // Read License button
    Rectangle {
        x: 20
        y: 136
        width: 105
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Read License"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.readLicense()
        }
    }

    // Disagree button
    Rectangle {
        x: 328
        y: 136
        width: 78
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Disagree"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.disagreed()
        }
    }

    // Agree button
    Rectangle {
        x: 418
        y: 136
        width: 70
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Agree"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.agreed()
        }
    }
}
