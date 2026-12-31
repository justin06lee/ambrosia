import QtQuick
import Ambrosia
import Settings

// Not a pane: every control of a page laid out as System Settings' Sound
// lays them out, for side-by-sides with it (--pane controls). Nothing here
// changes the system; the panes that use these controls do.
Page {
    id: page

    property string alert: "sonar"
    property string device: "speakers"
    property real alertVolume: 1
    property real volume: 0.19
    property real balance: 0.5
    property var switches: ({ startup: true, interface: true, feedback: false })
    property string side: "output"

    SectionHeading { first: true; text: qsTr("Sound Effects") }
    Box {
        FormRow {
            label: qsTr("Alert sound")
            PopUpButton {
                items: [{ text: "Boop", value: "boop" }, { text: "Breeze", value: "breeze" }, { text: "Sonar", value: "sonar" }]
                current: page.alert
                onChosen: (value) => page.alert = value
            }
        }
        FormRow {
            label: qsTr("Play sound effects through")
            PopUpButton {
                items: [{ text: qsTr("Selected Sound Output Device"), value: "selected" }, { text: qsTr("Speakers"), value: "speakers" }]
                current: page.device
                onChosen: (value) => page.device = value
            }
        }
        FormRow {
            label: qsTr("Alert volume")
            Slider {
                minGlyph: "volumeLow"
                maxGlyph: "volumeHigh"
                value: page.alertVolume
                onMoved: (value) => page.alertVolume = value
            }
        }
        Repeater {
            model: [["startup", qsTr("Play sound on startup")], ["interface", qsTr("Play user interface sound effects")],
                    ["feedback", qsTr("Play feedback when volume is changed")]]
            FormRow {
                required property var modelData
                label: modelData[1]
                Switch {
                    checked: page.switches[modelData[0]]
                    onToggled: {
                        const next = Object.assign({}, page.switches);
                        next[modelData[0]] = !next[modelData[0]];
                        page.switches = next;
                    }
                }
            }
        }
    }

    SectionHeading { text: qsTr("Output & Input") }
    Box {
        Item {
            width: parent.width
            height: Look.controlRow + 4
            Segmented {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: Look.boxPadding
                items: [{ text: qsTr("Output"), value: "output" }, { text: qsTr("Input"), value: "input" }]
                current: page.side
                onChosen: (value) => page.side = value
            }
        }
    }
    Box {
        FormRow {
            label: qsTr("Output volume")
            Slider {
                minGlyph: "volumeLow"
                maxGlyph: "volumeHigh"
                value: page.volume
                onMoved: (value) => page.volume = value
            }
        }
        FormRow {
            label: qsTr("Balance")
            Slider {
                ticks: 3
                value: page.balance
                onMoved: (value) => page.balance = value
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: Look.help + Look.helpGap - Look.boxGap
        HelpButton {
            anchors.right: parent.right
            y: parent.height - height
        }
    }
}
