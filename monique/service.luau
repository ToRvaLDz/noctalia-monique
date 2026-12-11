--!nonstrict
-- Service headless: interroga `monique` e pubblica lo stato condiviso.
--
-- Stato pubblicato (noctalia.state):
--   monique.installed  bool     monique presente nel PATH
--   monique.active     string   profilo attivo ("" se nessuno)
--   monique.profiles   {string} profili salvati
--   monique.busy       bool     cambio profilo in corso
--
-- Comandi ricevuti:
--   monique.cmd = { action = "switch", name = "<profilo>", seq = n }  (dal pannello)
--   monique.cmd = { action = "refresh", seq = n }
--   noctalia msg plugin torvaldz/monique:service all switch "<profilo>"
--   noctalia msg plugin torvaldz/monique:service all refresh

local BIN = "monique"

local installed = noctalia.commandExists(BIN)
local refreshing = false
local switching = false

noctalia.state.set("monique.installed", installed)
noctalia.state.set("monique.active", "")
noctalia.state.set("monique.profiles", {})
noctalia.state.set("monique.busy", false)

local function applyInterval()
  local ms = tonumber(noctalia.getConfig("refresh_interval")) or 3000
  noctalia.setUpdateInterval(ms)
end

local function loadProfiles()
  noctalia.runAsync({ BIN, "--list-profiles" }, function(res)
    if res.exitCode ~= 0 then
      noctalia.log("list-profiles failed: " .. noctalia.string.trim(res.stderr or ""))
      return
    end
    local list, err = noctalia.json.decode(res.stdout or "[]")
    if type(list) ~= "table" then
      noctalia.log("cannot parse profiles: " .. tostring(err))
      list = {}
    end
    noctalia.state.set("monique.profiles", list)
  end)
end

local function refreshActive()
  if refreshing then
    return
  end
  refreshing = true
  noctalia.runAsync({ BIN, "--current-profile" }, function(res)
    refreshing = false
    -- Exit code 1 significa "nessun profilo attivo", non un errore
    local active = ""
    if res.exitCode == 0 then
      active = noctalia.string.trim(res.stdout or "")
    end
    noctalia.state.set("monique.active", active)
  end)
end

local function refreshAll()
  installed = noctalia.commandExists(BIN)
  noctalia.state.set("monique.installed", installed)
  if not installed then
    noctalia.state.set("monique.active", "")
    noctalia.state.set("monique.profiles", {})
    return
  end
  loadProfiles()
  refreshActive()
end

local function switchProfile(name)
  if not installed or switching or type(name) ~= "string" or name == "" then
    return
  end
  switching = true
  noctalia.state.set("monique.busy", true)
  noctalia.runAsync({ BIN, "--switch-profile", name }, function(res)
    switching = false
    noctalia.state.set("monique.busy", false)
    if res.exitCode == 0 then
      noctalia.state.set("monique.active", name)
      noctalia.notify(noctalia.tr("toast.title"), noctalia.tr("toast.switched", { name = name }))
    else
      local err = noctalia.string.trim(res.stderr or "")
      noctalia.log("switch-profile failed: " .. err)
      noctalia.notifyError(noctalia.tr("toast.title"), err ~= "" and err or noctalia.tr("toast.error"))
    end
    refreshActive()
  end)
end

noctalia.state.watch("monique.cmd", function(cmd)
  if type(cmd) ~= "table" then
    return
  end
  if cmd.action == "switch" then
    switchProfile(cmd.name)
  elseif cmd.action == "refresh" then
    refreshAll()
  end
end)

applyInterval()
refreshAll()

function update()
  -- Ricontrolla il PATH ogni tanto: monique potrebbe essere installato dopo
  if not installed then
    refreshAll()
    return
  end
  refreshActive()
end

function onConfigChanged()
  applyInterval()
end

function onResume()
  refreshAll()
end

function onOutputsChanged()
  -- Il daemon di monique cambia profilo all'hotplug: aggiorna subito
  refreshActive()
end

function onIpc(event, payload)
  if event == "switch" then
    switchProfile(payload)
  elseif event == "refresh" then
    refreshAll()
  end
end
