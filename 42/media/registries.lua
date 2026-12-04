--[[
    PROJET DAMOCLES - registries.lua (Build 42.20+)
    Enregistrement natif B42 de la profession "Operateur IRIS".
--]]

Damocles = Damocles or {}
Damocles.CharacterProfession = Damocles.CharacterProfession or {}

if CharacterProfession and CharacterProfession.register then
    if not Damocles.CharacterProfession.IRIS_OPERATOR then
        Damocles.CharacterProfession.IRIS_OPERATOR = CharacterProfession.register("damocles:iris_operator")
    end
end
