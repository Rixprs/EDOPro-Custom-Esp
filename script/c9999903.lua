-- Castillo de Bowser (ID: 9999903)
-- Carta Mágica de Campo
local s,id=GetID()

local SET_CHAMPI = 0x0d96

function s.initial_effect(c)
    -- 1. Activación de la carta de campo
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e1)

    -- 2. Aumento de ATK/DEF para monstruos DARK o del arquetipo "Champiñon"
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_UPDATE_ATTACK)
    e2:SetRange(LOCATION_FZONE)
    e2:SetTargetRange(LOCATION_MZONE, LOCATION_MZONE)
    e2:SetTarget(s.filter_boost)
    e2:SetValue(500)
    c:RegisterEffect(e2)

    local e3=e2:Clone()
    e3:SetCode(EFFECT_UPDATE_DEFENSE)
    c:RegisterEffect(e3)

    -- 3. Invocaciones Normales ilimitadas de monstruos DARK
    local e4=Effect.CreateEffect(c)
    e4:SetDescription(aux.Stringid(id,0))
    e4:SetType(EFFECT_TYPE_IGNITION)
    e4:SetRange(LOCATION_FZONE)
    e4:SetTarget(s.summon_target)
    e4:SetOperation(s.summon_operation)
    c:RegisterEffect(e4)
end

-- Filtro para el boost: recibe (e, c)
function s.filter_boost(e,c)
    if not c or not c.GetAttribute then return false end
    local is_dark = (c:GetAttribute() & ATTRIBUTE_DARK) ~= 0
    local is_champi = c:IsSetCard(SET_CHAMPI)
    return is_dark or is_champi
end

-- Filtro para monstruos DARK que se puedan Invocar Normalmente
function s.summon_filter(c)
    return (c:GetAttribute() & ATTRIBUTE_DARK) ~= 0 and c:IsSummonable(true,nil)
end

-- Target del efecto de Invocación Normal adicional
function s.summon_target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.summon_filter,tp,LOCATION_HAND,0,1,nil)
    end
    Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,0,0)
end

-- Operación: realizar la Invocación Normal de un monstruo DARK
function s.summon_operation(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
    local g=Duel.SelectMatchingCard(tp,s.summon_filter,tp,LOCATION_HAND,0,1,1,nil)
    if #g>0 then
        local tc=g:GetFirst()
        Duel.Summon(tp,tc,true,nil,0)
    end
end