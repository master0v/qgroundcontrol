import QtQuick
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls

ColumnLayout {
    property var    instrumentValueData:            null
    property bool   settingsUnlocked:               false
    property alias  contentWidth:                   label.contentWidth

    property var    _rgFontSizes:                   [ ScreenTools.defaultFontPointSize, ScreenTools.smallFontPointSize, ScreenTools.mediumFontPointSize, ScreenTools.largeFontPointSize ]
    property var    _rgFontSizeRatios:              [ 1, ScreenTools.smallFontPointRatio, ScreenTools.mediumFontPointRatio, ScreenTools.largeFontPointRatio ]
    property real   _doubleDescent:                 ScreenTools.defaultFontDescent * 2
    property real   _tightDefaultFontHeight:        ScreenTools.defaultFontPixelHeight - _doubleDescent
    property var    _rgFontSizeTightHeights:        [ _tightDefaultFontHeight * _rgFontSizeRatios[0] + 2, _tightDefaultFontHeight * _rgFontSizeRatios[1] + 2, _tightDefaultFontHeight * _rgFontSizeRatios[2] + 2, _tightDefaultFontHeight * _rgFontSizeRatios[3] + 2 ]
    property real   _tightHeight:                   _rgFontSizeTightHeights[instrumentValueData.factValueGrid.fontSize]
    property real   _fontSize:                      _rgFontSizes[instrumentValueData.factValueGrid.fontSize]
    property real   _horizontalLabelSpacing:        ScreenTools.defaultFontPixelWidth
    property real   _width:                         0
    property real   _height:                        0

    QGCLabel {
        id:                 label
        Layout.alignment:   Qt.AlignVCenter | Qt.AlignLeft
        font.pointSize:     _fontSize
        color:              instrumentValueData.isValidColor(instrumentValueData.currentColor) ? instrumentValueData.currentColor : qgcPal.textPrimary
        text:               valueText()

        function valueText() {
            if (instrumentValueData.fact) {
                // Vario in feet per minute, whatever the speed unit is
                if (instrumentValueData.factName === "ClimbRate" && !isNaN(instrumentValueData.fact.rawValue)) {
                    return (Math.round(instrumentValueData.fact.rawValue * 19.685) * 10).toFixed(0) + (instrumentValueData.showUnits ? " ft/min" : "")
                }
                let value = instrumentValueData.fact.enumOrValueString + (instrumentValueData.showUnits ? " " + instrumentValueData.fact.units : "")
                // Heights shown in feet get meters next to them: plans, fence and laser are in meters
                if (instrumentValueData.factName.startsWith("Altitude") && instrumentValueData.fact.units === "ft" && !isNaN(instrumentValueData.fact.rawValue)) {
                    value += "  " + instrumentValueData.fact.rawValue.toFixed(1) + " m"
                }
                // Wind speed gets the direction the wind comes from
                if (instrumentValueData.factGroupName === "Wind" && instrumentValueData.factName === "Speed") {
                    const vehicle = QGroundControl.multiVehicleManager.activeVehicle
                    if (vehicle && !isNaN(vehicle.wind.direction.rawValue)) {
                        value += qsTr("  from %1°").arg(Math.round(vehicle.wind.direction.rawValue) % 360)
                    }
                }
                return value
            } else {
                return qsTr("–")
            }
        }
    }
}
