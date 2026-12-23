-- Champiñon Kamek (ID: 9999913)
-- Monstruo de Efecto - Nivel 3 - DARK - Lanzador de Conjuros - 1500/1300
-- Arquetipo: Champiñon (0x0d96)
local s,id=GetID()

local SET_CHAMPI = 0x0d96

function s.initial_effect(c)
    -- 1. Cuando esta carta es Invocada: Invocar de Modo Especial
    -- 1 monstruo "Champiñon" desde el Deck o la mano
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)

    local e2=e1:Clone()
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e2)

    local e3=e1:Clone()
    e3:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
    c:RegisterEffect(e3)
end

-- Filtro: monstruo "Champiñon" que pueda ser Invocado de Modo Especial
function s.spfilter(c,e,tp)
    return c:IsType(TYPE_MONSTER)
        and c:IsSetCard(SET_CHAMPI)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- Target del efecto de Invocación Especial
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil,e,tp)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_HAND)
end

-- Operación: Invocar de Modo Especial desde el Deck o la mano
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil,e,tp)
    if #g>0 then
        Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
    end
end