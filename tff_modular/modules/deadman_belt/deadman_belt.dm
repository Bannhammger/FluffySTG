/obj/item/clothing/suit/deadman_belt
	name = "dead man's belt"
	desc = "A bulky harness with a one-way clasp. Configure it in hand. Only someone else can release it."
	icon = 'icons/obj/clothing/suits/armor.dmi'
	worn_icon = 'icons/mob/clothing/suits/armor.dmi'
	icon_state = "syndievest"
	body_parts_covered = CHEST
	custom_materials = list(/datum/material/iron = SHEET_MATERIAL_AMOUNT * 7.5, /datum/material/glass = SHEET_MATERIAL_AMOUNT * 0.97)
	slot_flags = ITEM_SLOT_OCLOTHING
	equip_delay_self = 4 SECONDS
	equip_delay_other = 5 SECONDS
	strip_delay = 4 SECONDS
	actions_types = list(/datum/action/item_action/detonate_belt)
	var/mob/living/belt_wearer
	var/armed = FALSE
	var/auto_crit = FALSE
	var/detonated = FALSE

/obj/item/clothing/suit/deadman_belt/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ITEM_POST_EQUIPPED, PROC_REF(on_equip))
	RegisterSignal(src, COMSIG_ITEM_DROPPED, PROC_REF(on_drop))
	RegisterSignal(src, COMSIG_MOVABLE_POST_THROW, PROC_REF(on_throw))
	RegisterSignal(src, COMSIG_ATOM_INTEGRITY_CHANGED, PROC_REF(on_integrity_changed))

/obj/item/clothing/suit/deadman_belt/Destroy()
	release_wearer()
	return ..()

/obj/item/clothing/suit/deadman_belt/examine(mob/user)
	. = ..()
	if(!armed)
		. += span_notice("The safety is on.")
		return
	. += span_warning("It's armed. Removing, throwing or damaging it may set it off!")
	if(auto_crit)
		. += span_warning("It will detonate if the wearer enters critical condition.")
	if(belt_wearer && user != belt_wearer)
		. += span_notice("Select the outer suit in the strip menu to disarm it first.")

/obj/item/clothing/suit/deadman_belt/attack_self(mob/user, modifiers)
	if(belt_wearer || !user.is_holding(src))
		return
	var/choice = tgui_alert(user, "Choose a mode before fastening the belt.", name, list("Safe", "Manual", "Manual + crit"))
	if(!choice || QDELETED(src) || belt_wearer || !user.is_holding(src) || user.incapacitated)
		return
	armed = choice != "Safe"
	auto_crit = choice == "Manual + crit"
	user.log_message("set [src] to [choice].", LOG_GAME)
	to_chat(user, span_notice("Belt mode set to [choice]."))

/obj/item/clothing/suit/deadman_belt/proc/on_equip(obj/item/source, mob/living/user, slot)
	SIGNAL_HANDLER
	if(slot != ITEM_SLOT_OCLOTHING || !isliving(user) || belt_wearer)
		return
	belt_wearer = user
	ADD_TRAIT(src, TRAIT_NODROP, REF(src))
	playsound(src, 'sound/machines/click.ogg', 50, TRUE)
	if(armed && auto_crit)
		RegisterSignal(user, COMSIG_MOB_STATCHANGE, PROC_REF(on_stat_change))
		on_stat_change(user, user.stat)

/obj/item/clothing/suit/deadman_belt/proc/on_stat_change(mob/living/source, new_stat)
	SIGNAL_HANDLER
	if(new_stat == SOFT_CRIT || new_stat == HARD_CRIT)
		detonate()

/obj/item/clothing/suit/deadman_belt/proc/disarm()
	armed = FALSE
	auto_crit = FALSE
	if(belt_wearer)
		UnregisterSignal(belt_wearer, COMSIG_MOB_STATCHANGE)

/obj/item/clothing/suit/deadman_belt/proc/release_wearer()
	if(!belt_wearer)
		return
	UnregisterSignal(belt_wearer, COMSIG_MOB_STATCHANGE)
	belt_wearer = null
	REMOVE_TRAIT(src, TRAIT_NODROP, REF(src))

/obj/item/clothing/suit/deadman_belt/proc/on_drop(obj/item/source, mob/user)
	SIGNAL_HANDLER
	if(!belt_wearer)
		return
	release_wearer()
	if(armed && prob(50))
		detonate()

/obj/item/clothing/suit/deadman_belt/proc/on_throw()
	SIGNAL_HANDLER
	if(armed && prob(25))
		detonate()

