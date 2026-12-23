-- Champiñon Bowsy (ID: 9999907)
-- Monstruo de Efecto - Nivel 8 - DARK - Dragon - 800/1200
-- Arquetipo: Champiñon (0x0d96)
local s,id=GetID()

local SET_CHAMPI = 0x0d96
local SET_BOWSER = 0x0b7c

function s.initial_effect(c)
    -- 1. Al ser Invocado: añadir a la mano 1 Mágica/Trampa "Bowser" desde Deck o Cementerio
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

    -- 2. Si hay un monstruo "Bowser" boca arriba en tu campo, gana 1000 ATK
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_SINGLE)
    e3:SetCode(EFFECT_UPDATE_ATTACK)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCondition(s.boostcon)
    e3:SetValue(1000)
    c:RegisterEffect(e3)

    -- 3. ... y 1000 DEF
    local e4=e3:Clone()
    e4:SetCode(EFFECT_UPDATE_DEFENSE)
    c:RegisterEffect(e4)
end

-- Filtro para buscar Mágica/Trampa "Bowser" en Deck o Cementerio
-- Reconoce cualquier Mágica/Trampa con Setcode Bowser (0x0b7c)
-- o, como respaldo, a "La Dualidad: Mario y Bowser" por ID (9999905)
function s.thfilter(c)
    return c:IsType(TYPE_SPELL+TYPE_TRAP)
        and (c:IsSetCard(SET_BOWSER) or c:IsCode(9999905))
        and c:IsAbleToHand()
end

-- Target del efecto de búsqueda
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
    end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end

-- Operación: añadir a la mano desde Deck o Cementerio
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end
end

-- Filtro: monstruo "Bowser" boca arriba (NO cuenta a Champiñon Bowsy, pues no tiene 0x0b7c)
function s.bowser_monster_filter(c)
    return c:IsType(TYPE_MONSTER)
        and c:IsFaceup()
        and c:IsSetCard(SET_BOWSER)
end

-- Condición del boost: hay al menos 1 monstruo Bowser boca arriba en tu campo
function s.boostcon(e)
    local tp=e:GetHandler():GetControler()
    return Duel.IsExistingMatchingCard(s.bowser_monster_filter,tp,LOCATION_MZONE,0,1,nil)
end