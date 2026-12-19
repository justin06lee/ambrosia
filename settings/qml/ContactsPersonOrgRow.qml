// macOS 26 Contacts person and organization list cell (PersonListCell-view-271x52).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 271
    implicitHeight: 52

    property bool isDark: Theme.dark
    property string personName: "Person Name"
    property string organizationName: "Organization Name"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 44.5; y: 11
        width: parent.width - 54
        elide: Text.ElideRight
        text: root.personName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 44.5; y: 27
        width: parent.width - 54
        elide: Text.ElideRight
        text: root.organizationName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
}
