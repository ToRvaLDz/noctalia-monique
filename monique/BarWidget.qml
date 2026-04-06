import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Widgets
import qs.Services.UI

Item {
  id: root

  property var pluginApi: null
  property ShellScreen screen
  property string widgetId: ""
  property string section: ""
  property int sectionWidgetIndex: -1
  property int sectionWidgetsCount: 0

  readonly property bool pillDirection: BarService.getPillDirection(root)
  readonly property var mainInstance: pluginApi?.mainInstance

  readonly property string activeColorKey: pluginApi?.pluginSettings?.activeColor
    ?? pluginApi?.manifest?.metadata?.defaultSettings?.activeColor
    ?? "primary"

  readonly property string inactiveColorKey: pluginApi?.pluginSettings?.inactiveColor
    ?? pluginApi?.manifest?.metadata?.defaultSettings?.inactiveColor
    ?? "none"

  readonly property bool hasActiveProfile: (mainInstance?.activeProfile ?? "") !== ""

  readonly property color resolvedIconColor: {
    var key = hasActiveProfile ? activeColorKey : inactiveColorKey
    var resolved = Color.resolveColorKeyOptional(key)
    if (!resolved || resolved === "transparent" || resolved.a === 0)
      return mouseArea.containsMouse ? Color.mOnHover : Color.mOnSurface
    return resolved
  }

  readonly property real contentWidth: {
    if (!(mainInstance?.moniqueInstalled ?? false)) {
      return Style.capsuleHeight
    }
    if (hasActiveProfile) {
      return contentRow.implicitWidth + Style.marginM * 2
    }
    return Style.capsuleHeight
  }
  readonly property real contentHeight: Style.capsuleHeight

  implicitWidth: contentWidth
  implicitHeight: contentHeight

  Rectangle {
    id: visualCapsule
    x: Style.pixelAlignCenter(parent.width, width)
    y: Style.pixelAlignCenter(parent.height, height)
    width: root.contentWidth
    height: root.contentHeight
    color: mouseArea.containsMouse ? Color.mHover : Style.capsuleColor
    radius: Style.radiusL

    RowLayout {
      id: contentRow
      anchors.centerIn: parent
      spacing: Style.marginS

      NIcon {
        icon: "monitor"
        pointSize: Style.fontSizeXXXL
        applyUiScale: false
        color: root.resolvedIconColor
        opacity: (mainInstance?.isRefreshing ?? false) ? 0.5 : 1.0
      }

      NText {
        visible: root.hasActiveProfile
        text: mainInstance?.activeProfile ?? ""
        pointSize: Style.fontSizeXS
        color: root.resolvedIconColor
        Layout.leftMargin: Style.marginXS
        Layout.rightMargin: Style.marginS
      }
    }
  }

  NPopupContextMenu {
    id: contextMenu

    model: {
      var items = []
      var profiles = mainInstance?.profiles ?? []
      for (var i = 0; i < profiles.length; i++) {
        var p = profiles[i]
        items.push({
          "label": p,
          "action": "switch:" + p,
          "icon": (p === (mainInstance?.activeProfile ?? "")) ? "check" : "monitor",
          "enabled": true
        })
      }
      items.push({
        "label": pluginApi?.tr("actions.widget-settings"),
        "action": "widget-settings",
        "icon": "settings"
      })
      return items
    }

    onTriggered: action => {
      contextMenu.close()
      PanelService.closeContextMenu(screen)

      if (action === "widget-settings") {
        BarService.openPluginSettings(screen, pluginApi.manifest)
      } else if (action.startsWith("switch:")) {
        mainInstance?.switchProfile(action.slice(7))
      }
    }
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton

    onClicked: mouse => {
      if (mouse.button === Qt.LeftButton) {
        pluginApi?.openPanel(root.screen, root)
      } else if (mouse.button === Qt.RightButton) {
        PanelService.showContextMenu(contextMenu, root, screen)
      }
    }
  }
}
