--[[
    PROJET DAMOCLES - DamoclesOptions.lua
    Gestion des options configurables du mod :
    - Vitesse de defilement des messages du terminal radio (Rapide, Normale, Lente, Tres lente)
    - Integration automatique avec le mod 'Mod Options' si present
    - Fallback autonome et persistant via ModData du joueur
--]]

DamoclesOptions = DamoclesOptions or {}

local SPEED_TICKS = {
    [1] = 160, -- Rapide (~4 sec par message)
    [2] = 240, -- Normale (~6 sec par message, defaut)
    [3] = 320, -- Lente (~8 sec par message)
    [4] = 400, -- Tres lente (~10 sec par message)
}

local currentSpeedIndex = 2

--- Renvoie l'index de vitesse de defilement actif (1 a 4)
function DamoclesOptions.getRadioSpeedIndex()
    local p = getPlayer()
    if p and p.getModData then
        local md = p:getModData()
        if md and md.damoclesRadioSpeedIndex then
            local val = tonumber(md.damoclesRadioSpeedIndex)
            if val and val >= 1 and val <= 4 then
                return val
            end
        end
    end
    return currentSpeedIndex or 2
end

--- Renvoie la duree d'une ligne en ticks pour l'action radio
function DamoclesOptions.getRadioLineDuration()
    local idx = DamoclesOptions.getRadioSpeedIndex()
    return SPEED_TICKS[idx] or 240
end

--- Enregistre la vitesse selectionnee et synchronise le ModData
function DamoclesOptions.setRadioSpeedIndex(val)
    local idx = tonumber(val) or 2
    if idx < 1 then idx = 1 end
    if idx > 4 then idx = 4 end
    currentSpeedIndex = idx

    local p = getPlayer()
    if p and p.getModData then
        local md = p:getModData()
        if md then
            md.damoclesRadioSpeedIndex = idx
        end
    end
    print(string.format("[DamoclesOptions] Vitesse radio reglee : Index %d (%d ticks)", idx, SPEED_TICKS[idx]))
end

--- Initialisation de la compatibilite avec le mod Mod Options (s'il est installe)
local function initModOptions()
    if ModOptions and ModOptions.getInstance then
        local SETTINGS = {
            options_data = {
                radioSpeed = {
                    getTextOrNull("UI_Damocles_Opt_RadioSpeed_1") or "Rapide (~4s)",
                    getTextOrNull("UI_Damocles_Opt_RadioSpeed_2") or "Normale (~6s)",
                    getTextOrNull("UI_Damocles_Opt_RadioSpeed_3") or "Lente (~8s)",
                    getTextOrNull("UI_Damocles_Opt_RadioSpeed_4") or "Tres lente (~10s)",
                    name = "UI_Damocles_Opt_RadioSpeed_Name",
                    tooltip = "UI_Damocles_Opt_RadioSpeed_Tooltip",
                    default = 2,
                    OnApplyMainMenu = function(val)
                        DamoclesOptions.setRadioSpeedIndex(val)
                    end,
                    OnApplyInGame = function(val)
                        DamoclesOptions.setRadioSpeedIndex(val)
                    end,
                },
            },
            mod_id = "ProjetDamocles",
            mod_shortname = "Projet Damocles",
            mod_fullname = "Projet Damocles / IRIS",
        }

        local optionsInstance = ModOptions:getInstance(SETTINGS)
        ModOptions:loadFile()

        local optRadioSpeed = optionsInstance:getData("radioSpeed")
        if optRadioSpeed and optRadioSpeed.value then
            DamoclesOptions.setRadioSpeedIndex(optRadioSpeed.value)
        end
        print("[DamoclesOptions] Mod Options detecte : Menu d'options Damocles enregistre avec succes.")
    else
        print("[DamoclesOptions] Mod Options absent : Utilisation du module autonome.")
    end
end

Events.OnGameBoot.Add(initModOptions)

local function onPlayerSpawn(playerIndex, player)
    local p = (player and type(player) == "userdata" and player) or getSpecificPlayer(playerIndex or 0)
    if p and p.getModData then
        local md = p:getModData()
        if md and md.damoclesRadioSpeedIndex then
            currentSpeedIndex = md.damoclesRadioSpeedIndex
        end
    end
end

Events.OnCreatePlayer.Add(onPlayerSpawn)
