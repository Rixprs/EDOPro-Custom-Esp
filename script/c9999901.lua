local s,id=GetID()
function s.initial_effect(c)
	-- Activación
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
end
-- Selecciona todos los monstruos que controla el rival
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(
			Card.IsMonster,
			tp,
			0,
			LOCATION_MZONE,
			1,
			nil
		)
	end
	local g=Duel.GetMatchingGroup(
		Card.IsMonster,
		tp,
		0,
		LOCATION_MZONE,
		nil
	)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
-- Destruye los monstruos del campo rival
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(
		Card.IsMonster,
		tp,
		0,
		LOCATION_MZONE,
		nil
	)
	if #g>0 then
		Duel.Destroy(g,REASON_EFFECT)
	end
end
