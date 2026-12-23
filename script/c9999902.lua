-- Giga-Champiñon
-- Trampa Normal: destruye 1 Mágica/Trampa propia y 1 del rival
local s,id=GetID()

function s.initial_effect(c)
    -- Efecto de activación de la Trampa
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetTarget(s.target)
    e1:SetOperation(s.activate)
    c:RegisterEffect(e1)
end

-- Filtro: cualquier Mágica/Trampa en el campo, boca arriba o boca abajo
function s.filter(c)
    return c:IsType(TYPE_SPELL+TYPE_TRAP)
end

-- Selección de objetivos
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return false end

    -- Debe existir al menos 1 Mágica/Trampa tuya y 1 del rival
    if chk==0 then
        return Duel.IsExistingTarget(s.filter,tp,LOCATION_ONFIELD,0,1,nil)
           and Duel.IsExistingTarget(s.filter,1-tp,LOCATION_ONFIELD,0,1,nil)
    end

    -- Seleccionas 1 Mágica/Trampa que controlas
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    local g1=Duel.SelectTarget(tp,s.filter,tp,LOCATION_ONFIELD,0,1,1,nil)

    -- Seleccionas 1 Mágica/Trampa que controla tu rival
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    local g2=Duel.SelectTarget(tp,s.filter,1-tp,LOCATION_ONFIELD,0,1,1,nil)

    -- Se agrupan ambos objetivos
    g1:Merge(g2)
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,g1,2,0,0)
end

-- Destruye ambas cartas seleccionadas al mismo tiempo
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
    if g then
        Duel.Destroy(g,REASON_EFFECT)
    end
end