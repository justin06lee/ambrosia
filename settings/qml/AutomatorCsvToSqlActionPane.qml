import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int activeTab: 0
    property bool firstRowIsHeader: false
    property string sqlText: ""

    implicitWidth: 340
    implicitHeight: 182
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color boxFill: root.dark ? "#2b2929" : "#f7f7f7"
    readonly property color boxBorder: root.dark ? "#454343" : "#ececec"
    readonly property color tabBarFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color tabPillFill: root.dark ? "#242222" : "#ffffff"
    readonly property color tabText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color sqlFill: root.dark ? "#171717" : "#ffffff"
    readonly property color sqlBorder: root.dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color cbOnFill: root.dark ? "#434141" : "#dbdbdb"
    readonly property color cbOffFill: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e2e1e1" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 11; y: 10; width: 318
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        text: "Enter the SQL to be inserted at the beginning of the output, per each row of output, and at the end of the output."
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    // NSTabView box
    Rectangle {
        x: 11; y: 55; width: 318; height: 97; radius: 6
        color: root.boxFill
        border.width: 0.5
        border.color: root.boxBorder

        // Multiline SQL field
        Rectangle {
            x: 12; y: 22; width: 294; height: 63; radius: 6
            color: root.sqlFill
            border.width: 1
            border.color: root.sqlBorder

            TextEdit {
                x: 6; y: 5; width: 282; height: 53
                text: root.sqlText
                color: root.primaryText
                font.family: Theme.uiFont
                font.pixelSize: 11
                wrapMode: TextEdit.Wrap
                onTextChanged: root.sqlText = text
            }
        }
    }

    // Overlapping 3-tab segmented control
    Rectangle {
        x: 81.5; y: 45.5; width: 177.5; height: 20; radius: 5
        color: root.tabBarFill

        Rectangle {
            x: root.activeTab === 0 ? 1.5 : (root.activeTab === 1 ? 59.5 : 124.5)
            y: 2
            width: root.activeTab === 0 ? 55 : (root.activeTab === 1 ? 62 : 51.5)
            height: 16
            radius: 3.5
            color: root.tabPillFill
        }

        Row {
            anchors.fill: parent
            Item {
                width: 58; height: 20
                Text {
                    anchors.centerIn: parent
                    text: root.matchNib ? "" : "Before"
                    color: root.tabText
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    renderType: Text.NativeRendering
                }
                MouseArea { anchors.fill: parent; onClicked: root.activeTab = 0 }
            }
            Item {
                width: 65; height: 20
                Text {
                    anchors.centerIn: parent
                    text: "Per Row"
                    color: root.tabText
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    renderType: Text.NativeRendering
                }
                MouseArea { anchors.fill: parent; onClicked: root.activeTab = 1 }
            }
            Item {
                width: 54.5; height: 20
                Text {
                    anchors.centerIn: parent
                    text: "After"
                    color: root.tabText
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    renderType: Text.NativeRendering
                }
                MouseArea { anchors.fill: parent; onClicked: root.activeTab = 2 }
            }
        }
    }

    // Small checkbox: First Row is Header
    Item {
        x: 24; y: 159; width: 130; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.firstRowIsHeader ? root.cbOnFill : root.cbOffFill
            Canvas {
                anchors.fill: parent
                visible: root.firstRowIsHeader
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.8, 7.3); ctx.lineTo(6.1, 9.7); ctx.lineTo(10.3, 4.4)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "First Row is Header"
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.firstRowIsHeader = !root.firstRowIsHeader }
    }
}
