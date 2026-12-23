import QtQuick
import Ambrosia

// Preview Adjust Size sheet (PVDocumentSizing-win-415x409, 415x409pt).
// Measured against macOS 27.3 Preview PVDocumentSizing in Dark and Light modes.
Item {
    id: root
    implicitWidth: 415
    implicitHeight: 409
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string fitInto: "Item1"
    property bool fitIntoEnabled: true
    property string widthValue: ""
    property string heightValue: ""
    property string resolutionValue: ""
    property string sizeUnit: "Item1"
    property string resolutionUnit: "Item1"
    property bool scaleProportionally: false
    property bool scaleProportionallyEnabled: true
    property bool resampleImage: false
    property string resultingSizeLine1: "System Font Text"
    property string resultingSizeLine2: "System Font Text"

    signal cancelled()
    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color popupFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color popupDisabledFill: dark ? "#333232" : "#ededed"
    readonly property color disabledText: dark ? "#616060" : "#b8b8b8"
    readonly property color checkDisabledFill: dark ? "#333232" : "#ededed"
    readonly property color checkDisabledText: dark ? "#616060" : "#b8b8b8"
    readonly property color checkEnabledFill: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color checkCheckedFill: dark ? "#4a4848" : "#d3d3d3"
    readonly property color lockColor: dark ? "#a8a8a8" : "#6b6b6b"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Section 1 heading
    Text {
        x: 29
        y: 20
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Image Dimensions"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.primaryText
    }

    // Image Dimensions card
    Rectangle {
        x: 20
        y: 32
        width: 375
        height: 233
        radius: 10
        color: root.cardFill

        Text {
            x: 33.5
            y: 24
            width: 49.5
            height: 16
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: "Fit into:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }

        // Fit into popup (disabled by default)
        Rectangle {
            x: 89
            y: 20
            width: 124
            height: 24
            radius: 6
            color: root.fitIntoEnabled ? root.popupFill : root.popupDisabledFill

            Text {
                x: 11
                anchors.verticalCenter: parent.verticalCenter
                text: root.fitInto
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.fitIntoEnabled ? root.controlText : root.disabledText
            }

            Canvas {
                id: fitChevron
                x: 104
                y: 5
                width: 12
                height: 14
                property color col: root.fitIntoEnabled ? root.controlText : root.disabledText
                onColChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = col;
                    ctx.lineWidth = 1.4;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2);
                    ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 219
            y: 24
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: "pixels"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }

        // Width / Height / Resolution rows
        component DimField: Rectangle {
            property alias value: ti.text
            x: 88
            width: 106
            height: 26
            radius: 6
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                id: ti
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.primaryText
                clip: true
            }
        }

        Text {
            x: 39
            y: 68
            width: 44
            height: 16
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: "Width:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }
        DimField {
            y: 63
            value: root.widthValue
            onValueChanged: root.widthValue = value
        }

        Text {
            x: 35
            y: 102
            width: 48
            height: 16
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: "Height:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }
        DimField {
            y: 97
            value: root.heightValue
            onValueChanged: root.heightValue = value
        }

        Text {
            x: 11.5
            y: 136
            width: 71.5
            height: 16
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: "Resolution:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }
        DimField {
            y: 131
            value: root.resolutionValue
            onValueChanged: root.resolutionValue = value
        }

        // Open aspect-ratio padlock icon
        Canvas {
            id: lockIcon
            x: 210
            y: 84
            width: 18
            height: 18
            property color col: root.lockColor
            onColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = col;
                ctx.lineWidth = 1.1;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                // Padlock body
                ctx.strokeRect(2.5, 8.5, 7.5, 6.0);
                // Open shackle extending right
                ctx.beginPath();
                ctx.moveTo(8.5, 8.5);
                ctx.lineTo(8.5, 5.2);
                ctx.arc(11.3, 5.2, 2.8, Math.PI, 0, false);
                ctx.lineTo(14.1, 6.8);
                ctx.stroke();
            }
        }

        // Unit popup buttons
        component UnitPopup: Rectangle {
            id: up
            property string currentText: "No Value"
            x: 235
            width: 124
            height: 24
            radius: 6
            color: root.popupFill

            Text {
                x: 11
                anchors.verticalCenter: parent.verticalCenter
                text: up.currentText
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.controlText
            }

            Canvas {
                id: unitChevron
                x: 104
                y: 5
                width: 12
                height: 14
                property color col: root.controlText
                onColChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = col;
                    ctx.lineWidth = 1.4;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2);
                    ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8);
                    ctx.stroke();
                }
            }
        }

        UnitPopup {
            y: 81
            currentText: root.sizeUnit
        }

        UnitPopup {
            y: 132
            currentText: root.resolutionUnit
        }

        // Scale proportionally (disabled by default)
        Rectangle {
            x: 89
            y: 169.5
            width: 16
            height: 16
            radius: 4.5
            color: root.scaleProportionallyEnabled ? (root.scaleProportionally ? root.checkCheckedFill : root.checkEnabledFill) : root.checkDisabledFill
        }
        Text {
            x: 111
            y: 169.5
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: "Scale proportionally"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.scaleProportionallyEnabled ? root.primaryText : root.checkDisabledText
        }

        // Resample image checkbox
        Rectangle {
            x: 89
            y: 197
            width: 16
            height: 16
            radius: 4.5
            color: root.resampleImage ? root.checkCheckedFill : root.checkEnabledFill
        }
        Text {
            x: 111
            y: 197
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: "Resample image"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }
        MouseArea {
            x: 89
            y: 195
            width: 140
            height: 20
            onClicked: root.resampleImage = !root.resampleImage
        }
    }

    // Section 2 heading
    Text {
        x: 29
        y: 273
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Resulting Size"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.primaryText
    }

    // Resulting Size card
    Rectangle {
        x: 20
        y: 285
        width: 375
        height: 60
        radius: 10
        color: root.cardFill

        Text {
            x: 14
            y: 10
            text: root.resultingSizeLine1
            visible: text.length > 0
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }
        Text {
            x: 14
            y: 34
            text: root.resultingSizeLine2
            visible: text.length > 0
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }
    }

    // Bottom buttons
    Rectangle {
        x: 251
        y: 365
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 329
        y: 365
        width: 66
        height: 24
        radius: 6
        color: okMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
