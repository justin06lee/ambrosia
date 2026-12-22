// SafariVirtualCardSheet.qml — macOS 27.3 Safari Virtual Credit Card Details sheet
// Nib: Safari.framework/CreditCardDetailViewController.nib (469x375)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 469
    implicitHeight: 375
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string cardName: ""
    property string cardNumber: ""
    property string expiration: ""
    property string securityCode: ""
    property string network: ""
    property string footerText: "Use this virtual card number for online purchases."

    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"

    color: bgColor

    component FormField: Rectangle {
        property string value: ""
        signal edited(string v)
        width: 222; height: 26; radius: 7
        color: root.fieldBorder
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: parent.parent.value
                onTextEdited: parent.parent.edited(text)
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelColor
                clip: true
            }
        }
    }

    Text {
        x: 20; y: 20; width: 429
        horizontalAlignment: Text.AlignHCenter
        text: "Virtual Card Number"
        font.family: Theme.uiFont
        font.pixelSize: 15
        color: root.labelColor
    }

    Text {
        x: 42; y: 63; width: 155
        horizontalAlignment: Text.AlignRight
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    FormField { x: 204; y: 58; value: root.cardName; onEdited: v => root.cardName = v }

    Text {
        x: 42; y: 93; width: 155
        horizontalAlignment: Text.AlignRight
        text: "Virtual Card Number:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    FormField { x: 204; y: 88; value: root.cardNumber; onEdited: v => root.cardNumber = v }

    Text {
        x: 42; y: 123; width: 155
        horizontalAlignment: Text.AlignRight
        text: "Expiration:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    FormField { x: 204; y: 118; value: root.expiration; onEdited: v => root.expiration = v }

    Text {
        x: 42; y: 153; width: 155
        horizontalAlignment: Text.AlignRight
        text: "Security Code:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    FormField { x: 204; y: 148; value: root.securityCode; onEdited: v => root.securityCode = v }

    Text {
        x: 42; y: 183; width: 155
        horizontalAlignment: Text.AlignRight
        text: "Network:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    FormField { x: 204; y: 178; value: root.network; onEdited: v => root.network = v }

    Rectangle {
        x: 42; y: 229.5; width: 385; height: 1
        color: root.ruleColor
    }

    Text {
        x: 57; y: 249; width: 355
        text: root.matchNib ? "Footer Text (do not localize)" : root.footerText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 373; y: 331; width: 76; height: 24; radius: 6
        color: doneMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: doneMa
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
