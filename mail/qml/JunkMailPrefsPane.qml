import QtQuick
import Ambrosia

// Mail Settings ▸ Junk Mail & Blocked tabbed pane, pixel-matched to macOS 27.3
// Mail's PreferencesWindow.storyboardc BlockedPreferences (500×500 pt).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 500
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

    property int activeTab: 0 // 0 = Junk Mail, 1 = Blocked
    property bool enableJunkFiltering: true
    property bool controlsEnabled: false // matches nib default (disabled until active)
    property int arrivalAction: 0 // 0 = leave in Inbox, 1 = move to Junk, 2 = custom
    property bool exemptContacts: true
    property bool exemptPreviousRecipients: true
    property bool exemptFullName: true
    property bool trustHeaders: false
    property bool filterBeforeRules: true
    property bool showSegmentedControl: true

    signal resetClicked()
    signal advancedClicked()
    signal helpClicked()

    readonly property color tabFill: Theme.dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color tabBorderOuter: Theme.dark ? "#4e4d4d" : "#f0f0f0"
    readonly property color tabBorderInner: Theme.dark ? "#3d3b3b" : "#f6f6f6"
    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color checkInk: Theme.dark ? "#e5e5e5" : "#303030"
    readonly property color disInk: Theme.dark ? "#6f6e6e" : "#b0b0b0"
    readonly property color enCheckFill: Theme.dark ? "#1a82ff" : "#0075f4"
    readonly property color enUncheckFill: Theme.dark ? "#403f3f" : "#ebebeb"
    readonly property color disCheckedFill: Theme.dark ? "#424141" : "#eaeaea"
    readonly property color disUncheckFill: Theme.dark ? "#3d3b3b" : "#eeeeee"
    readonly property color disRadioDot: Theme.dark ? "#787777" : "#b8b8b8"
    readonly property color disCheckMark: Theme.dark ? "#787777" : "#b8b8b8"
    readonly property color disBtnFill: Theme.dark ? "#373737" : "#f1f1f1"
    readonly property color enBtnFill: Theme.dark ? "#444242" : "#e9e9e9"
    readonly property color enBtnInk: Theme.dark ? "#e5e5e5" : "#303030"

    component JunkCheckbox: Item {
        property bool checked: false
        property bool enabledControl: true
        property string label: ""
        signal clicked()
        height: 16; width: 340

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 5
            color: parent.enabledControl
                ? (parent.checked ? root.enCheckFill : root.enUncheckFill)
                : (parent.checked ? root.disCheckedFill : root.disUncheckFill)

            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color strokeInk: parent.parent.enabledControl ? "#ffffff" : root.disCheckMark
                onStrokeInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.strokeStyle = strokeInk;
                    ctx.lineWidth = 2.0;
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
            x: 22.5; y: 0; height: 16
            text: parent.label
            color: parent.enabledControl ? root.checkInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            enabled: parent.enabledControl
            cursorShape: parent.enabledControl ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: parent.clicked()
        }
    }

    component JunkRadio: Item {
        property bool selected: false
        property bool enabledControl: true
        property string label: ""
        signal clicked()
        height: 16; width: 380

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: parent.enabledControl
                ? (parent.selected ? root.enCheckFill : root.enUncheckFill)
                : (parent.selected ? root.disCheckedFill : root.disUncheckFill)

            Rectangle {
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                visible: parent.parent.selected
                color: parent.parent.enabledControl ? "#ffffff" : root.disRadioDot
            }
        }

        Text {
            x: 22.5; y: 0; height: 16
            text: parent.label
            color: parent.enabledControl ? root.checkInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            enabled: parent.enabledControl
            cursorShape: parent.enabledControl ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: parent.clicked()
        }
    }

    // Tab box (x=0, y=114, w=500, h=386, r=5, double 0.5pt rim)
    Rectangle {
        x: 0; y: 114; width: root.width; height: root.height - 114; radius: 5
        color: root.tabBorderOuter
        Rectangle {
            anchors.fill: parent; anchors.margins: 0.5; radius: 4.5
            color: root.tabBorderInner
            Rectangle {
                anchors.fill: parent; anchors.margins: 0.5; radius: 4
                color: root.tabFill
            }
        }
    }

    // Segmented tab switcher centered across top rim (x=152.5, y=104.5, w=195.5, h=20, r=5)
    Rectangle {
        x: 152.5; y: 104.5; width: 195.5; height: 20; radius: 5
        visible: root.showSegmentedControl
        color: Theme.dark ? "#303030" : "#e3e3e3"

        Row {
            anchors.fill: parent
            Repeater {
                model: ["Junk Mail", "Blocked"]
                delegate: Rectangle {
                    required property string modelData
                    required property int index
                    width: parent.width / 2; height: parent.height; radius: 5
                    color: root.activeTab === index
                        ? (Theme.dark ? "#545454" : "#ffffff")
                        : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: modelData
                        color: root.activeTab === index
                            ? (Theme.dark ? "#ffffff" : "#1d1d1d")
                            : (Theme.dark ? "#c8c8c8" : "#444444")
                        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activeTab = index
                    }
                }
            }
        }
    }

    // Junk Mail tab content
    Item {
        anchors.fill: parent
        visible: root.activeTab === 0

        JunkCheckbox {
            x: 43; y: 147; width: 200
            checked: root.enableJunkFiltering
            enabledControl: true
            label: "Enable junk mail filtering"
            onClicked: root.enableJunkFiltering = !root.enableJunkFiltering
        }

        Text {
            x: 43; y: 183; height: 16
            text: "When junk mail arrives:"
            color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        JunkRadio {
            x: 55; y: 207
            selected: root.arrivalAction === 0
            enabledControl: root.controlsEnabled
            label: "Mark as junk mail, but leave it in my Inbox"
            onClicked: root.arrivalAction = 0
        }
        JunkRadio {
            x: 55; y: 229
            selected: root.arrivalAction === 1
            enabledControl: root.controlsEnabled
            label: "Move it to the Junk mailbox"
            onClicked: root.arrivalAction = 1
        }
        JunkRadio {
            x: 55; y: 251
            selected: root.arrivalAction === 2
            enabledControl: root.controlsEnabled
            label: "Perform custom actions (Click Advanced to configure)"
            onClicked: root.arrivalAction = 2
        }

        Text {
            x: 43; y: 287; height: 16
            text: "The following types of messages are exempt from junk mail filtering:"
            color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        JunkCheckbox {
            x: 55; y: 311
            checked: root.exemptContacts
            enabledControl: root.controlsEnabled
            label: "Sender of message is in my Contacts"
            onClicked: root.exemptContacts = !root.exemptContacts
        }
        JunkCheckbox {
            x: 55; y: 333
            checked: root.exemptPreviousRecipients
            enabledControl: root.controlsEnabled
            label: "Sender of message is in my Previous Recipients"
            onClicked: root.exemptPreviousRecipients = !root.exemptPreviousRecipients
        }
        JunkCheckbox {
            x: 55; y: 355
            checked: root.exemptFullName
            enabledControl: root.controlsEnabled
            label: "Message is addressed using my full name"
            onClicked: root.exemptFullName = !root.exemptFullName
        }

        JunkCheckbox {
            x: 43; y: 391
            checked: root.trustHeaders
            enabledControl: root.controlsEnabled
            label: "Trust junk mail headers in messages"
            onClicked: root.trustHeaders = !root.trustHeaders
        }
        JunkCheckbox {
            x: 43; y: 417
            checked: root.filterBeforeRules
            enabledControl: root.controlsEnabled
            label: "Filter junk mail before applying my rules"
            onClicked: root.filterBeforeRules = !root.filterBeforeRules
        }

        // Reset… button (x=43, y=453, w=69, h=24, r=6)
        Rectangle {
            x: 43; y: 453; width: 69; height: 24; radius: 6
            color: root.controlsEnabled ? root.enBtnFill : root.disBtnFill
            Text {
                anchors.centerIn: parent
                text: "Reset…"
                color: root.controlsEnabled ? root.enBtnInk : root.disInk
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
            }
            MouseArea { anchors.fill: parent; enabled: root.controlsEnabled; onClicked: root.resetClicked() }
        }

        // Advanced… button (x=124, y=453, w=94.5, h=24, r=6)
        Rectangle {
            x: 124; y: 453; width: 94.5; height: 24; radius: 6
            color: root.controlsEnabled ? root.enBtnFill : root.disBtnFill
            Text {
                anchors.centerIn: parent
                text: "Advanced…"
                color: root.controlsEnabled ? root.enBtnInk : root.disInk
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
            }
            MouseArea { anchors.fill: parent; enabled: root.controlsEnabled; onClicked: root.advancedClicked() }
        }

        // Help (?) circle button (x=457, y=457, 24×24, r=12)
        Rectangle {
            x: 457; y: 457; width: 24; height: 24; radius: 12
            color: root.enBtnFill
            Text {
                anchors.centerIn: parent
                text: "?"
                color: root.enBtnInk
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
        }
    }
}
