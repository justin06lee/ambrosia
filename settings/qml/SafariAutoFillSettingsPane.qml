import QtQuick
import Ambrosia

// Safari AutoFill Settings pane (AutoFillPreferences-view-589x149, 589x149pt).
// Measured against macOS 27.3 Safari AutoFillPreferences in Dark and Light modes.
Item {
    id: root
    implicitWidth: 589
    implicitHeight: 149
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool fillContacts: false
    property bool fillPasswords: false
    property bool fillCreditCards: false
    property bool fillOtherForms: false

    signal editRequested(string category)
    signal helpRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color checkTextColor: dark ? "#e0e0e0" : "#242424"
    readonly property color checkUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color checkChecked: dark ? "#434141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 62.5
        y: 19
        width: 120
        height: 16
        text: "AutoFill web forms:"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    component AutoFillRow: Item {
        id: row
        property string category: ""
        property string label: ""
        property bool checked: false
        signal toggled(bool value)
        signal editClicked()

        x: 0
        width: 589
        height: 22

        Rectangle {
            id: box
            x: 188.5
            y: 1
            width: 16
            height: 16
            radius: 4.5
            color: row.checked ? root.checkChecked : root.checkUnchecked

            Canvas {
                id: checkCanvas
                anchors.fill: parent
                visible: row.checked
                property color glyphColor: root.checkGlyph
                onGlyphColorChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = glyphColor;
                    ctx.lineWidth = 1.9;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.2);
                    ctx.lineTo(12.2, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 211.5
            y: 1
            height: 16
            text: row.label
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkTextColor
        }

        MouseArea {
            x: 188.5
            y: 0
            width: 245
            height: 20
            onClicked: row.toggled(!row.checked)
        }

        Rectangle {
            id: editBtn
            x: 456.5
            y: 0
            width: 68
            height: 20
            radius: 5
            color: editMa.pressed ? root.btnPress : root.btnFill

            Text {
                anchors.centerIn: parent
                text: "Edit..."
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.btnText
            }

            MouseArea {
                id: editMa
                anchors.fill: parent
                onClicked: row.editClicked()
            }
        }
    }

    AutoFillRow {
        y: 18
        category: "contacts"
        label: "Using information from my contacts"
        checked: root.fillContacts
        onToggled: function(v) { root.fillContacts = v }
        onEditClicked: root.editRequested("contacts")
    }

    AutoFillRow {
        y: 48
        category: "passwords"
        label: "User names and passwords"
        checked: root.fillPasswords
        onToggled: function(v) { root.fillPasswords = v }
        onEditClicked: root.editRequested("passwords")
    }

    AutoFillRow {
        y: 78
        category: "creditCards"
        label: "Credit cards"
        checked: root.fillCreditCards
        onToggled: function(v) { root.fillCreditCards = v }
        onEditClicked: root.editRequested("creditCards")
    }

    AutoFillRow {
        y: 108
        category: "otherForms"
        label: "Other forms"
        checked: root.fillOtherForms
        onToggled: function(v) { root.fillOtherForms = v }
        onEditClicked: root.editRequested("otherForms")
    }

    Rectangle {
        x: 545
        y: 105
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            color: root.btnText
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }
}
