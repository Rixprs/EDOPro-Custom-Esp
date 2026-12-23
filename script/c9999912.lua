-- Castillo Champiñon (ID: 9999912)
-- Carta Mágica de Campo
-- Arquetipo: Champiñon (0x0d96)
local s,id=GetID()

local SET_CHAMPI = 0x0d96

function s.initial_effect(c)
    -- 0. Activación de la Carta Mágica de Campo
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e0)

    -- 1. Una vez por turno: añadir a la mano 1 carta "Champiñon" desde el Deck
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_FZONE)
    e1:SetCountLimit(1)
    e1:SetTarget(s.thtg)
    e1:SetOperation(s.thop)
    c:RegisterEffect(e1)

    -- 2. Invocar por Fusión 1 Monstruo de Fusión "Champiñon" desde el Deck Extra
    -- usando materiales de la mano o del campo, sin carta de Fusión
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_FZONE)
    e2:SetTarget(s.fusiontg)
    e2:SetOperation(s.fusionop)
    c:RegisterEffect(e2)
end

-- Filtro para la búsqueda: cualquier carta "Champiñon" que pueda ir a la mano
function s.thfilter(c)
    return c:IsSetCard(SET_CHAMPI) and c:IsAbleToHand()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
    end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end
end

-- Filtro para el Monstruo de Fusión "Champiñon" en el Deck Extra
-- Se usa PLAYER_NONE como chkf para comprobar los materiales en cualquier campo
function s.fusion_filter(c,e,tp,mg)
    return c:IsType(TYPE_FUSION)
        and c:IsSetCard(SET_CHAMPI)
        and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
        and c:CheckFusionMaterial(mg,nil,PLAYER_NONE)
end

-- Target del efecto de Invocación por Fusión
function s.fusiontg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        local mg=Duel.GetFusionMaterial(tp)
        return Duel.IsExistingMatchingCard(s.fusion_filter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end

-- Operación: elegir Monstruo de Fusión, materiales, enviarlos al Cementerio e Invocar
function s.fusionop(e,tp,eg,ep,ev,re,r,rp)
    local mg=Duel.GetFusionMaterial(tp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local tc=Duel.SelectMatchingCard(tp,s.fusion_filter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,mg):GetFirst()
    if not tc then return end

    -- Seleccionar materiales de la mano o el campo (PLAYER_NONE como chkf)
    local sg=Duel.SelectFusionMaterial(tp,tc,mg,nil,PLAYER_NONE)
    -- Verificar que se seleccionaron materiales válidos y suficientes
    if #sg==0 or not tc:CheckFusionMaterial(sg,nil,PLAYER_NONE) then return end

    -- Marcar los materiales y realizar la Invocación
    tc:SetMaterial(sg)
    Duel.SendtoGrave(sg,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
    Duel.BreakEffect()
    Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
end