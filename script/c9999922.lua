-- El Despertar Bananza (ID: 9999922)
-- Carta Mágica de Juego Rápido
-- Arquetipos: Champiñon (0x0d96) y Kong (0x092a)
local s,id=GetID()

function s.initial_effect(c)
    -- Activación cuando el rival declara un ataque: terminar la Battle Phase
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_ATTACK_ANNOUNCE)
    e1:SetCondition(s.condition)
    e1:SetOperation(s.activate)
    c:RegisterEffect(e1)
end

-- Condición: el atacante debe ser controlado por el rival (1-tp)
function s.condition(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetAttacker():IsControler(1-tp)
end

-- Operación: terminar la Battle Phase del rival
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    Duel.SkipPhase(1-tp, PHASE_BATTLE, RESET_PHASE+PHASE_BATTLE, 1)
end