/obj/item/clothing/suit/deadman_belt/proc/on_integrity_changed(atom/source, old_value, new_value)
	SIGNAL_HANDLER
	if(armed && new_value < old_value && prob(15))
		detonate()

/datum/action/item_action/detonate_belt
	name = "Detonate belt"
	desc = "Immediately detonate the armed belt you are wearing."

/obj/item/clothing/suit/deadman_belt/ui_action_click(mob/user, actiontype)
	if(user != belt_wearer)
		return
	if(!armed)
		balloon_alert(user, "safety on!")
		return
	detonate()

/obj/item/clothing/suit/deadman_belt/proc/detonate()
	if(!armed || detonated || QDELETED(src))
		return
	detonated = TRUE
	explosion(get_turf(src), devastation_range = -1, heavy_impact_range = 3, light_impact_range = 4, flash_range = 5, flame_range = -1, explosion_cause = src)
	QDEL_IN(src, 1)

/obj/item/clothing/suit/deadman_belt/canStrip(mob/stripper, mob/owner)
	if(!belt_wearer)
		return ..()
	return owner == belt_wearer && stripper != owner && !HAS_TRAIT_NOT_FROM(src, TRAIT_NODROP, REF(src))

/obj/item/clothing/suit/deadman_belt/doStrip(mob/stripper, mob/owner)
	if(!canStrip(stripper, owner))
		return FALSE
	// Only release our own lock for the standard strip transaction.
	REMOVE_TRAIT(src, TRAIT_NODROP, REF(src))
	. = ..()
	if(belt_wearer)
		ADD_TRAIT(src, TRAIT_NODROP, REF(src))

/datum/strippable_item/mob_item_slot/suit/start_unequip(atom/source, mob/user)
	var/obj/item/clothing/suit/deadman_belt/belt = get_item(source)
	if(!istype(belt))
		return ..()
	if(source == user || belt.belt_wearer != source)
		return FALSE
	if(belt.armed)
		var/choice = tgui_alert(user, "Removing the armed belt risks an explosion!", belt.name, list("Disarm", "Remove", "Cancel"))
		if(QDELETED(belt) || belt.belt_wearer != source || !user.Adjacent(source) || user.incapacitated)
			return FALSE
		if(choice == "Disarm")
			source.visible_message(span_warning("[user] starts disarming [belt] on [source]!"))
			if(do_after(user, 5 SECONDS, target = source, interaction_key = REF(belt)) && !QDELETED(belt) && belt.belt_wearer == source && user.Adjacent(source))
				belt.disarm()
				user.log_message("disarmed [belt] on [key_name(source)].", LOG_ATTACK)
				source.visible_message(span_notice("[user] disarms [belt] on [source]."))
			return FALSE
		if(choice != "Remove")
			return FALSE
	if(!istype(user.mind?.assigned_role, /datum/job/security_officer))
		if(!do_after(user, 4 SECONDS, target = source, interaction_key = REF(belt)))
			return FALSE
	if(QDELETED(belt) || belt.belt_wearer != source || !user.Adjacent(source))
		return FALSE
	return ..()

/datum/crafting_recipe/deadman_belt
	name = "Dead man's belt"
	result = /obj/item/clothing/suit/deadman_belt
	reqs = list(
		/obj/item/clothing/suit/armor = 1,
		/obj/item/grenade/iedcasing = 4,
		/obj/item/assembly/igniter = 1,
		/obj/item/assembly/signaler = 1,
	)
	unit_test_spawn_extras = list(/obj/item/clothing/suit/armor/vest = 1)
	steps = list("Use an armored vest, including bulletproof, reflector or frontier variants.")
	time = 15 SECONDS
	category = CAT_MISC
	crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_MUST_BE_LEARNED

/datum/crafting_recipe/deadman_belt/New()
	. = ..()
	// Several vests are siblings of /armor/vest. Exclude unrelated suits and coats.
	blacklist = subtypesof(/obj/item/clothing/suit/armor) - typesof(
		/obj/item/clothing/suit/armor/vest,
		/obj/item/clothing/suit/armor/bulletproof,
		/obj/item/clothing/suit/armor/laserproof,
		/obj/item/clothing/suit/armor/sf_hardened,
		/obj/item/clothing/suit/armor/sf_peacekeeper,
		/obj/item/clothing/suit/armor/sf_sacrificial,
		/obj/item/clothing/suit/armor/forging_plate_armor,
		/obj/item/clothing/suit/armor/abductor/astrum,
	)

