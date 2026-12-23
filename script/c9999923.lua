-- Reclutamiento Para El Ejército (ID: 9999923)
-- Carta Mágica Continua
-- Arquetipos: Champiñon (0x0d96) y Ejército (0x0ed5)
local s,id=GetID()

function s.initial_effect(c)
    -- 1. Al activar la carta: Invocar de Modo Especial 1 "Champiñon Kamek" (9999913) desde el Deck
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    -- 2. Mientras esté en el campo: todos los monstruos en tu mano y campo son DARK
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_CHANGE_ATTRIBUTE)
    e2:SetRange(LOCATION_SZONE)
    e2:SetTargetRange(LOCATION_HAND+LOCATION_MZONE, 0)
    e2:SetValue(ATTRIBUTE_DARK)
    c:RegisterEffect(e2)
end

-- Filtro: Champiñon Kamek (9999913) que pueda ser Invocado de Modo Especial
function s.spfilter(c,e,tp)
    return c:IsCode(9999913)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- Target del efecto de activación
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end

-- Operación: Invocar de Modo Especial a Champiñon Kamek
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
    if #g>0 then
        Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
    end
end