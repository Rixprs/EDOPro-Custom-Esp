-- Champiñon Bananza Kong (ID: 9999924)
-- Monstruo de Sincronía de Efecto - Nivel 10 - EARTH - Bestia - 4000/3000
-- Arquetipos: Champiñon (0x0d96) y Kong (0x092a)
local s,id=GetID()

local SET_CHAMPI = 0x0d96

function s.initial_effect(c)
    -- Procedimiento de Invocación por Sincronía:
    -- 1 Cantante "Champiñon" + "Champiñon Donkey Kong" (9999909)
    Synchro.AddProcedure(c,
        aux.FilterBoolFunction(Card.IsSetCard, SET_CHAMPI), 1, 1,
        Synchro.NonTuner(aux.FilterBoolFunction(Card.IsCode, 9999909)), 1, 1)

    -- 1. Gana 200 ATK por cada espacio libre en tu zona de monstruos principal
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetRange(LOCATION_MZONE)
    e1:SetValue(s.atkval)
    c:RegisterEffect(e1)

    -- 2. Esta carta no puede ser destruida por batalla
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
    e2:SetValue(1)
    c:RegisterEffect(e2)
end

-- Cálculo del boost: 200 × (zonas de monstruo principales libres)
function s.atkval(e,c)
    local tp=c:GetControler()
    -- Duel.GetLocationCount(tp, LOCATION_MZONE) devuelve las zonas principales libres disponibles
    local free_zones=Duel.GetLocationCount(tp,LOCATION_MZONE)
    if free_zones<0 then free_zones=0 end
    return free_zones*200
end