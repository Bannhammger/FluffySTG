/datum/controller/subsystem/economy
	/// The bounty modifier value to restore after a temporary zero-reward override.
	var/bounty_modifier_before_secrets_override

/datum/secrets_menu/proc/handle_economy_secrets_action(action)
	switch(action)
		if("cargo_price_modifier")
			return set_cargo_price_modifier()

		if("bounty_cube_controls")
			return set_bounty_cube_modifier()

	return TRUE

/datum/secrets_menu/proc/set_cargo_price_modifier()
	var/new_modifier = tgui_input_number(
		usr,
		"Enter a cargo price multiplier. 1 = normal prices, 0 = free, 2 = double prices.",
		"Cargo Prices",
		default = SSeconomy.pack_price_modifier,
		max_value = 10,
		min_value = 0,
		round_value = FALSE
	)
	if(isnull(new_modifier))
		return TRUE

	SSeconomy.pack_price_modifier = new_modifier
	for(var/obj/machinery/computer/cargo/cargo_console as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/cargo))
		cargo_console.update_static_data_for_all_viewers()

	var/display_modifier = round(new_modifier * 100, 0.01)
	message_admins("[key_name_admin(holder)] changed cargo prices to [display_modifier]% of normal.")
	log_admin("[key_name(holder)] changed cargo prices to [display_modifier]% of normal.")
	return TRUE

/datum/secrets_menu/proc/set_bounty_cube_modifier()
	var/choice = tgui_alert(
		usr,
		"Set civilian bounty cube rewards to 0 or restore the previous reward modifier.",
		"Bounty Cubes",
		list("Set Rewards to 0", "Restore Rewards", "Cancel")
	)
	switch(choice)
		if("Set Rewards to 0")
			if(isnull(SSeconomy.bounty_modifier_before_secrets_override))
				SSeconomy.bounty_modifier_before_secrets_override = SSeconomy.bounty_modifier
			SSeconomy.bounty_modifier = 0
			message_admins("[key_name_admin(holder)] set bounty cube rewards to 0.")
			log_admin("[key_name(holder)] set bounty cube rewards to 0.")
		if("Restore Rewards")
			if(!isnull(SSeconomy.bounty_modifier_before_secrets_override))
				SSeconomy.bounty_modifier = SSeconomy.bounty_modifier_before_secrets_override
				SSeconomy.bounty_modifier_before_secrets_override = null
				message_admins("[key_name_admin(holder)] restored the previous bounty reward modifier.")
				log_admin("[key_name(holder)] restored the previous bounty reward modifier.")
			else
				to_chat(usr, span_notice("Bounty cube rewards are not currently overridden."))
	return TRUE
