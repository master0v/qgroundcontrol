import QtQuick
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls

ColumnLayout {
    property var    instrumentValueData:            null
    property bool   settingsUnlocked:               false
    property real   contentWidth:                   valueRow.implicitWidth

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

    property color  _valueColor:                    instrumentValueData.isValidColor(instrumentValueData.currentColor) ? instrumentValueData.currentColor : qgcPal.textPrimary
    property var    _parts:                         valueParts()

    /// The number and its unit are separate, and the number has a fixed width, so the unit stays in place.
    /// number2 and unit2 are a second value in the same place, sample is the widest number to expect.
    function valueParts() {
        const parts = { number: qsTr("–"), unit: "", number2: "", unit2: "", number3: "", sample: "0000.0", unitSample: "" }
        const fact = instrumentValueData.fact
        if (!fact) {
            return parts
        }
        const factName = instrumentValueData.factName
        const known = !isNaN(fact.rawValue)
        parts.number = fact.enumOrValueString
        parts.unit = instrumentValueData.showUnits ? fact.units : ""
        if (factName === "ClimbRate" && known) {
            // Vario in feet per minute and m/s, whatever the speed unit is
            parts.number = (Math.round(fact.rawValue * 19.685) * 10).toFixed(0)
            parts.unit = instrumentValueData.showUnits ? "fpm" : ""
            parts.unitSample = "fpm"
            parts.number2 = (Math.round(fact.rawValue * 10) / 10 + 0).toFixed(1)
            parts.unit2 = "m/s"
        } else if (factName.startsWith("Altitude") && fact.units === "ft" && known) {
            // Heights shown in feet get meters next to them: plans, fence and laser are in meters
            parts.number2 = fact.rawValue.toFixed(1)
            parts.unit2 = "m"
            parts.unitSample = "fpm" // under the second value of the vario
        } else if (factName === "AirSpeed" && fact.units !== "m/s" && known) {
            parts.number2 = fact.rawValue.toFixed(1)
            parts.unit2 = "m/s"
            parts.unitSample = "fpm"
        } else if (factName.startsWith("Flight") && fact.units === "min") {
            parts.sample = "000"
        } else if (instrumentValueData.factGroupName === "Wind" && factName === "Speed") {
            // Wind speed also in m/s, then the direction the wind comes from
            if (fact.units !== "m/s" && known) {
                parts.number2 = fact.rawValue.toFixed(1)
                parts.unit2 = "m/s"
            }
            const vehicle = QGroundControl.multiVehicleManager.activeVehicle
            if (vehicle && !isNaN(vehicle.wind.direction.rawValue)) {
                if (parts.unit2) {
                    parts.unit2 += qsTr("  from")
                } else {
                    parts.unit += qsTr("  from")
                }
                parts.number3 = Math.round(vehicle.wind.direction.rawValue) % 360 + "°"
            }
        }
        return parts
    }

    component ValueLabel: QGCLabel {
        font.pointSize: _fontSize
        color:          _valueColor
    }

    /// Units are as small as the labels, on the same line as the number
    component UnitLabel: ValueLabel {
        anchors.baseline:   numberLabel.baseline
        font.pointSize:     ScreenTools.smallFontPointSize
    }

    TextMetrics {
        id:             numberMetrics
        font:           numberLabel.font
        text:           _parts.sample
    }

    TextMetrics {
        id:             number2Metrics
        font:           numberLabel.font
        text:           "000.0"
    }

    TextMetrics {
        id:             number3Metrics
        font:           numberLabel.font
        text:           "000°"
    }

    TextMetrics {
        id:             unitMetrics
        font:           unitLabel.font
        text:           _parts.unitSample
    }

    Row {
        id:                 valueRow
        Layout.alignment:   Qt.AlignVCenter | Qt.AlignLeft
        spacing:            ScreenTools.defaultFontPixelWidth / 2

        ValueLabel {
            id:                     numberLabel
            width:                  _parts.unit === "" ? implicitWidth : Math.max(implicitWidth, Math.ceil(numberMetrics.advanceWidth))
            horizontalAlignment:    _parts.unit === "" ? Text.AlignLeft : Text.AlignRight
            text:                   _parts.number
        }

        UnitLabel {
            id:                     unitLabel
            visible:                text !== ""
            width:                  Math.max(implicitWidth, Math.ceil(unitMetrics.advanceWidth))
            text:                   _parts.unit
        }

        ValueLabel {
            visible:                text !== ""
            width:                  Math.max(implicitWidth, Math.ceil(number2Metrics.advanceWidth))
            horizontalAlignment:    Text.AlignRight
            text:                   _parts.number2
        }

        UnitLabel {
            visible:                text !== ""
            text:                   _parts.unit2
        }

        ValueLabel {
            visible:                text !== ""
            width:                  Math.max(implicitWidth, Math.ceil(number3Metrics.advanceWidth))
            horizontalAlignment:    Text.AlignRight
            text:                   _parts.number3
        }
    }
}
