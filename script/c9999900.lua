-- Champiñon Mario (ID: 9999900)
-- Monstruo de Efecto - Nivel 4 - EARTH - Guerrero
-- Arquetipos: Champiñon (0x0d96) y Mario (0x08b9)
local s,id=GetID()

local SET_CHAMPI = 0x0d96
local SET_MARIO  = 0x08b9

function s.initial_effect(c)
    -- Al ser Invocado: añadir a la mano 1 Mágica/Trampa "Mario" desde el Deck
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetTarget(s.thtg)
    e1:SetOperation(s.thop)
    c:RegisterEffect(e1)

    local e2=e1:Clone()
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e2)
end

-- Filtro: Mágica/Trampa "Mario"
-- Reconoce cualquier carta con Setcode Mario (0x08b9)
-- o, como respaldo, a "La Dualidad: Mario y Bowser" (9999905)
function s.thfilter(c)
    return c:IsType(TYPE_SPELL+TYPE_TRAP)
        and (c:IsSetCard(SET_MARIO) or c:IsCode(9999905))
        and c:IsAbleToHand()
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