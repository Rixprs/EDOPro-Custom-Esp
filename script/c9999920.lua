-- Champiñon Rey Boo (ID: 9999920)
-- Monstruo de Efecto - Nivel 6 - DARK - Lanzador de Conjuros - 1800/0
-- Arquetipo: Champiñon (0x0d96)
local s,id=GetID()

function s.initial_effect(c)
    -- 1. Esta carta no puede ser destruida por batalla
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
    e1:SetValue(1)
    c:RegisterEffect(e1)

    -- 2. Cuando esta carta es Invocada: Invoca 2 Tokens (DARK / Nivel 0 / 0 ATK / 0 DEF)
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
    e2:SetCode(EVENT_SUMMON_SUCCESS)
    e2:SetTarget(s.sptg)
    e2:SetOperation(s.spop)
    c:RegisterEffect(e2)

    local e3=e2:Clone()
    e3:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e3)
end

-- Target del efecto de Invocación de Tokens
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
    end
    Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,2,0,0)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,0,0)
end

-- Operación: crear e invocar hasta 2 Tokens reales (DARK / Nv0 / 0 ATK / 0 DEF)
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
    if ft<=0 then return end

    local count=math.min(ft,2)
    for i=1,count do
        -- Sheep Cloud Token (73915051) como base: 0/0
        local token=Duel.CreateToken(tp,73915051)
        if token then
            -- Convertir en Token de Monstruo Normal real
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

            -- Nivel 0
            local e3=Effect.CreateEffect(token)
            e3:SetType(EFFECT_TYPE_SINGLE)
            e3:SetCode(EFFECT_CHANGE_LEVEL)
            e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
            e3:SetRange(LOCATION_MZONE)
            e3:SetValue(0)
            token:RegisterEffect(e3)

            -- ATK 0
            local e4=Effect.CreateEffect(token)
            e4:SetType(EFFECT_TYPE_SINGLE)
            e4:SetCode(EFFECT_SET_ATTACK_FINAL)
            e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
            e4:SetRange(LOCATION_MZONE)
            e4:SetValue(0)
            token:RegisterEffect(e4)

            -- DEF 0
            local e5=Effect.CreateEffect(token)
            e5:SetType(EFFECT_TYPE_SINGLE)
            e5:SetCode(EFFECT_SET_DEFENSE_FINAL)
            e5:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
            e5:SetRange(LOCATION_MZONE)
            e5:SetValue(0)
            token:RegisterEffect(e5)

            -- Invocar el Token en posición de defensa boca arriba
            Duel.SpecialSummonStep(token,0,tp,tp,true,false,POS_FACEUP_DEFENSE)
        end
    end
    Duel.SpecialSummonComplete()
end