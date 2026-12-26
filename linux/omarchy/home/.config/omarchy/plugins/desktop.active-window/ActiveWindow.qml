import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "desktop.active-window"

  readonly property var toplevel: ToplevelManager.activeToplevel
  readonly property string appId: toplevel ? (toplevel.appId || "") : ""
  readonly property var desktopEntry: appId ? DesktopEntries.heuristicLookup(appId) : null
  readonly property string title: desktopEntry ? desktopEntry.name : appId
  readonly property string windowTitle: toplevel ? (toplevel.title || title) : ""
  readonly property int maxLabelWidth: Number(setting("maxWidth", 280))

  // Measure the full title independently of the width allocated by the bar.
  readonly property bool hasLabel: title !== "" && !vertical
  TextMetrics {
    id: titleMetrics
    font: labelText.font
    text: root.title
  }

  visible: hasLabel
  implicitWidth: hasLabel ? Math.min(maxLabelWidth, Math.ceil(titleMetrics.advanceWidth)) + Style.spacing.controlPaddingX * 2 : 0
  implicitHeight: barSize

  Behavior on implicitWidth {
    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
  }

  Item {
    anchors.fill: parent
    anchors.leftMargin: Style.space(8)
    anchors.rightMargin: Style.space(8)
    clip: true

    Text {
      id: labelText
      textFormat: Text.PlainText
      anchors.verticalCenter: parent.verticalCenter
      anchors.left: parent.left
      width: parent.width
      text: root.title
      color: root.bar ? root.bar.barForeground : Commons.Color.foreground
      font.family: root.bar ? root.bar.fontFamily : Style.font.family
      font.pixelSize: Style.font.body
      elide: Text.ElideRight
      opacity: 0.85
    }
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton
    cursorShape: Qt.PointingHandCursor

    onClicked: function(mouse) {
      if (!root.toplevel) return
      root.toplevel.activate()
    }
    onEntered: if (root.bar) root.bar.showTooltip(root, root.windowTitle)
    onExited: if (root.bar) root.bar.hideTooltip(root)
  }
}
