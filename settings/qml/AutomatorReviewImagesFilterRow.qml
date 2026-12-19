import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 409
    implicitHeight: 34
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property bool approved: false
    property bool rejected: false
    property bool skipped: false
    signal filterChanged(bool approved, bool rejected, bool skipped)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 10
        y: 10
        text: "Return:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    component InlineCheck: Item {
        id: ic
        property string label: ""
        property bool checked: false
        signal toggled(bool v)

        y: 10
        height: 14
        width: 112

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: ic.checked
                   ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                   : (root.dk ? "#343434" : "#dedede")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: ic.label
            color: root.dk ? "#dddddd" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                ic.checked = !ic.checked
                ic.toggled(ic.checked)
            }
        }
    }

    InlineCheck {
        x: 56.5
        label: "Approved images"
        checked: root.approved
        onToggled: function(v) { root.approved = v; root.filterChanged(root.approved, root.rejected, root.skipped) }
    }

    InlineCheck {
        x: 174
        label: "Rejected images"
        checked: root.rejected
        onToggled: function(v) { root.rejected = v; root.filterChanged(root.approved, root.rejected, root.skipped) }
    }

    InlineCheck {
        x: 287
        label: "Skipped images"
        checked: root.skipped
        onToggled: function(v) { root.skipped = v; root.filterChanged(root.approved, root.rejected, root.skipped) }
    }
}
