-- Champiñon Mario Fuego (ID: 9999908)
-- Monstruo de Sincronía de Efecto - Nivel 7 - FIRE - Guerrero - 2700/3000
local s,id=GetID()

local SET_CHAMPI = 0x0d96
local SET_MARIO  = 0x08b9

function s.initial_effect(c)
    -- Procedimiento de Invocación por Sincronía:
    -- 1 Cantante Champiñon + 1 No-Cantante Mario
    Synchro.AddProcedure(c,
        aux.FilterBoolFunction(Card.IsSetCard, SET_CHAMPI), 1, 1,
        Synchro.NonTuner(aux.FilterBoolFunction(Card.IsSetCard, SET_MARIO)), 1, 1)

    -- Durante la End Phase del rival: 100 de daño por cada carta en su campo y mano
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_DAMAGE)
    e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_PHASE+PHASE_END)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCountLimit(1)   -- Solo una vez por turno
    e1:SetCondition(s.damcon)
    e1:SetTarget(s.damtg)
    e1:SetOperation(s.damop)
    c:RegisterEffect(e1)
end

-- Condición: es la End Phase del rival
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()~=tp
end

-- Target: declarar daño al rival
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end

-- Operación: contar cartas en campo y mano del rival, infligir 100 por cada una
function s.damop(e,tp,eg,ep,ev,re,r,rp)
    local ct=Duel.GetFieldGroupCount(1-tp,LOCATION_ONFIELD+LOCATION_HAND,0)
    if ct>0 then
        Duel.Damage(1-tp,ct*100,REASON_EFFECT)
    end
end