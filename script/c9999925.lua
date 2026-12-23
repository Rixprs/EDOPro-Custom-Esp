--- Champiñon Giga Bowser (ID: 9999925)
-- Monstruo de Sincronía de Efecto - Nivel 11 - DARK - Dragón - 3000/2500
-- Arquetipos: Champiñon (0x0d96) y Bowser (0x0b7c)
local s,id=GetID()

local SET_CHAMPI = 0x0d96
local SET_BOWSER = 0x0b7c

function s.initial_effect(c)
    -- Procedimiento de Invocación por Sincronía:
    -- 1 Cantante "Champiñon" + 1 No-Cantante "Bowser"
    Synchro.AddProcedure(c,
        aux.FilterBoolFunction(Card.IsSetCard, SET_CHAMPI), 1, 1,
        Synchro.NonTuner(aux.FilterBoolFunction(Card.IsSetCard, SET_BOWSER)), 1, 1)

    -- 1. Cuando esta carta es Invocada por Sincronía:
    -- destruye todos los demás monstruos que controles (excluyéndose a sí misma)
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetCondition(s.descon)
    e1:SetTarget(s.destg)
    e1:SetOperation(s.desop)
    c:RegisterEffect(e1)

    -- 2. Gana 200 ATK por cada carta "Champiñon" en tu Cementerio
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetCode(EFFECT_UPDATE_ATTACK)
    e2:SetRange(LOCATION_MZONE)
    e2:SetValue(s.atkval)
    c:RegisterEffect(e2)

    -- 3. Durante cada End Phase del rival: inflige daño igual a la mitad de su ATK
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetCategory(CATEGORY_DAMAGE)
    e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
    e3:SetCode(EVENT_PHASE+PHASE_END)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCountLimit(1)
    e3:SetCondition(s.damcon)
    e3:SetTarget(s.damtg)
    e3:SetOperation(s.damop)
    c:RegisterEffect(e3)
end

-- Condición del efecto 1: debe ser Invocada por Sincronía
function s.descon(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end

-- Filtro: monstruos que no sean esta carta
function s.desfilter(c,ec)
    return c~=ec
end

-- Target del efecto 1: todos los monstruos que controlas excepto esta carta
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.desfilter,tp,LOCATION_MZONE,0,1,nil,c)
    end
    local g=Duel.GetMatchingGroup(s.desfilter,tp,LOCATION_MZONE,0,nil,c)
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end

-- Operación del efecto 1: destruir los demás monstruos de tu campo
function s.desop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local g=Duel.GetMatchingGroup(s.desfilter,tp,LOCATION_MZONE,0,nil,c)
    if #g>0 then
        Duel.Destroy(g,REASON_EFFECT)
    end
end

-- Filtro para contar cartas "Champiñon" en el Cementerio
function s.cfilter(c)
    return c:IsSetCard(SET_CHAMPI)
end

-- Cálculo del boost: 200 por cada carta "Champiñon" en tu Cementerio
function s.atkval(e,c)
    local tp=c:GetControler()
    local ct=Duel.GetMatchingGroupCount(s.cfilter,tp,LOCATION_GRAVE,0,nil)
    return ct*200
end

-- Condición del efecto 3: End Phase del rival
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetTurnPlayer()~=tp
end

-- Target del daño en End Phase
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end

-- Operación: infligir daño igual a la mitad del ATK actual
function s.damop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) and c:IsFaceup() then
        local d=math.floor(c:GetAttack()/2)
        if d>0 then
            Duel.Damage(1-tp,d,REASON_EFFECT)
        end
    end
end