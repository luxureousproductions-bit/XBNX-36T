import QtQuick 2.8
import QtQuick.Window 2.0
import QtGraphicalEffects 1.0
import "../js/styling.mjs" as Styling

FocusScope {
  id: panel
  width: parent.panelWidth
  height: parent.panelHeight
  scale: PathView.itemScale
  transformOrigin: Item.Left
  opacity: 0
  z: -x
  anchors.top: parent.top
  property int screenIndex: Math.round(panel.PathView.screenIndex)
  property int itemIndex: index
  default property alias content: wrapper.data
  transform: Translate {
    y: panel.PathView.itemOffsetY

    SequentialAnimation on x  {
      PauseAnimation { duration: 50 * screenIndex }
      NumberAnimation {
        from: -(panel.PathView.itemX - panel.PathView.previousItemX)
        to: 0
        duration: 300
        easing.type: Easing.OutCubic
      }
    }
  }

  SequentialAnimation on opacity  {
    PauseAnimation { duration: 50 * screenIndex }
    NumberAnimation {
      from: 0
      to: 1
      duration: 300
      easing.type: Easing.OutCubic
    }
  }

  SequentialAnimation on scale  {
    PauseAnimation { duration: 50 * screenIndex }
    NumberAnimation {
      from: panel.PathView.previousItemScale
      to: panel.PathView.itemScale
      duration: 300
      easing.type: Easing.OutCubic
    }
  }

  Item {
    id: content
    width: parent.width
    height: parent.height

    Item {
      id: wrapper
      width: parent.width
      height: parent.height
    }

    Rectangle {
      id: mask
      anchors.fill: parent
      radius: vpx(7)
      visible: false
    }

    layer.enabled: true
    layer.effect: OpacityMask {
      maskSource: mask
    }
  }

  // The reflection's fade (20% to 0 over panelReflectionSize) is worked
  // out in the shader, instead of rendering a gradient layer per panel.
  ShaderEffect
  {
    property real fadeLength: vpx(Styling.panelReflectionSize) / Math.max(height, 1)

    property variant source: ShaderEffectSource
    {
      sourceItem: content
      hideSource: false
    }

    width: parent.width
    height: parent.height
    anchors.top: content.bottom
    fragmentShader: `
    varying highp vec2 qt_TexCoord0;
    uniform sampler2D source;
    uniform highp float fadeLength;
    void main(void)
    {
      highp float fade = 0.2 * clamp(1.0 - qt_TexCoord0.t / fadeLength, 0.0, 1.0);
      gl_FragColor = texture2D(source, vec2(qt_TexCoord0.s, 1.0 - qt_TexCoord0.t)) * fade;
    }
    `
  }

  Image {
    anchors.left: content.right
    height: parent.height
    width: height * 0.09
    source: "../assets/images/misc/panel-shadow.png"
  }
}
