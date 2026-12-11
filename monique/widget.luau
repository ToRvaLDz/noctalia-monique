--!nonstrict
-- Widget della barra: icona + (opzionale) nome del profilo attivo.
-- Click sinistro apre il pannello, click destro apre la GUI di Monique.

local PANEL_ID = "torvaldz/monique:panel"

local installed = noctalia.state.get("monique.installed") == true
local active = noctalia.state.get("monique.active") or ""

local function render()
  local showLabel = noctalia.getConfig("show_profile_label") == true
  barWidget.setGlyph("device-desktop")

  if not installed then
    barWidget.setText("")
    barWidget.setGlyphColor("error")
    barWidget.setTooltip(noctalia.tr("panel.not-installed"))
    return
  end

  barWidget.setGlyphColor("on_surface")
  barWidget.setText(showLabel and active or "")
  if active ~= "" then
    barWidget.setTooltip(active)
  else
    barWidget.setTooltip(noctalia.tr("panel.no-profile"))
  end
end

noctalia.state.watch("monique.installed", function(value)
  installed = value == true
  render()
end)

noctalia.state.watch("monique.active", function(value)
  active = value or ""
  render()
end)

function update()
  -- Tutto è guidato dallo stato del service: tick lenti
  noctalia.setUpdateInterval(60000)
  render()
end

function onConfigChanged()
  render()
end

function onClick()
  noctalia.togglePanel(PANEL_ID)
end

function onRightClick()
  if installed then
    noctalia.runAsync({ "monique" })
  end
end

render()
