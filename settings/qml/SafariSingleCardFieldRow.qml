// SafariSingleCardFieldRow.qml — macOS 27.3 Safari Single Credit Card Field AutoFill row
// Nib: Safari.framework/SingleCreditCardDataAutoFillCellView.nib (269x45)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 269
    implicitHeight: 45
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string fieldValue: "09/28"
    property string fieldType: "Expiration Date"

    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryColor: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryColor: dark ? "#d2d2d2" : "#404040"

    color: bgColor

    Text {
        x: 0; y: 6; width: 269
        text: root.matchNib ? "credit card data value (do not localize)" : root.fieldValue
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryColor
        elide: Text.ElideRight
    }

    Text {
        x: 0; y: 23; width: 269
        text: root.matchNib ? "credit card data type (do not localize)" : root.fieldType
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.secondaryColor
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
