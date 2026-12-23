-- La Dualidad: Mario y Bowser (ID: 9999905)
-- Trampa Continua
local s,id=GetID()

local SET_MARIO  = 0x08b9   -- Arquetipo "Mario"
local SET_BOWSER = 0x0b7c   -- Arquetipo "Bowser"

function s.initial_effect(c)
    -- 1. Activación de la Trampa Continua
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e1)

    -- 2. Efecto A: Invocar de Modo Especial 1 monstruo "Mario"
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_SZONE)
    e2:SetCountLimit(1,id)      -- Comparte el límite con el efecto B
    e2:SetTarget(s.target_mario)
    e2:SetOperation(s.operation_mario)
    c:RegisterEffect(e2)

    -- 3. Efecto B: Invocar de Modo Especial 1 monstruo "Bowser"
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_SZONE)
    e3:SetCountLimit(1,id)      -- Comparte el límite con el efecto A
    e3:SetTarget(s.target_bowser)
    e3:SetOperation(s.operation_bowser)
    c:RegisterEffect(e3)
end

-- Filtro: monstruo "Mario"
function s.spfilter_mario(c,e,tp)
    return c:IsType(TYPE_MONSTER)
        and c:IsSetCard(SET_MARIO)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- Filtro: monstruo "Bowser"
function s.spfilter_bowser(c,e,tp)
    return c:IsType(TYPE_MONSTER)
        and c:IsSetCard(SET_BOWSER)
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- Target del efecto "Mario"
function s.target_mario(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsExistingMatchingCard(s.spfilter_mario,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK,0,1,nil,e,tp)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK)
end

-- Operación del efecto "Mario"
function s.operation_mario(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.spfilter_mario,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK,0,1,1,nil,e,tp)
    if #g>0 then
        Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
    end
end

-- Target del efecto "Bowser"
function s.target_bowser(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsExistingMatchingCard(s.spfilter_bowser,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK,0,1,nil,e,tp)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK)
end

-- Operación del efecto "Bowser"
function s.operation_bowser(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.spfilter_bowser,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK,0,1,1,nil,e,tp)
    if #g>0 then
        Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
    end
end