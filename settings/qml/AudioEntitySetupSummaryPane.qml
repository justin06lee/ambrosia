import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Audio Entity Setup Summary Pane — pixel-matched to AACAssistantSummaryViewController-view-500x455 (500x455pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string successTitle: "Setup Succeeded"
    property string successBody: "All settings have been applied to the entities and they are now ready to be used."
    property string failureTitle: "Setup Failed"
    property string failureBody: "Applying the settings to the selected entities failed with the following errors."
    property var errors: []

    width: 500
    height: 455
    implicitWidth: 500
    implicitHeight: 455
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 0
        y: 1
        text: root.successTitle
        font.family: Theme.uiFont
        font.pixelSize: 26
        color: root.dark ? "#ffffff" : "#000000"
    }

    Text {
        x: 0
        y: 39.5
        text: root.successBody
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#ffffff" : "#000000"
    }

    Text {
        x: 0
        y: 56
        text: root.failureTitle
        font.family: Theme.uiFont
        font.pixelSize: 26
        color: root.dark ? "#ffffff" : "#000000"
    }

    Text {
        x: 0
        y: 94.5
        text: root.failureBody
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        x: 0
        y: 118
        width: 500
        height: 337
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 0.5
        border.color: root.dark ? "#3e3e3e" : "#eaeaea"

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            color: "transparent"
            border.width: 0.5
            border.color: root.dark ? "#3a3a3a" : "#ededed"
        }

        ListView {
            anchors.fill: parent
            anchors.margins: 6
            clip: true
            model: root.errors
            delegate: Text {
                width: ListView.view.width
                text: modelData
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: root.dark ? "#e1e1e1" : "#202020"
                wrapMode: Text.Wrap
            }
        }
    }
}
