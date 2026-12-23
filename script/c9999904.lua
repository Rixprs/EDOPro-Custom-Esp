-- Champiñon Luigi (ID: 9999904)
-- Monstruo de Efecto
local s,id=GetID()

local SET_CHAMPI = 0x0d96
local SET_MARIO  = 0x08b9   -- Nuevo Setcode para "Mario"

function s.initial_effect(c)
    -- 1. Al ser Invocado: Invocar de Modo Especial 1 monstruo "Mario" desde el Deck
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetTarget(s.sptarget)
    e1:SetOperation(s.spoperation)
    c:RegisterEffect(e1)

    local e2=e1:Clone()
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e2)

    -- 2. Gana 200 ATK y 200 DEF por cada carta "Champiñon" en el campo
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_SINGLE)
    e3:SetCode(EFFECT_UPDATE_ATTACK)
    e3:SetRange(LOCATION_MZONE)
    e3:SetValue(s.atkval)
    c:RegisterEffect(e3)

    local e4=e3:Clone()
    e4:SetCode(EFFECT_UPDATE_DEFENSE)
    c:RegisterEffect(e4)
end

-- Filtro para Invocar de Modo Especial desde el Deck:
-- Reconoce cualquier monstruo con Setcode "Mario" (0x08b9)
-- o, como respaldo, a Champiñon Mario por ID (9999900)
function s.spfilter(c,e,tp)
    return c:IsType(TYPE_MONSTER)
        and (c:IsSetCard(SET_MARIO) or c:IsCode(9999900))
        and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

-- Target del efecto de Invocación Especial
function s.sptarget(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end

-- Operación: Invocar de Modo Especial desde el Deck
function s.spoperation(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
    if #g>0 then
        Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
    end
end

-- Filtro para contar cartas "Champiñon" en el campo:
-- Cualquier carta boca arriba con Setcode 0x0d96
function s.champi_filter(c)
    return c:IsFaceup() and c:IsSetCard(SET_CHAMPI)
end

-- Cálculo del boost: 200 por cada carta "Champiñon" en el campo
function s.atkval(e,c)
    local count=Duel.GetMatchingGroupCount(s.champi_filter,c:GetControler(),LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
    return count*200
end