// SafariCreditCardAutoFillRow.qml — macOS 27.3 Safari Credit Card AutoFill completion row
// Nib: Safari.framework/CreditCardAutoFillCellView.nib (412x40)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 412
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string cardName: "Personal Card"
    property string cardDescription: "Visa ending in 4242"

    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryColor: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryColor: dark ? "#d2d2d2" : "#404040"

    color: bgColor

    Text {
        x: 10; y: 5; width: 392
        text: root.matchNib ? "Card name (do not localize)" : root.cardName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryColor
        elide: Text.ElideRight
    }

    Text {
        x: 10; y: 22; width: 392
        text: root.matchNib ? "Card description (do not localize)" : root.cardDescription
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
