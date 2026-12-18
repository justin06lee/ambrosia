// macOS 26 Directory Utility add available directory domains sheet (AddNodes-win-482x369).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 482
    implicitHeight: 369

    property bool isDark: Theme.dark
    property var domains: []
    property int selectedIndex: -1
    signal cancelClicked()
    signal addClicked(int index)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    // Table container
    Rectangle {
        x: 20
        y: 20
        width: 442
        height: 285
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"

        // Header
        Item {
            x: 1
            y: 1
            width: 440
            height: 27

            Text {
                x: 10
                y: 7
                text: "Available Directory Domains"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Normal
                color: root.isDark ? "#fafafa" : "#060606"
                renderType: Text.QtRendering
            }
        }

        // Header divider
        Rectangle {
            x: 1
            y: 28
            width: 440
            height: 1
            color: root.isDark ? "#383838" : "#e5e5e5"
        }

        // Dark mode 0.5pt sub-divider shadow
        Rectangle {
            visible: root.isDark
            x: 1
            y: 29
            width: 440
            height: 0.5
            color: "#2e2e2e"
        }

        // Zebra table rows
        Item {
            x: 1
            y: 29
            width: 440
            height: 255
            clip: true

            Repeater {
                model: 15
                Rectangle {
                    required property int index
                    x: 0
                    y: index * 18
                    width: 440
                    height: 18
                    color: (root.selectedIndex === index && index < root.domains.length)
                           ? "#0a84ff"
                           : (index % 2 === 0
                              ? (root.isDark ? "#1e1e1e" : "#ffffff")
                              : (root.isDark ? "#292929" : "#f4f5f5"))

                    // Keep the Dark 0.5pt sub-divider visible over row 0 top pixel
                    Rectangle {
                        visible: index === 0 && root.isDark && root.selectedIndex !== 0
                        x: 0
                        y: 0
                        width: 440
                        height: 0.5
                        color: "#2e2e2e"
                    }

                    Text {
                        visible: index < root.domains.length
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: index < root.domains.length ? root.domains[index] : ""
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: root.selectedIndex === index ? "#ffffff" : (root.isDark ? "#fafafa" : "#060606")
                        renderType: Text.QtRendering
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: index < root.domains.length
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }
    }

    // Cancel button
    Rectangle {
        x: 306
        y: 325
        width: 72
        height: 24
        radius: 6
        color: cancelMa.pressed
               ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
               : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // Add button
    Rectangle {
        x: 390
        y: 325
        width: 72
        height: 24
        radius: 6
        color: addMa.pressed
               ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
               : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: addMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addClicked(root.selectedIndex)
        }
    }
}
