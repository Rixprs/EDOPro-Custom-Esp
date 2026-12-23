-- Furia de Bowser (ID: 9999921)
-- Carta de Trampa Normal
-- Arquetipos: Champiñon (0x0d96) y Bowser (0x0b7c)
local s,id=GetID()

local SET_BOWSER = 0x0b7c

function s.initial_effect(c)
    -- Activación de la Trampa Normal
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_DESTROY)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetTarget(s.target)
    e1:SetOperation(s.activate)
    c:RegisterEffect(e1)
end

-- Filtro: monstruo "Bowser" boca arriba en el campo
function s.bowser_filter(c)
    return c:IsFaceup()
        and c:IsType(TYPE_MONSTER)
        and c:IsSetCard(SET_BOWSER)
end

-- Filtro de destrucción: cualquier monstruo que NO sea de Atributo DARK
function s.destroy_filter(c)
    return not c:IsAttribute(ATTRIBUTE_DARK)
end

-- Target: requiere al menos 1 Bowser boca arriba y selecciona 1 para el boost
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then
        return chkc:IsLocation(LOCATION_MZONE) and s.bowser_filter(chkc)
    end
    if chk==0 then
        return Duel.IsExistingTarget(s.bowser_filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
    end

    -- Seleccionar 1 monstruo Bowser boca arriba en el campo (propio o rival)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
    local g=Duel.SelectTarget(tp,s.bowser_filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)

    -- Preparar el grupo de monstruos no-DARK que serán destruidos
    local dg=Duel.GetMatchingGroup(s.destroy_filter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
    Duel.SetOperationInfo(0,CATEGORY_DESTROY,dg,#dg,0,0)
end

-- Operación: dar +700 ATK al Bowser seleccionado y destruir todos los monstruos no-DARK
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_UPDATE_ATTACK)
        e1:SetValue(700)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
        tc:RegisterEffect(e1)
    end

    local dg=Duel.GetMatchingGroup(s.destroy_filter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
    if #dg>0 then
        Duel.Destroy(dg,REASON_EFFECT)
    end
end