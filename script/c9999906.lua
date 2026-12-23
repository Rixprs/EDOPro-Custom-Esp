-- Champiñon Bowser (ID: 9999906)
-- Monstruo de Efecto - Nivel 8 - DARK - Dragon - 2500/3000
-- Arquetipos: Champiñon (0x0d96) y Bowser (0x0b7c)
local s,id=GetID()

local SET_CHAMPI = 0x0d96

function s.initial_effect(c)
    -- Durante cada End Phase del rival: infligir daño igual a
    -- (monstruos "Champiñon" en tu Cementerio) × 200
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_DAMAGE)
    e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_PHASE+PHASE_END)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCountLimit(1)
    e1:SetCondition(s.damcon)
    e1:SetTarget(s.damtg)
    e1:SetOperation(s.damop)
    c:RegisterEffect(e1)
end

-- Filtro: monstruos "Champiñon" en el Cementerio
function s.cfilter(c)
    return c:IsType(TYPE_MONSTER) and c:IsSetCard(SET_CHAMPI)
end

-- Condición: es la End Phase del rival y hay al menos 1 Champiñon en tu Cementerio
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()~=tp
        and Duel.GetMatchingGroupCount(s.cfilter,tp,LOCATION_GRAVE,0,nil)>0
end

-- Target: declarar que se infligirá daño al rival
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end

-- Operación: calcular daño en el momento de resolución e infligirlo
function s.damop(e,tp,eg,ep,ev,re,r,rp)
    local d=Duel.GetMatchingGroupCount(s.cfilter,tp,LOCATION_GRAVE,0,nil)*200
    if d>0 then
        Duel.Damage(1-tp,d,REASON_EFFECT)
    end
end