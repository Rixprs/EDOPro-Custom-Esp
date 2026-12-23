-- Champiñon Rey Bob-Omb (ID: 9999918)
-- Monstruo de Efecto - Nivel 5 - FIRE - Piro - 2200/0
-- Arquetipo: Champiñon (0x0d96)
local s,id=GetID()

function s.initial_effect(c)
    -- Efecto de ignición desde la mano: descartar esta carta y ambos pierden 1000 LP
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_DAMAGE)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_HAND)
    e1:SetCost(s.cost)
    e1:SetTarget(s.target)
    e1:SetOperation(s.activate)
    c:RegisterEffect(e1)
end

-- Coste: descartar esta carta al Cementerio
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return e:GetHandler():IsDiscardable() end
    Duel.SendtoGrave(e:GetHandler(),REASON_DISCARD+REASON_COST)
end

-- Target: declarar que se reducirán LP
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,PLAYER_ALL,1000)
end

-- Operación: ambos jugadores pierden 1000 LP
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    -- Se usa Duel.SetLP para que sea pérdida de LP real (no daño por batalla/efecto)
    local lp_tp=Duel.GetLP(tp)
    local lp_op=Duel.GetLP(1-tp)
    if lp_tp>0 then
        Duel.SetLP(tp, math.max(0, lp_tp-1000))
    end
    if lp_op>0 then
        Duel.SetLP(1-tp, math.max(0, lp_op-1000))
    end
end