/// A vote singleton may be reused after the admin option changes.
/datum/unit_test/tff_intensity_choices/Run()
	var/datum/vote/shift_intensity/vote = allocate(/datum/vote/shift_intensity)
	var/original = SSshift_intensity.enable_hell_shift
	SSshift_intensity.enable_hell_shift = TRUE
	vote.create_vote()
	var/offered = (ROUND_TOTALLY_HELL_SHIFT_STRING in vote.choices)
	vote.reset()
	SSshift_intensity.enable_hell_shift = FALSE
	vote.create_vote()
	SSshift_intensity.enable_hell_shift = original
	TEST_ASSERT(offered, "Hell was not offered when enabled")
	TEST_ASSERT(!(ROUND_TOTALLY_HELL_SHIFT_STRING in vote.choices), "Disabled option persisted across votes")
	TEST_ASSERT_EQUAL(length(vote.default_choices), 3, "Vote defaults changed")

/// A different toy on the same tile must not obscure the linked partner.
/datum/unit_test/tff_plush_pair/Run()
	allocate(/obj/item/toy/plush/tff/soulmates/howe)
	var/obj/item/toy/plush/tff/soulmates/first = allocate(/obj/item/toy/plush/tff/soulmates/junnia)
	var/obj/item/toy/plush/tff/soulmates/second = allocate(/obj/item/toy/plush/tff/soulmates/howe)
	first.bindedsoul = second
	second.bindedsoul = first
	first.check_the_mate()
	TEST_ASSERT_EQUAL(first.icon_state, first.happy_icon_state, "First toy did not recognize partner")
	TEST_ASSERT_EQUAL(second.icon_state, second.happy_icon_state, "Partner did not react")
	second.forceMove(run_loc_floor_top_right)
	TEST_ASSERT_EQUAL(first.icon_state, first.depressed_icon_state, "First toy stayed happy after separation")
	TEST_ASSERT_EQUAL(second.icon_state, second.depressed_icon_state, "Moved toy stayed happy after separation")

/// The leg placeholder should not affect ordinary cuffs or their removal.
/datum/unit_test/tff_nabber_restraints/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human/consistent)
	wearer.set_species(/datum/species/nabber)
	var/obj/item/tail = wearer.legcuffed
	TEST_ASSERT(istype(tail, /obj/item/restraints/legcuffs/gas_placeholder), "Missing tail placeholder")
	var/obj/item/cuffs = allocate(/obj/item/restraints/handcuffs, wearer)
	wearer.set_handcuffed(cuffs)
	TEST_ASSERT(SEND_SIGNAL(wearer, COMSIG_MOB_REMOVING_CUFFS, tail) & COMSIG_MOB_BLOCK_CUFF_REMOVAL, "Tail can be removed")
	TEST_ASSERT(!(SEND_SIGNAL(wearer, COMSIG_MOB_REMOVING_CUFFS, cuffs) & COMSIG_MOB_BLOCK_CUFF_REMOVAL), "Handcuffs blocked by tail")
	wearer.fully_heal(HEAL_RESTRAINTS)
	TEST_ASSERT_NULL(wearer.handcuffed, "Healing left the handcuffs on")
	TEST_ASSERT_EQUAL(wearer.legcuffed, tail, "Healing removed the tail")

/datum/unit_test/tff_nabber_quirks/Run()
	for(var/quirk_type in list(/datum/quirk/clumsy, /datum/quirk/item_quirk/breather/water_breather, /datum/quirk/water_breathing_old))
		var/datum/quirk/prototype = SSquirks.quirk_prototypes[quirk_type]
		TEST_ASSERT_NOTNULL(prototype, "Missing quirk prototype [quirk_type]")
		TEST_ASSERT(!prototype.can_select_for_species(/datum/species/nabber), "Nabber offered [quirk_type]")

/datum/unit_test/tff_syndimaid_layering/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/uniform = allocate(/obj/item/clothing/under/syndicate/nova/maid/armored)
	var/obj/item/gloves = allocate(/obj/item/clothing/gloves/combat)
	wearer.equip_to_slot_if_possible(uniform, ITEM_SLOT_ICLOTHING)
	wearer.equip_to_slot_if_possible(gloves, ITEM_SLOT_GLOVES)
	TEST_ASSERT_EQUAL(wearer.w_uniform, uniform, "Failed to equip armored uniform")
	TEST_ASSERT_EQUAL(wearer.gloves, gloves, "Failed to equip gloves")
	wearer.dropItemToGround(gloves)
	var/obj/item/suit = allocate(/obj/item/clothing/suit/armor/vest)
	wearer.equip_to_slot_if_possible(suit, ITEM_SLOT_OCLOTHING)
	TEST_ASSERT_NULL(wearer.wear_suit, "Removing gloves allowed a second armor layer")
	wearer.dropItemToGround(uniform)
	wearer.equip_to_slot_if_possible(suit, ITEM_SLOT_OCLOTHING)
	TEST_ASSERT_EQUAL(wearer.wear_suit, suit, "Removing the uniform left the armor restriction active")
