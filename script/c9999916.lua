-- Champiñon Torre Goomba (ID: 9999916)
-- Monstruo de Fusión de Efecto - Nivel 6 - DARK - Bestia - 2500/2000
-- Arquetipos: Champiñon (0x0d96) y Ejército (0x0ed5)
local s,id=GetID()

function s.initial_effect(c)
    -- Procedimiento de Invocación por Fusión:
    -- 3 copias de "Champiñon Goomba" (9999914)
    Fusion.AddProcMixN(c,true,true,9999914,3)

    -- Efecto: Una vez por turno, si esta carta está en el Cementerio:
    -- puedes Invocarla de Modo Especial, pero su ATK/DEF se convierten en 1000.
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_GRAVE)
    e1:SetCountLimit(1,id) -- HOPT: solo una vez por turno con el nombre de esta carta
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)
end

-- Target del efecto de Invocación Especial desde el Cementerio
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

-- Operación: Invocar de Modo Especial y establecer ATK/DEF a 1000
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
        -- ATK pasa a ser 1000 mientras esté en el campo
        local e1=Effect.CreateEffect(c)
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetCode(EFFECT_SET_ATTACK_FINAL)
        e1:SetValue(1000)
        e1:SetReset(RESET_EVENT+RESETS_STANDARD)
        c:RegisterEffect(e1)

        -- DEF pasa a ser 1000 mientras esté en el campo
        local e2=Effect.CreateEffect(c)
        e2:SetType(EFFECT_TYPE_SINGLE)
        e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
        e2:SetValue(1000)
        e2:SetReset(RESET_EVENT+RESETS_STANDARD)
        c:RegisterEffect(e2)
    end
end