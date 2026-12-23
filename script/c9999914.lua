-- Champiñon Goomba (ID: 9999914)
-- Monstruo de Efecto - Nivel 2 - DARK - Bestia - 1200/1100
-- Arquetipos: Champiñon (0x0d96) y Ejército (0x0ed5)
local s,id=GetID()

local SET_EJERCITO = 0x0ed5

function s.initial_effect(c)
    -- Gana 200 ATK por cada carta "Ejército" en tu campo, Cementerio o mano
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_UPDATE_ATTACK)
    e1:SetRange(LOCATION_MZONE)
    e1:SetValue(s.atkval)
    c:RegisterEffect(e1)
end

-- Filtro: cartas del arquetipo "Ejército"
function s.filter(c)
    return c:IsSetCard(SET_EJERCITO)
end

-- Cálculo del boost: 200 × (cartas Ejército en tu campo + Cementerio + mano)
function s.atkval(e,c)
    local tp=c:GetControler()
    local ct=Duel.GetMatchingGroupCount(s.filter,tp,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_HAND,0,nil)
    return ct*200
end