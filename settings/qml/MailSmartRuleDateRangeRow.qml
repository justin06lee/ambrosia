// macOS 26 Mail Smart Mailbox date range criterion row (SmartMailboxCriterionView-view-538x28-10).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 538
    implicitHeight: 28

    property bool isDark: Theme.dark
    property var fields: ["Date received", "Date sent", "Date last viewed"]
    property int fieldIndex: 0
    property var operators: ["is in the date range", "is before", "is after"]
    property int operatorIndex: 0
    property string startDate: "9/  1/2007"
    property string endDate: "10/  1/2007"
    signal ruleChanged()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    component SmallPopup: Rectangle {
        property var items: []
        property int currentIndex: 0
        signal picked(int idx)
        height: 20
        radius: 5
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            x: 10
            width: parent.width - 26
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: (parent.currentIndex >= 0 && parent.currentIndex < parent.items.length) ? parent.items[parent.currentIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: chev
            x: parent.width - 17.5
            y: 3
            width: 12
            height: 14
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#c8c8c8" : "#262626"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.2); ctx.lineTo(5.5, 2.7); ctx.lineTo(8.0, 5.2)
                ctx.moveTo(3.0, 8.8); ctx.lineTo(5.5, 11.3); ctx.lineTo(8.0, 8.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (parent.items.length > 0) {
                    parent.picked((parent.currentIndex + 1) % parent.items.length)
                }
            }
        }
    }

    component SmallStepper: Rectangle {
        signal stepUp()
        signal stepDown()
        width: 17
        height: 20
        radius: 5
        color: root.isDark ? "#303030" : "#e3e3e3"

        Rectangle {
            x: 3
            y: 9.5
            width: parent.width - 6
            height: 1
            color: root.isDark ? "#505050" : "#c3c3c3"
        }

        Canvas {
            id: stpCanvas
            anchors.fill: parent
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#bcbcbc" : "#727272"
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(5.5, 6.2); ctx.lineTo(8.5, 3.3); ctx.lineTo(11.5, 6.2)
                ctx.moveTo(5.5, 13.8); ctx.lineTo(8.5, 16.7); ctx.lineTo(11.5, 13.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: function(m) {
                if (m.y < parent.height / 2) parent.stepUp()
                else parent.stepDown()
            }
        }
    }

    SmallPopup {
        x: 10; y: 4; width: 126
        items: root.fields
        currentIndex: root.fieldIndex
        onPicked: function(i) { root.fieldIndex = i; root.ruleChanged() }
    }

    SmallPopup {
        x: 142; y: 4; width: 140.5
        items: root.operators
        currentIndex: root.operatorIndex
        onPicked: function(i) { root.operatorIndex = i; root.ruleChanged() }
    }

    Rectangle {
        x: 287.5; y: 3; width: 70; height: 22; radius: 5.5
        color: root.isDark ? "#171717" : "#fefefe"
        border.width: 1; border.color: root.isDark ? "#292929" : "#e3e3e3"

        Rectangle {
            visible: !root.isDark
            anchors.fill: parent
            anchors.margins: 2
            radius: 3.5
            color: "#ffffff"
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignRight
            text: root.startDate
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.isDark ? "#dfdfdf" : "#272727"
            renderType: Text.QtRendering
            onTextEdited: { root.startDate = text; root.ruleChanged() }
        }
    }

    SmallStepper { x: 360.5; y: 4; onStepUp: root.ruleChanged(); onStepDown: root.ruleChanged() }

    Text {
        x: 383
        y: 7.5
        text: "to"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#dfdfdf" : "#272727"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 399.5; y: 3; width: 70; height: 22; radius: 5.5
        color: root.isDark ? "#171717" : "#fefefe"
        border.width: 1; border.color: root.isDark ? "#292929" : "#e3e3e3"

        Rectangle {
            visible: !root.isDark
            anchors.fill: parent
            anchors.margins: 2
            radius: 3.5
            color: "#ffffff"
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignRight
            text: root.endDate
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.isDark ? "#dfdfdf" : "#272727"
            renderType: Text.QtRendering
            onTextEdited: { root.endDate = text; root.ruleChanged() }
        }
    }

    SmallStepper { x: 472.5; y: 4; onStepUp: root.ruleChanged(); onStepDown: root.ruleChanged() }
}
