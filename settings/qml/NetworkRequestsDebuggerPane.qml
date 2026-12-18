// NetworkRequestsDebuggerPane — macOS 26 FBADebugRequestsWindowController-win-684x539
// Feedback Assistant network requests inspector with Time/URL/Method table and Request/Response Header & Body panes.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 684
    implicitHeight: 539
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property string requestHeaderText: ""
    property string responseHeaderText: ""
    property string requestBodyText: ""
    property string responseBodyText: ""

    // Overall inspector background
    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    // Top requests table surface
    Rectangle {
        x: 0; y: 0; width: parent.width; height: 164
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    // Table header labels
    Text {
        x: 20; y: 7.5
        text: "Time"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"
    }
    Text {
        x: 130; y: 7.5
        text: "URL"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"
    }
    Text {
        x: 511; y: 7.5
        text: "Method"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"
    }

    // Column separators
    Rectangle { x: 123.5; y: 6.5; width: 1; height: 15; color: root.isDark ? "#424242" : "#e5e5e5" }
    Rectangle { x: 504; y: 6.5; width: 1; height: 15; color: root.isDark ? "#424242" : "#e5e5e5" }
    Rectangle { x: 644.5; y: 6.5; width: 1; height: 15; color: root.isDark ? "#424242" : "#e5e5e5" }

    // Header bottom rule
    Rectangle { x: 0; y: 27; width: parent.width; height: 1; color: root.isDark ? "#383838" : "#e5e5e5" }
    Rectangle { x: 0; y: 28; width: parent.width; height: 0.5; color: root.isDark ? "#2e2e2e" : "#e5e5e5" }

    // Section labels
    Text {
        x: 5; y: 176.5
        text: "Request Header"
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        color: root.isDark ? "#fafafa" : "#060606"
    }
    Text {
        x: 350; y: 176.5
        text: "Response Header"
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        color: root.isDark ? "#fafafa" : "#060606"
    }
    Text {
        x: 5; y: 319.5
        text: "Request Body"
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        color: root.isDark ? "#fafafa" : "#060606"
    }
    Text {
        x: 350; y: 319.5
        text: "Response Body"
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        color: root.isDark ? "#fafafa" : "#060606"
    }

    // 4 inspector text surfaces
    Rectangle {
        x: 0; y: 194; width: 335; height: 113
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        TextEdit {
            anchors.fill: parent; anchors.margins: 6
            text: root.requestHeaderText
            readOnly: true
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.isDark ? "#dfdfdf" : "#232323"
        }
    }
    Rectangle {
        x: 345; y: 194; width: 339; height: 113
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        TextEdit {
            anchors.fill: parent; anchors.margins: 6
            text: root.responseHeaderText
            readOnly: true
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.isDark ? "#dfdfdf" : "#232323"
        }
    }
    Rectangle {
        x: 0; y: 337; width: 335; height: 202
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        TextEdit {
            anchors.fill: parent; anchors.margins: 6
            text: root.requestBodyText
            readOnly: true
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.isDark ? "#dfdfdf" : "#232323"
        }
    }
    Rectangle {
        x: 345; y: 337; width: 339; height: 202
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        TextEdit {
            anchors.fill: parent; anchors.margins: 6
            text: root.responseBodyText
            readOnly: true
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.isDark ? "#dfdfdf" : "#232323"
        }
    }
}
