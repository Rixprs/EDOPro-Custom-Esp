-- Champiñon Mario Yoshi (ID: 9999911)
-- Monstruo de Fusión de Efecto - Nivel 10 - EARTH - Dragón
-- Arquetipos: Champiñon (0x0d96) y Mario (0x08b9)
local s,id=GetID()

local SET_CHAMPI = 0x0d96
local SET_MARIO  = 0x08b9

function s.initial_effect(c)
    -- Procedimiento de Invocación por Fusión:
    -- "Champiñon Mario" (9999900) + "Champiñon Yoshi" (9999910)
    Fusion.AddProcMix(c, true, true, 9999900, 9999910)

    -- 1. Una vez por turno: destierra 1 carta que controle tu adversario
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_REMOVE)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCountLimit(1)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetTarget(s.rmtg)
    e1:SetOperation(s.rmop)
    c:RegisterEffect(e1)

    -- 2. Cuando esta carta se va del campo:
    -- devuelve al Deck del rival todas las cartas desterradas por su efecto
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TODECK)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e2:SetCode(EVENT_LEAVE_FIELD)
    e2:SetTarget(s.tdtg)
    e2:SetOperation(s.tdop)
    c:RegisterEffect(e2)
end

-- Filtro para seleccionar una carta del rival que pueda ser desterrada
function s.rmfilter(c)
    return c:IsAbleToRemove()
end

-- Target del efecto de destierro
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then
        return chkc:IsControler(1-tp) and chkc:IsOnField() and s.rmfilter(chkc)
    end
    if chk==0 then
        return Duel.IsExistingTarget(s.rmfilter,tp,0,LOCATION_ONFIELD,1,nil)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectTarget(tp,s.rmfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
    Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end

-- Operación del efecto de destierro
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) then
        Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
        -- Si se desterró correctamente, marcamos la carta con un efecto
        -- que apunta a esta carta de Fusión
        if tc:IsLocation(LOCATION_REMOVED) then
            local fc=e:GetHandler()
            local e_mark=Effect.CreateEffect(fc)
            e_mark:SetType(EFFECT_TYPE_SINGLE)
            e_mark:SetCode(id)
            e_mark:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
            e_mark:SetLabelObject(fc)
            tc:RegisterEffect(e_mark,true)
        end
    end
end

-- Filtro: cartas desterradas marcadas por esta carta de Fusión
function s.rmfilter_marked(c,fc)
    local eff=c:GetCardEffect(id)
    return eff and eff:GetLabelObject()==fc
end

-- Target del efecto de devolver al Deck del rival
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
    local fc=e:GetHandler()
    if chk==0 then
        return Duel.IsExistingMatchingCard(s.rmfilter_marked,tp,LOCATION_REMOVED,LOCATION_REMOVED,1,nil,fc)
    end
    local g=Duel.GetMatchingGroup(s.rmfilter_marked,tp,LOCATION_REMOVED,LOCATION_REMOVED,nil,fc)
    Duel.SetOperationInfo(0,CATEGORY_TODECK,g,#g,0,0)
end

-- Operación: devolver al Deck del rival las cartas marcadas
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
    local fc=e:GetHandler()
    local g=Duel.GetMatchingGroup(s.rmfilter_marked,tp,LOCATION_REMOVED,LOCATION_REMOVED,nil,fc)
    if #g>0 then
        Duel.SendtoDeck(g,1-tp,SEQ_DECKSHUFFLE,REASON_EFFECT)
    end
end