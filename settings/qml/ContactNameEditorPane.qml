// macOS 27.3 Contacts Name & Company card header editor (AddressBook / Contacts).
// Pixel-matched against macOS 27.3 NameView.nib (570×155 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 570
    implicitHeight: 155
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool isCompany: true

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryColor: dark ? "#dad9d9" : "#515151"
    readonly property color mutedColor: "#a7a7a7"
    readonly property color checkFill: isCompany ? (dark ? "#434141" : "#dbdbdb") : (dark ? "#393838" : "#e6e6e6")
    readonly property color checkMark: dark ? "#e3e2e2" : "#212121"
    readonly property color checkLabelColor: dark ? "#dedddd" : "#272727"

    onDarkChanged: checkCanvas.requestPaint()
    onIsCompanyChanged: checkCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Name tokens row (y:8, 17pt)
    Text { x: 11; y: 8; text: "Prefix"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 17 }
    Text { x: 79; y: 8; text: "First"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 17 }
    Text { x: 129; y: 8; text: "Middle"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 17 }
    Text { x: 192; y: 8; text: "Last"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 17 }
    Text { x: 239; y: 8; text: "Suffix"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 17 }
    Text { x: 287; y: 8; text: "Complete Name"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 17 }

    // Phonetic name row (y:30, 12pt)
    Text { x: 11; y: 30; text: "Phonetic first name"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 139; y: 30; text: "Phonetic middle name"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 285; y: 30; text: "Phonetic last name"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 401; y: 27; text: "Complete phonetic name"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }

    // Nickname
    Text { x: 11; y: 43; text: "Nickname"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }

    // Job Title - Department
    Text { x: 11; y: 55; text: "Job Title"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 72; y: 55; text: "-"; color: root.mutedColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 88; y: 55; text: "Department"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }

    // Company, Phonetic company, Pronoun
    Text { x: 11; y: 69; text: "Company"; color: root.primaryColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 11; y: 86; text: "Phonetic company"; color: root.mutedColor; font.family: Theme.uiFont; font.pixelSize: 12 }
    Text { x: 11; y: 106; text: "Pronoun"; color: root.mutedColor; font.family: Theme.uiFont; font.pixelSize: 12 }

    // Company checkbox (x:10 y:130 w:14 h:14)
    Rectangle {
        x: 10
        y: 130
        width: 14
        height: 14
        radius: 3.5
        color: root.checkFill

        Canvas {
            id: checkCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                if (!root.isCompany) return
                ctx.strokeStyle = root.checkMark.toString()
                ctx.lineWidth = 1.8
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.4, 7.2)
                ctx.lineTo(6.0, 10.2)
                ctx.lineTo(10.6, 3.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.isCompany = !root.isCompany
        }
    }

    Text {
        x: 28
        y: 130
        text: "Company"
        color: root.checkLabelColor
        font.family: Theme.uiFont
        font.pixelSize: 12

        MouseArea {
            anchors.fill: parent
            onClicked: root.isCompany = !root.isCompany
        }
    }
}
