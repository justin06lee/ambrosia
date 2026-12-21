// macOS 27.3 Golden Gate ColorSync Utility Image Info sheet (FilterDoc-win-383x205).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 383
    implicitHeight: 204

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string imageSize: ""
    property string imageDpi: ""
    property string colorModel: ""
    property string colorSyncProfile: ""
    signal okClicked()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    Text {
        x: 0
        y: 18.5
        width: 123.5
        text: "Image Size:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        visible: root.imageSize.length > 0
        x: 131
        y: 18.5
        width: 232
        elide: Text.ElideRight
        text: root.imageSize
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 49.5
        width: 123.5
        text: "Image  DPI:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        visible: root.imageDpi.length > 0
        x: 131
        y: 49.5
        width: 232
        elide: Text.ElideRight
        text: root.imageDpi
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 79.5
        width: 123.5
        text: "Color Model:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        visible: root.colorModel.length > 0
        x: 131
        y: 79.5
        width: 232
        elide: Text.ElideRight
        text: root.colorModel
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 110.5
        width: 123.5
        text: "ColorSync Profile:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        visible: root.colorSyncProfile.length > 0
        x: 131
        y: 110.5
        width: 232
        elide: Text.ElideRight
        text: root.colorSyncProfile
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 293
        y: 160
        width: 70
        height: 24
        radius: 6
        color: root.isDark ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked()
        }
    }
}
