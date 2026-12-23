-- Champiñon Koopa (ID: 9999917)
-- Monstruo Cantante de Efecto - Nivel 2 - DARK - Bestia - 0/2200
-- Arquetipos: Champiñon (0x0d96) y Ejército (0x0ed5)
local s,id=GetID()

function s.initial_effect(c)
    -- 1. Esta carta no puede ser destruida por efectos de cartas
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    e1:SetValue(1)
    c:RegisterEffect(e1)

    -- 2. Cuando esta carta es destruida: Invocar de Modo Especial 3 Tokens (0/0)
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e2:SetCode(EVENT_TO_GRAVE)
    e2:SetCondition(s.spcon)
    e2:SetTarget(s.sptg)
    e2:SetOperation(s.spop)
    c:RegisterEffect(e2)
end

-- Condición: fue destruida estando en el campo
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    return c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsReason(REASON_DESTROY)
end

-- Target del efecto de Invocación de Tokens
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
    end
    Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,3,0,0)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,3,0,0)
end

-- Operación: crear e invocar hasta 3 Tokens reales (DARK / Nv0 / Bestia / 0 ATK / 0 DEF)
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
    if ft<=0 then return end

    local count=math.min(ft,3)
    for i=1,count do
        local token=Duel.CreateToken(tp,73915051)
        if token then
            -- Convertir el ID base en un Token de Monstruo Normal real
            local e1=Effect.CreateEffect(token)
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_CHANGE_TYPE)
            e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
            e1:SetRange(LOCATION_MZONE)
            e1:SetValue(TYPE_NORMAL+TYPE_MONSTER+TYPE_TOKEN)
            token:RegisterEffect(e1)

            -- Atributo DARK
            local e2=Effect.CreateEffect(token)
            e2:SetType(EFFECT_TYPE_SINGLE)
            e2:SetCode(EFFECT_CHANGE_ATTRIBUTE)
            e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
            e2:SetRange(LOCATION_MZONE)
            e2:SetValue(ATTRIBUTE_DARK)
            token:RegisterEffect(e2)

            -- Raza Bestia
            local e3=Effect.CreateEffect(token)
            e3:SetType(EFFECT_TYPE_SINGLE)
            e3:SetCode(EFFECT_CHANGE_RACE)
            e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
            e3:SetRange(LOCATION_MZONE)
            e3:SetValue(RACE_BEAST)
            token:RegisterEffect(e3)

            -- Nivel 0
            local e4=Effect.CreateEffect(token)
            e4:SetType(EFFECT_TYPE_SINGLE)
            e4:SetCode(EFFECT_CHANGE_LEVEL)
            e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
            e4:SetRange(LOCATION_MZONE)
            e4:SetValue(0)
            token:RegisterEffect(e4)

            -- ATK 0
            local e5=Effect.CreateEffect(token)
            e5:SetType(EFFECT_TYPE_SINGLE)
            e5:SetCode(EFFECT_SET_ATTACK_FINAL)
            e5:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
            e5:SetRange(LOCATION_MZONE)
            e5:SetValue(0)
            token:RegisterEffect(e5)

            -- DEF 0
            local e6=Effect.CreateEffect(token)
            e6:SetType(EFFECT_TYPE_SINGLE)
            e6:SetCode(EFFECT_SET_DEFENSE_FINAL)
            e6:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
            e6:SetRange(LOCATION_MZONE)
            e6:SetValue(0)
            token:RegisterEffect(e6)

            -- Invocar en el campo (se usa nocheck=true para forzar la entrada)
            Duel.SpecialSummonStep(token,0,tp,tp,true,false,POS_FACEUP_DEFENSE)
        end
    end
    Duel.SpecialSummonComplete()
end