// Window switcher with live previews, like macOS Cmd+Tab.
//
// Hyprland drives it through global shortcuts (see hyprland-overrides.lua):
// SUPER + TAB steps forward, SUPER + SHIFT + TAB steps back, and letting go of
// SUPER focuses the selected window. Windows are ordered by when they were last
// focused, so a quick SUPER + TAB tap goes back to the previous window.
// SUPER + ` offers only the focused app's windows, like macOS Cmd+`.
//
// It runs inside the already running Omarchy shell: no extra process, and no
// process started per keypress. Previews are captured only while it is open.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Item {
  id: root

  property var shell: null
  property var manifest: null

  // Window addresses, most recently focused first.
  property var recent: []
  // The windows on offer, fixed when the switcher opens.
  property var windows: []
  property int selectedIndex: 0
  property bool active: false
  // The overlay waits a moment before showing, so a quick tap switches
  // windows without flashing it, as on macOS.
  property bool revealed: false

  readonly property color background: Commons.Color.menu.background
  readonly property color foreground: Commons.Color.menu.text
  readonly property color border: Commons.Color.menu.border
  readonly property color scrim: Commons.Color.menu.scrim
  readonly property color selectedBackground: Commons.Color.menu.selectedBackground
  readonly property color selectedText: Commons.Color.menu.selectedText
  readonly property int cardPadding: Style.spacing.panelPadding
  readonly property int itemSpacing: Style.spacing.md
  readonly property int previewWidth: Style.space(240)
  readonly property int previewHeight: Style.space(150)
  readonly property int iconSize: Style.space(20)

  function remember(toplevel) {
    if (!toplevel || !toplevel.address) return
    var address = String(toplevel.address)
    root.recent = [address].concat(root.recent.filter(function(other) { return other !== address }))
  }

  // Windows on regular workspaces; minimized and scratchpad windows sit on
  // special workspaces and stay out, as they do on macOS. A non-empty appId
  // keeps only that app's windows.
  function switchableWindows(appId) {
    var all = Hyprland.toplevels.values
    var list = []
    for (var i = 0; i < all.length; i++) {
      var toplevel = all[i]
      if (!toplevel.workspace || toplevel.workspace.id < 1 || !toplevel.wayland) continue
      if (appId !== "" && toplevel.wayland.appId !== appId) continue
      list.push(toplevel)
    }
    // Windows focused before the shell started fall back to Hyprland's own
    // focus history, then to its window order.
    function rank(toplevel, index) {
      var position = root.recent.indexOf(String(toplevel.address))
      if (position >= 0) return position
      var ipc = toplevel.lastIpcObject
      var history = ipc && typeof ipc.focusHistoryID === "number" ? ipc.focusHistoryID : 1000
      return 1000 + history * 1000 + index
    }
    var ranked = list.map(function(toplevel, index) { return { toplevel: toplevel, rank: rank(toplevel, index) } })
    ranked.sort(function(a, b) { return a.rank - b.rank })
    return ranked.map(function(entry) { return entry.toplevel })
  }

  // sameApp limits a newly opened switcher to the focused app's windows; it
  // needs at least two of them to switch between.
  function step(delta, sameApp) {
    if (!root.active) {
      var focused = Hyprland.activeToplevel
      var appId = sameApp ? (focused && focused.wayland ? (focused.wayland.appId || "") : "") : ""
      if (sameApp && appId === "") return
      var list = root.switchableWindows(appId)
      if (list.length < (sameApp ? 2 : 1)) return
      root.windows = list
      root.selectedIndex = list.length > 1 ? (delta > 0 ? 1 : list.length - 1) : 0
      root.active = true
      pointerGate.reset()
      revealTimer.restart()
      return
    }
    root.selectedIndex = (root.selectedIndex + delta + root.windows.length) % root.windows.length
    root.revealed = true
  }

  function confirm() {
    if (!root.active) return
    var toplevel = root.windows[root.selectedIndex]
    root.close()
    if (toplevel) root.focusWindow(toplevel)
  }

  function close() {
    revealTimer.stop()
    root.active = false
    root.revealed = false
    root.windows = []
  }

  // Focus by address and raise it, as Omarchy's dock does, so a floating
  // window comes to the front and a window on another workspace is followed.
  function focusWindow(toplevel) {
    var address = String(toplevel.address || "")
    if (!address) {
      toplevel.wayland.activate()
      return
    }
    if (address.indexOf("0x") !== 0) address = "0x" + address
    var target = "window = \"address:" + address + "\""
    var steps = [
      "hl.dsp.focus({ " + target + " })",
      "hl.dsp.window.alter_zorder({ mode = \"top\", " + target + " })"
    ]
    Util.execDetached(steps.map(function(step) { return "hyprctl dispatch " + Util.shellQuote(step) }).join(" && "))
  }

  function appEntry(toplevel) {
    var appId = toplevel && toplevel.wayland ? (toplevel.wayland.appId || "") : ""
    return appId !== "" ? DesktopEntries.heuristicLookup(appId) : null
  }

  function iconSource(toplevel) {
    var entry = root.appEntry(toplevel)
    return Quickshell.iconPath(entry && entry.icon ? entry.icon : "application-x-executable", true)
  }

  function label(toplevel) {
    var title = toplevel ? (toplevel.title || "") : ""
    var entry = root.appEntry(toplevel)
    return title !== "" ? title : (entry && entry.name ? entry.name : "")
  }

  Component.onCompleted: remember(Hyprland.activeToplevel)

  Connections {
    target: Hyprland
    // The overlay takes keyboard focus while open; that is not a window.
    function onActiveToplevelChanged() { root.remember(Hyprland.activeToplevel) }
  }

  Timer {
    id: revealTimer
    interval: 150
    onTriggered: if (root.active) root.revealed = true
  }

  // Cards appearing under a resting pointer send hover events of their own;
  // only real pointer movement may change the selection.
  PointerMoveGate {
    id: pointerGate
    referenceItem: card
  }

  GlobalShortcut {
    appid: "supplement"
    name: "window-switcher-next"
    description: "Window switcher: next window"
    onPressed: root.step(1)
  }

  GlobalShortcut {
    appid: "supplement"
    name: "window-switcher-prev"
    description: "Window switcher: previous window"
    onPressed: root.step(-1)
  }

  GlobalShortcut {
    appid: "supplement"
    name: "window-switcher-app-next"
    description: "Window switcher: next window of the focused app"
    onPressed: root.step(1, true)
  }

  // Sent from a release bind, which Hyprland may deliver as a release.
  GlobalShortcut {
    appid: "supplement"
    name: "window-switcher-confirm"
    description: "Window switcher: focus the selected window"
    onPressed: root.confirm()
    onReleased: root.confirm()
  }

  OverlayWindow {
    id: panel
    shown: root.revealed
    WlrLayershell.namespace: "supplement-window-switcher"

    onShownChanged: if (shown) Qt.callLater(function() { keyCatcher.forceActiveFocus() })

    Rectangle {
      anchors.fill: parent
      color: root.scrim
    }

    // A click outside the windows closes the switcher without switching.
    MouseArea {
      anchors.fill: parent
      onClicked: root.close()
    }

    Item {
      id: keyCatcher
      anchors.fill: parent
      focus: true

      Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Escape) root.close()
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.confirm()
        else if (event.key === Qt.Key_Left || event.key === Qt.Key_Up) root.step(-1)
        else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down) root.step(1)
        else return
        event.accepted = true
      }
      // Also confirms here, in case the overlay holds the keyboard when SUPER
      // is let go.
      Keys.onReleased: function(event) {
        if (event.key === Qt.Key_Meta || event.key === Qt.Key_Super_L || event.key === Qt.Key_Super_R) {
          root.confirm()
          event.accepted = true
        }
      }
    }

    Rectangle {
      id: card
      anchors.centerIn: parent
      width: flow.width + root.cardPadding * 2
      height: flow.height + root.cardPadding * 2
      radius: Style.cornerRadius
      color: root.background
      border.color: root.border
      border.width: Math.max(1, Style.space(2))

      // Clicks on the card's own padding must not reach the closing area.
      MouseArea { anchors.fill: parent }

      Flow {
        id: flow
        x: root.cardPadding
        y: root.cardPadding
        spacing: root.itemSpacing
        readonly property int itemWidth: root.previewWidth + root.itemSpacing
        readonly property int maxColumns: Math.max(1, Math.floor((panel.width * 0.85 - root.cardPadding * 2 + root.itemSpacing) / itemWidth))
        readonly property int columns: Math.min(maxColumns, Math.max(1, root.windows.length))
        width: columns * itemWidth - root.itemSpacing

        Repeater {
          // Empty while closed, so no previews are captured in the background.
          model: panel.shown ? root.windows : []

          Rectangle {
            id: item
            required property var modelData
            required property int index
            readonly property bool selected: index === root.selectedIndex

            width: root.previewWidth
            height: root.previewHeight + titleRow.height + root.itemSpacing * 2
            radius: Style.cornerRadius
            color: selected ? root.selectedBackground : "transparent"
            border.color: selected ? root.selectedText : "transparent"
            border.width: Math.max(1, Style.space(2))

            Item {
              id: previewArea
              x: root.itemSpacing / 2
              y: root.itemSpacing / 2
              width: parent.width - root.itemSpacing
              height: root.previewHeight

              ScreencopyView {
                id: preview
                anchors.centerIn: parent
                captureSource: item.modelData.wayland
                live: true
                constraintSize: Qt.size(previewArea.width, previewArea.height)
                width: implicitWidth
                height: implicitHeight
              }

              // Shown until the first frame arrives, or when capture fails.
              IconImage {
                anchors.centerIn: parent
                visible: !preview.hasContent
                implicitSize: Style.space(64)
                source: root.iconSource(item.modelData)
              }
            }

            Row {
              id: titleRow
              anchors.top: previewArea.bottom
              anchors.topMargin: root.itemSpacing / 2
              anchors.horizontalCenter: parent.horizontalCenter
              width: parent.width - root.itemSpacing * 2
              spacing: Style.spacing.xs

              IconImage {
                id: titleIcon
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: root.iconSize
                source: root.iconSource(item.modelData)
              }

              Text {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - titleIcon.width - parent.spacing
                textFormat: Text.PlainText
                text: root.label(item.modelData)
                elide: Text.ElideRight
                color: item.selected ? root.selectedText : root.foreground
                font.family: Style.font.menuFamily
                font.pixelSize: Style.font.body
              }
            }

            MouseArea {
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onPositionChanged: function(mouse) {
                if (pointerGate.moved(item, mouse)) root.selectedIndex = item.index
              }
              onClicked: {
                root.selectedIndex = item.index
                root.confirm()
              }
            }
          }
        }
      }
    }
  }
}
