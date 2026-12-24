import QtQuick

import QGroundControl
import QGroundControl.Controls

Rectangle {
    id:     root
    width:  size
    height: size
    radius: width / 2
    color:  qgcPal.window
    border.color:   qgcPal.textPrimary
    border.width:   usedByMultipleVehicleList ? 1 : 0
    opacity:        vehicle && usedByMultipleVehicleList && !vehicle.armed ? 0.5 : 1

    property real size:                         _defaultSize
    property var  vehicle:                      null
    property bool usedByMultipleVehicleList:    false

    property real _defaultSize:                 usedByMultipleVehicleList ? ScreenTools.defaultFontPixelHeight * 3 : ScreenTools.defaultFontPixelHeight * 10
    property real _sizeRatio:                   (usedByMultipleVehicleList || ScreenTools.isTinyScreen) ? (size / _defaultSize) * 0.5 : size / _defaultSize
    property int  _fontSize:                    ScreenTools.defaultFontPointSize * _sizeRatio < 8 ? 8 : ScreenTools.defaultFontPointSize * _sizeRatio
    property real _heading:                     vehicle ? vehicle.heading.rawValue : 0
    property real _headingToHome:               vehicle ? vehicle.headingToHome.rawValue : 0
    property real _groundSpeed:                 vehicle ? vehicle.groundSpeed.rawValue : 0
    property real _headingToNextWP:             vehicle ? vehicle.headingToNextWP.rawValue : 0
    property real _courseOverGround:            vehicle ? vehicle.gps.courseOverGround.rawValue : 0
    property real _windSpeed:                   vehicle ? vehicle.wind.speed.rawValue : 0
    property real _windDirection:               vehicle ? vehicle.wind.direction.rawValue : 0
    property var  _flyViewSettings:             QGroundControl.settingsManager.flyViewSettings
    property bool _showAdditionalIndicators:    _flyViewSettings.showAdditionalIndicatorsCompass.value && !usedByMultipleVehicleList
    property bool _lockNoseUpCompass:           _flyViewSettings.lockNoseUpCompass.value && !usedByMultipleVehicleList

    function showCOG(){
        if (_groundSpeed < 0.5) {
            return false
        } else{
            return vehicle && _showAdditionalIndicators
        }
    }

    function showHeadingHome() {
        return vehicle && _showAdditionalIndicators && !isNaN(_headingToHome)
    }

    function showHeadingToNextWP() {
        return vehicle && _showAdditionalIndicators && !isNaN(_headingToNextWP)
    }

    function translateCenterToAngleX(radius, angle) {
        return radius * Math.sin(angle * (Math.PI / 180))
    }

    function translateCenterToAngleY(radius, angle) {
        return -radius * Math.cos(angle * (Math.PI / 180))
    }

    QGCPalette { id: qgcPal; colorGroupEnabled: enabled }

    Item {
        id:             rotationParent
        anchors.fill:   parent
        rotation:           _lockNoseUpCompass ? -_heading : 0

        CompassDial {
            anchors.fill:   parent
            visible:        !usedByMultipleVehicleList
        }

        CompassHeadingIndicator {
            compassSize:    size
            heading:        _heading
            simplified:     usedByMultipleVehicleList
        }

        Image {
            id:                 cogPointer
            source:             "/qmlimages/cOGPointer.svg"
            mipmap:             true
            fillMode:           Image.PreserveAspectFit
            anchors.fill:       parent
            sourceSize.height:  parent.height
            visible:            showCOG()
            rotation:           _courseOverGround
        }

        Image {
            id:                 nextWPPointer
            source:             "/qmlimages/compassDottedLine.svg"
            mipmap:             true
            fillMode:           Image.PreserveAspectFit
            anchors.fill:       parent
            sourceSize.height:  parent.height
            visible:            showHeadingToNextWP()
            rotation:           _headingToNextWP
        }

        // Wind: on the side it comes from, pointing the way the air moves
        Canvas {
            id:             windArrow
            anchors.fill:   parent
            visible:        !!vehicle && !usedByMultipleVehicleList && _windSpeed >= 0.3 && !isNaN(_windDirection)
            rotation:       isNaN(_windDirection) ? 0 : _windDirection

            onWidthChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d")
                const r = width / 2
                const tail = r * 0.02
                const tip = r * 0.36
                const headTop = r * 0.17
                const headHalf = r * 0.13
                const shaftHalf = r * 0.05
                ctx.reset()
                ctx.fillStyle = "#4fc3f7"
                ctx.beginPath()
                ctx.moveTo(r, tip)
                ctx.lineTo(r - headHalf, headTop)
                ctx.lineTo(r - shaftHalf, headTop)
                ctx.lineTo(r - shaftHalf, tail)
                ctx.lineTo(r + shaftHalf, tail)
                ctx.lineTo(r + shaftHalf, headTop)
                ctx.lineTo(r + headHalf, headTop)
                ctx.closePath()
                ctx.fill()
            }
        }

        // Launch location indicator
        Rectangle {
            width:              Math.max(label.contentWidth, label.contentHeight)
            height:             width
            color:              qgcPal.mapIndicator
            radius:             width / 2
            anchors.centerIn:   parent
            visible:            showHeadingHome()

            QGCLabel {
                id:                 label
                text:               qsTr("L")
                font.bold:          true
                color:              qgcPal.textPrimary
                anchors.centerIn:   parent
                rotation:           _lockNoseUpCompass ? _heading : 0
            }

            transform: Translate {
                property double _angle:        _headingToHome
                property real   _labelOffset:  root.width / 2 + ScreenTools.defaultFontPixelHeight / 2

                x: translateCenterToAngleX(_labelOffset, _angle)
                y: translateCenterToAngleY(_labelOffset, _angle)
            }
        }
    }

    QGCLabel {
        anchors.horizontalCenter:   parent.horizontalCenter
        y:                          size * 0.74
        text:                       vehicle && !usedByMultipleVehicleList ? _heading.toFixed(0) + "°" : ""
        horizontalAlignment:        Text.AlignHCenter
    }
}
