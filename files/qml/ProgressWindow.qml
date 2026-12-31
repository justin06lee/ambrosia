import QtQuick
import QtQuick.Window
import Ambrosia
import Files

// Finder's progress window: a row for each copy or move that has run for
// over a second (FileOps.jobs), with what it is doing, a bar, how much is
// done and about how long is left, and a button that stops it. It comes
// when the first row does and closes with the last.
Window {
    id: win

    // The window the copy was started in, if one had the keyboard: this
    // one stays in front of it and gives it the keyboard back.
    property Window owner: null
    property bool handedBack: false
    transientParent: owner
    readonly property bool looksActive: active
    readonly property Appearance appearance: Appearance {}

    width: Finder.progressWidth
    height: Finder.progressTitleBar + Math.max(1, FileOps.jobs.count) * Finder.progressRow
    visible: true
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: FileOps.jobs.title

    onActiveChanged: {
        if (active && owner && !handedBack) {
            handedBack = true;
            owner.requestActivate();
        }
    }
    Connections {
        target: FileOps.jobs
        function onCountChanged() {
            if (FileOps.jobs.count === 0)
                win.close();
        }
    }
    // It stays while anything runs: a row's button stops that one.
    onClosing: (close) => close.accepted = FileOps.jobs.count === 0

    onVisibleChanged: if (visible) App.decorate(win, Finder.infoRadius)
    Component.onCompleted: if (visible) App.decorate(win, Finder.infoRadius)

    ProgressView {
        anchors.fill: parent
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        window: win
        jobsModel: FileOps.jobs
        onStop: (idx) => FileOps.jobs.stop(idx)
    }
}
