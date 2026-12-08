import QtQuick 2.8
import QtQuick.Window 2.0
import QtGraphicalEffects 1.0
import "../js/qml-utils.mjs" as QmlUtils
import "../js/styling.mjs" as Styling

PathView {
  id: panelsList
  height: panelHeight + vpx(Styling.panelReflectionSize)
  highlightMoveDuration: 400
  // Only as many panels as fit on screen (plus one off-screen, at least
  // 8), not one per game: a 500-game system built 500 layered panels.
  pathItemCount: Math.min(model.count, Math.max(visibleSlotCount(), 8))
  cacheItemCount: 2
  movementDirection: PathView.Positive

  property var lastChild: children[children.length - 1]
  property int previousIndex: 0
  // Width / height of the panels; 0 keeps the layout's own width
  property real panelAspect: 0
  property real panelWidth: panelAspect > 0
    ? Math.round(panelHeight * panelAspect)
    : vpx(Styling.panelStyles[contentType].width)
  property real panelHeight: vpx(Styling.panelStyles[contentType].height)
  property var panelContent
  property var indexPersistenceKey
  property var contentType

  function nextItem() {
    if (currentIndex < model.count - 1) incrementCurrentIndex();
  }

  function previousItem() {
    if (currentIndex > 0) decrementCurrentIndex();
  }

  function navigateForwardQuickly() {
    for(let i = 0; i < 5; i++) {
      nextItem();
    }
  }

  function navigateBackwardsQuickly() {
    for(let i = 0; i < 5; i++) {
      previousItem();
    }
  }

  onModelChanged: {
    if (model.count > 1) {
      panelUnfoldSound.play();
    }
  }

  onCurrentItemChanged: {
    if (currentIndex !== previousIndex) {
      if (currentIndex > previousIndex) panelRightSound.play();
      if (currentIndex < previousIndex) panelLeftSound.play();

      api.memory.set(indexPersistenceKey, currentIndex);
    }

    previousIndex = currentIndex;
  }

  onPathChanged: {
    delay(() => {
      currentIndex = api.memory.get(indexPersistenceKey);
    }, 80 * (pathItemCount > 14 ? 14 : pathItemCount));
  }

  // Same slot positions as generatePath(); returns the slot count that
  // ends with a slot fully past the right edge, so panels enter unseen.
  function visibleSlotCount() {
    const panelStyle = Styling.panelStyles[contentType];
    const visibleWidth = width > 0 ? width : root.width;
    const offsetScale = panelWidth / vpx(panelStyle.width, false);
    let x = panelWidth / 2;
    let previousScale = 1;

    for (let screenIndex = 1; screenIndex < 64; screenIndex++) {
      x = x + panelWidth * previousScale + vpx(panelStyle.getXOffset(screenIndex), false) * offsetScale;
      previousScale = panelStyle.getScale(screenIndex);

      if (x - panelWidth / 2 > visibleWidth) return screenIndex + 1;
    }

    return 64;
  }

  function generatePath() {
    const startingItemX = panelWidth / 2;
    const panelStyle = Styling.panelStyles[contentType];
    const getScale = panelStyle.getScale;
    // The overlaps were set for the layout's own width: keep them in
    // proportion when the panels are wider or narrower (panelAspect)
    const offsetScale = panelWidth / vpx(panelStyle.width, false);
    const getXOffset = screenIndex => vpx(panelStyle.getXOffset(screenIndex), false) * offsetScale;
    const getYOffset = screenIndex => vpx(panelStyle.getYOffset(screenIndex), false);
    const getX = (screenIndex, previousParameters) => {
      if (screenIndex === 0) return startingItemX;

      const previousWidth = panelWidth * previousParameters.scale;
      const previousX = previousParameters.x;
      const previousRight = previousX + previousWidth;
      const xOffset = getXOffset(screenIndex)

      return previousRight + xOffset;
    }

    const itemsCount = panelsList.pathItemCount
    const path = new QmlUtils.Path({ startX: 0, startY: 0 }, root);
    const buildPathSegment = (parameters, previousParameters = parameters) => {
      const { x, scale, yOffset, screenIndex } = parameters;
      const segment = [
        new QmlUtils.PathAttribute({ name: "itemScale", value: scale }, root),
        new QmlUtils.PathAttribute({ name: "itemOffsetY", value: yOffset }, root),
        new QmlUtils.PathAttribute({ name: "previousItemScale", value: previousParameters.scale }, root),
        new QmlUtils.PathAttribute({ name: "itemX", value: x }, root),
        new QmlUtils.PathAttribute({ name: "previousItemX", value: previousParameters.x }, root),
        new QmlUtils.PathAttribute({ name: "screenIndex", value: screenIndex }, root)
      ];

      return segment;
    }

    path.pathElements = [...Array(itemsCount + 1).keys()]
      .reduce((acc, screenIndex) => {
        const x = getX(screenIndex, acc[screenIndex-1]);

        return [
          ...acc,
          {
            x,
            y: 0,
            scale: getScale(screenIndex),
            yOffset: getYOffset(screenIndex),
            screenIndex,
            percent: 1 / itemsCount * screenIndex
          }
        ]
      }, [])
      .reduce(
        (acc, currentSegmentParameters, index, allParameters) => {
          const previousIndex = index - 1;
          const previousSegmentParameters = allParameters[previousIndex];

          return [
            ...acc,
            new QmlUtils.PathLine({ x: currentSegmentParameters.x, y: currentSegmentParameters.y }, root),
            ...buildPathSegment(currentSegmentParameters, previousSegmentParameters),
            new QmlUtils.PathPercent({ value: currentSegmentParameters.percent }, root),
          ]
        },
        buildPathSegment({ x: 0, scale: 1, yOffset: 0, screenIndex: 0 }),
      );

    return path;
  }

  Item {
    id: mask
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    height: root.height
    visible: false

    Rectangle {
      id: maskContent
      anchors.left: parent.left
      anchors.top: parent.top
      anchors.bottom: parent.bottom
      width: lastChild.x + lastChild.width * lastChild.scale
      color: "#FFFFFFFF"
    }
  }

  layer.enabled: true
  layer.effect: OpacityMask {
    maskSource: mask
  }

  path: generatePath();
}
