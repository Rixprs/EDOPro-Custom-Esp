-- Ejercito de Goombas (ID: 9999915)
-- Carta Mágica Continua
-- Arquetipos: Champiñon (0x0d96) y Ejército (0x0ed5)
local s,id=GetID()

local SET_EJERCITO = 0x0ed5

function s.initial_effect(c)
    -- 0. Activación de la Magia Continua (se queda en el campo)
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e0)

    -- 1. Una vez por turno en el campo: desterrar 1 carta Ejército y
    -- Invocar de Modo Especial 1 monstruo Ejército desde el Deck Extra
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_SZONE)
    e1:SetCountLimit(1)
    e1:SetCost(s.cost)
    e1:SetTarget(s.target)
    e1:SetOperation(s.activate)
    c:RegisterEffect(e1)
end

-- Filtro para el coste: carta "Ejército" que pueda ser desterrada
-- Se excluye la propia carta para que no se destierre a sí misma y permanezca en el campo
function s.rmfilter(c,e)
    return c:IsSetCard(SET_EJERCITO)
        and c~=e:GetHandler()
        and c:IsAbleToRemoveAsCost()
end

-- Coste: desterrar 1 carta "Ejército" de la mano, campo o Cementerio
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil,e)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,0,1,1,nil,e)
    Duel.Remove(g,POS_FACEUP,REASON_COST)
end

-- Filtro para el monstruo "Ejército" del Deck Extra
function s.spfilter(c,e,tp)
    return c:IsSetCard(SET_EJERCITO)
        and c:IsType(TYPE_MONSTER)
        and c:IsCanBeSpecialSummoned(e,0,tp,true,false) -- true = ignora condiciones de Invocación
end

-- Target del efecto
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCountFromEx(tp,tp)>0
            and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end

-- Operación: Invocar de Modo Especial desde el Deck Extra
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    if Duel.GetLocationCountFromEx(tp,tp)<=0 then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
    if #g>0 then
        Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP)
    end
end