/obj/item/book/granter/crafting_recipe/deadman_belt
	name = "The Last Laugh"
	desc = "A bootleg prop designer's memoir. The last chapter teaches you to craft a dead man's belt."
	icon_state = "book1"
	crafting_recipe_types = list(/datum/crafting_recipe/deadman_belt)
	remarks = list("The author thanks the stunt doubles...", "The reviews all say the ending is a blast.", "The sequel was cancelled.")

/datum/market_item/misc/deadman_belt_manual
	name = "The Last Laugh"
	desc = "A banned handbook on crafting a dead man's belt."
	item = /obj/item/book/granter/crafting_recipe/deadman_belt
	price_min = CARGO_CRATE_VALUE * 3
	price_max = CARGO_CRATE_VALUE * 5
	stock_max = 1
	availability_prob = 5
	restockable = FALSE

/// Limit the rare book roll to trash piles, leaving general maintenance loot alone.
/obj/structure/trash_pile/proc/pick_trash_loot()
	if(prob(1))
		return /obj/item/book/granter/crafting_recipe/deadman_belt
	return pick_weight(GLOB.maintenance_loot)

#ifdef UNIT_TESTS
/datum/unit_test/tff_deadman_belt
	var/blasts = 0

/datum/unit_test/tff_deadman_belt/proc/intercept_blast(turf/source, list/arguments)
	SIGNAL_HANDLER
	if(arguments[EXARG_KEY_DEV_RANGE] != -1 || arguments[EXARG_KEY_HEAVY_RANGE] != 3 || arguments[EXARG_KEY_LIGHT_RANGE] != 4 || arguments[EXARG_KEY_FLASH_RANGE] != 5 || arguments[EXARG_KEY_FLAME_RANGE] != -1)
		TEST_FAIL("Unexpected belt explosion ranges.")
	blasts++
	return COMSIG_CANCEL_EXPLOSION

/datum/unit_test/tff_deadman_belt/Run()
	var/mob/living/carbon/human/consistent/subject = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/consistent/helper = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/clothing/suit/deadman_belt/belt = allocate(/obj/item/clothing/suit/deadman_belt)
	RegisterSignal(get_turf(subject), COMSIG_ATOM_EXPLODE, PROC_REF(intercept_blast))
	belt.armed = TRUE
	belt.auto_crit = TRUE
	if(!subject.equip_to_slot_if_possible(belt, ITEM_SLOT_OCLOTHING, bypass_equip_delay_self = TRUE))
		return TEST_FAIL("Could not fasten belt.")
	if(subject.dropItemToGround(belt) || belt.canStrip(subject, subject) || !belt.canStrip(helper, subject))
		return TEST_FAIL("Incorrect strip permissions.")
	belt.disarm()
	belt.ui_action_click(subject)
	if(subject.dropItemToGround(belt) || !belt.doStrip(helper, subject) || belt.belt_wearer || blasts)
		return TEST_FAIL("Disarming should allow safe assisted removal only.")
	belt.armed = TRUE
	if(!subject.equip_to_slot_if_possible(belt, ITEM_SLOT_OCLOTHING, bypass_equip_delay_self = TRUE))
		return TEST_FAIL("Could not refasten belt.")
	subject.set_stat(SOFT_CRIT)
	if(blasts)
		return TEST_FAIL("Manual belt reacted to crit after reuse.")
	belt.disarm()
	belt.doStrip(helper, subject)
	subject.set_stat(STABLE)
	belt.armed = TRUE
	belt.auto_crit = TRUE
	subject.equip_to_slot_if_possible(belt, ITEM_SLOT_OCLOTHING, bypass_equip_delay_self = TRUE)
	subject.set_stat(HARD_CRIT)
	if(blasts != 1)
		return TEST_FAIL("Automatic mode did not fire on hard crit.")
	belt.ui_action_click(subject)
	if(blasts != 1)
		return TEST_FAIL("Expected one blast on crit, got [blasts].")
	var/obj/item/clothing/suit/deadman_belt/manual = allocate(/obj/item/clothing/suit/deadman_belt)
	manual.armed = TRUE
	helper.equip_to_slot_if_possible(manual, ITEM_SLOT_OCLOTHING, bypass_equip_delay_self = TRUE)
	manual.ui_action_click(subject)
	if(blasts != 1)
		return TEST_FAIL("A bystander triggered the manual action.")
	manual.ui_action_click(helper)
	if(blasts != 2)
		TEST_FAIL("The wearer could not trigger the manual action.")
#endif
