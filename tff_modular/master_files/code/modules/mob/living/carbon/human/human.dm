/mob/living/carbon/human/fully_heal(heal_flags = HEAL_ALL)
	if((heal_flags & HEAL_RESTRAINTS) && istype(legcuffed, /obj/item/restraints/legcuffs/gas_placeholder))
		QDEL_NULL(handcuffed)
		heal_flags &= ~HEAL_RESTRAINTS
	return ..(heal_flags)
