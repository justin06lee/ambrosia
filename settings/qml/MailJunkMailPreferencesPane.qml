import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int currentTab: 0
    property bool enableJunkFiltering: true
    property int junkAction: 0
    property bool exemptContacts: true
    property bool exemptPreviousRecipients: true
    property bool exemptFullName: true
    property bool trustHeaders: true
    property bool filterBeforeRules: false

    signal resetClicked()
    signal advancedClicked()
    signal helpClicked()

    implicitWidth: 518
    implicitHeight: 435
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color boxFill: root.dark ? "#2b2929" : "#f7f7f7"
    readonly property color boxBorder: root.dark ? "#454343" : "#ececec"
    readonly property color tabBarFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color tabActiveFill: root.dark ? "#323030" : "#ededed"
    readonly property color tabActiveInk: root.dark ? "#c2c1c1" : "#3a3a3a"
    readonly property color tabInactiveInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color cbOnFill: root.dark ? "#484646" : "#d5d5d5"
    readonly property color cbOffFill: root.dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color checkInk: root.dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: root.dark ? "#3b3939" : "#e4e4e4"
    readonly property color btnPressed: root.dark ? "#4c4a4a" : "#d4d4d4"
    readonly property color textPrimary: root.dark ? "#e3e3e3" : "#242424"
    readonly property color headingInk: root.dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Rectangle {
        x: 20
        y: 29
        width: root.width - 40
        height: 386
        radius: 6
        color: root.boxFill
        border.width: 0.5
        border.color: root.boxBorder
    }

    // Tab switcher: Junk Mail Behaviors | Blocked
    Rectangle {
        x: 161.5
        y: 19.5
        width: 195.5
        height: 20
        radius: 5
        color: root.tabBarFill

        Rectangle {
            x: root.currentTab === 0 ? 2 : 126.5
            y: 2
            width: root.currentTab === 0 ? 124.5 : 67
            height: 16
            radius: 4
            color: root.tabActiveFill
        }

        Item {
            x: 2
            y: 0
            width: 124.5
            height: 20
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -0.5
                text: "Junk Mail Behaviors"
                color: root.currentTab === 0 ? root.tabActiveInk : root.tabInactiveInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.currentTab = 0
            }
        }

        Item {
            x: 126.5
            y: 0
            width: 67
            height: 20
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -0.5
                text: "Blocked"
                color: root.currentTab === 1 ? root.tabActiveInk : root.tabInactiveInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.currentTab = 1
            }
        }
    }

    component JunkCheckBox: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        width: 360
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: checked ? root.cbOnFill : root.cbOffFill

            Canvas {
                anchors.fill: parent
                visible: checked
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.75;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.3);
                    ctx.lineTo(6.7, 11.2);
                    ctx.lineTo(12.0, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22
            y: -0.5
            text: label
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: toggled()
        }
    }

    component JunkRadio: Item {
        property bool selected: false
        property string label: ""
        signal picked()
        width: 360
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: selected ? root.cbOnFill : root.cbOffFill

            Rectangle {
                visible: selected
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.checkInk
            }
        }

        Text {
            x: 22
            y: -0.5
            text: label
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: picked()
        }
    }

    JunkCheckBox {
        x: 63
        y: 62
        checked: root.enableJunkFiltering
        label: "Enable junk mail filtering"
        onToggled: root.enableJunkFiltering = !root.enableJunkFiltering
    }

    Text {
        x: 63
        y: 98
        text: "When junk mail arrives:"
        color: root.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
    }

    JunkRadio {
        x: 75
        y: 122
        selected: root.junkAction === 0
        label: "Mark as junk mail, but leave it in my Inbox"
        onPicked: root.junkAction = 0
    }

    JunkRadio {
        x: 75
        y: 144
        selected: root.junkAction === 1
        label: "Move it to the Junk mailbox"
        onPicked: root.junkAction = 1
    }

    JunkRadio {
        x: 75
        y: 166
        selected: root.junkAction === 2
        label: "Perform custom actions (Click Advanced to configure)"
        onPicked: root.junkAction = 2
    }

    Text {
        x: 63
        y: 202
        text: "The following types of messages are exempt from junk mail filtering:"
        color: root.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
    }

    JunkCheckBox {
        x: 75
        y: 226
        checked: root.exemptContacts
        label: "Sender of message is in my Contacts"
        onToggled: root.exemptContacts = !root.exemptContacts
    }

    JunkCheckBox {
        x: 75
        y: 248
        checked: root.exemptPreviousRecipients
        label: "Sender of message is in my Previous Recipients"
        onToggled: root.exemptPreviousRecipients = !root.exemptPreviousRecipients
    }

    JunkCheckBox {
        x: 75
        y: 270
        checked: root.exemptFullName
        label: "Message is addressed using my full name"
        onToggled: root.exemptFullName = !root.exemptFullName
    }

    JunkCheckBox {
        x: 63
        y: 306
        checked: root.trustHeaders
        label: "Trust junk mail headers in messages"
        onToggled: root.trustHeaders = !root.trustHeaders
    }

    JunkCheckBox {
        x: 63
        y: 332
        checked: root.filterBeforeRules
        label: "Filter junk mail before applying my rules"
        onToggled: root.filterBeforeRules = !root.filterBeforeRules
    }

    Rectangle {
        x: 63
        y: 368
        width: 69
        height: 24
        radius: 6
        color: rstArea.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -0.5
            text: "Reset…"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: rstArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetClicked()
        }
    }

    Rectangle {
        x: 144
        y: 368
        width: 94.5
        height: 24
        radius: 6
        color: advArea.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -0.5
            text: "Advanced…"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: advArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.advancedClicked()
        }
    }

    Rectangle {
        x: 455
        y: 372
        width: 24
        height: 24
        radius: 12
        color: hlpArea.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -0.5
            text: "?"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
        }

        MouseArea {
            id: hlpArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }
}
