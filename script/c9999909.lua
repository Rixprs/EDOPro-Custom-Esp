-- Champiñon Donkey Kong (ID: 9999909)
-- Monstruo de Efecto - Nivel 7 - EARTH - Bestia - 3000/2500
local s,id=GetID()

function s.initial_effect(c)
    -- Esta carta no puede ser destruida por batalla
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
    e1:SetValue(1)
    c:RegisterEffect(e1)
end