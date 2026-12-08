import QtQuick 2.8
import QtQuick.Window 2.15

// Frames drawn in the last second and the longest gap between two of
// them. Off by default; theme.qml toggles it and remembers the choice.
// 0 fps means nothing on screen is changing, so nothing is redrawn.
Rectangle {
  id: counter

  property bool shown: false
  property int frames: 0
  property real lastFrameAt: 0
  property real worstGap: 0

  visible: shown
  z: 1000
  anchors.top: parent.top
  anchors.right: parent.right
  anchors.topMargin: vpx(12)
  anchors.rightMargin: vpx(12)
  width: readout.width + vpx(16)
  height: readout.height + vpx(8)
  radius: vpx(4)
  color: "#B0000000"

  Text {
    id: readout
    anchors.centerIn: parent
    color: "#FFF"
    font.pixelSize: vpx(16)
    text: "-- fps"
  }

  Connections {
    target: counter.shown ? counter.Window.window : null
    ignoreUnknownSignals: true
    onFrameSwapped: {
      const now = Date.now();
      if (counter.lastFrameAt > 0) {
        counter.worstGap = Math.max(counter.worstGap, now - counter.lastFrameAt);
      }
      counter.lastFrameAt = now;
      counter.frames++;
    }
  }

  Timer {
    interval: 1000
    repeat: true
    running: counter.shown
    onTriggered: {
      readout.text = `${counter.frames} fps  |  worst ${Math.round(counter.worstGap)} ms`;
      counter.frames = 0;
      counter.worstGap = 0;
    }
  }

  onShownChanged: {
    frames = 0;
    worstGap = 0;
    lastFrameAt = 0;
    readout.text = "-- fps";
  }
}
