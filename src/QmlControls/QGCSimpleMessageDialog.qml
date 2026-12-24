import QtQuick
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls

QGCPopupDialog {
    id: root

    property alias  text:           label.text
    property var    acceptFunction: null        // Mainly used by MainRootWindow.showMessage to specify accept function in call
    property var    closeFunction:  null
    property int    autoAcceptSeconds: 0        ///< Accept by itself after this many seconds without a choice, 0 to wait forever

    property int    _secondsLeft: autoAcceptSeconds

    Timer {
        interval:   1000
        repeat:     true
        running:    root.visible && root.autoAcceptSeconds > 0
        onTriggered: {
            if (--root._secondsLeft <= 0) {
                stop()
                root._accept()
            }
        }
    }

    onAccepted: {
        if (acceptFunction) {
            acceptFunction()
        }
    }

    onClosed: {
        if (closeFunction) {
            closeFunction()
        }
    }

    ColumnLayout {
        QGCLabel {
            id:                     label
            Layout.preferredWidth:  Math.max(mainWindow.width / (ScreenTools.isMobile ? 2 : 3), headerMinWidth)
            wrapMode:               Text.WordWrap
            linkColor:              color
            onLinkActivated:        (link) => Qt.openUrlExternally(link)
        }

        QGCLabel {
            text:       qsTr("Closing in %1 s").arg(root._secondsLeft)
            visible:    root.autoAcceptSeconds > 0
        }
    }
}
