/datum/computer_file/program/security_fines
	filename = "securityfines"
	filedesc = "Security Fines"
	downloader_category = PROGRAM_CATEGORY_SECURITY
	extended_desc = "Issue and pay security fines through crew records."
	program_open_overlay = "generic"
	program_icon = "receipt"
	size = 2
	tgui_id = "NtosSecurityFines"
	can_run_on_flags = PROGRAM_PDA
	program_flags = PROGRAM_ON_NTNET_STORE | PROGRAM_REQUIRES_NTNET
	download_access = list(ACCESS_SECURITY)

	var/datum/record/crew/selected_target

/datum/computer_file/program/security_fines/ui_data(mob/user)
	var/list/data = list()
	var/obj/item/card/id/id_card = computer.stored_id
	var/datum/record/crew/owner_record = find_record(id_card?.registered_name)
	var/datum/bank_account/account = id_card?.registered_account
	var/list/fines = list()

	if(owner_record)
		for(var/datum/crime/citation/citation as anything in owner_record.citations)
			if(!citation.valid || citation.fine <= 0)
				continue

			fines += list(list(
				"ref" = REF(citation),
				"name" = citation.name,
				"details" = citation.details,
				"author" = citation.author,
				"time" = citation.time,
				"amount" = citation.fine,
			))

	data["fines"] = fines
	data["has_id"] = !!id_card
	data["owner_name"] = owner_record?.name
	data["balance"] = account?.account_balance
	data["max_fine"] = CONFIG_GET(number/maxfine)
	data["can_issue"] = can_issue_fine(user)

	if(selected_target in GLOB.manifest.general)
		data["selected_target"] = list(
			"ref" = REF(selected_target),
			"name" = selected_target.name,
		)
	else
		selected_target = null
		data["selected_target"] = null
	return data

/datum/computer_file/program/security_fines/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	var/mob/user = ui.user
	switch(action)
		if("issue_fine")
			if(!can_issue_fine(user))
				return FALSE

			var/datum/record/crew/target = locate(params["crew_ref"]) in GLOB.manifest.general
			if(!target)
				return FALSE

			var/fine_name = strip_html_full(params["name"], 24)
			var/fine_details = strip_html_full(params["details"], MAX_MESSAGE_LEN)
			var/fine_amount = params["amount"]
			if(!fine_name || !isnum(fine_amount) || fine_amount <= 0 || fine_amount > CONFIG_GET(number/maxfine))
				to_chat(user, span_warning("Invalid fine. Check the article and amount."))
				return FALSE
			fine_amount = round(fine_amount)
			if(fine_amount <= 0)
				to_chat(user, span_warning("Fine amount must be at least one credit."))
				return FALSE

			var/contents = {"<center><h2>SECURITY FINE</h2></center><br>
				<b>Issued to:</b> [target.name]<br>
				<b>Article:</b> [fine_name]<br>
				<b>Amount:</b> [fine_amount] [MONEY_NAME]<br>
				<b>Officer:</b> [user.real_name]<br>
				<b>Officer's note:</b> [fine_details || "None"]<br>
				<b>Issued:</b> [round_timestamp()]"}
			if(!computer.print_text(contents, "Security fine - [target.name]"))
				to_chat(user, span_warning("The fine was not issued: the PDA printer is out of paper."))
				return FALSE

			var/datum/crime/citation/citation = new(
				name = fine_name,
				details = fine_details,
				author = user,
				fine = round(fine_amount),
			)
			target.citations += citation
			citation.alert_owner(user, computer, target.name, "You have been issued a [citation.fine][MONEY_SYMBOL] fine for [citation.name]. Pay it using the Security Fines PDA app.")
			investigate_log("New Citation: <strong>[fine_name]</strong> Fine: [citation.fine] | Added to [target.name] by [key_name(user)]", INVESTIGATE_RECORDS)
			SSblackbox.ReportCitation(REF(citation), user.ckey, user.real_name, target.name, fine_name, fine_details, citation.fine)
			selected_target = null
			computer.update_tablet_open_uis(user)
			return TRUE

		if("pay_fine")
			var/obj/item/card/id/id_card = computer.stored_id
			var/datum/record/crew/owner_record = find_record(id_card?.registered_name)
			if(!owner_record)
				to_chat(user, span_warning("Insert the fined crew member's ID to pay their fine."))
				return FALSE

			var/datum/crime/citation/citation = locate(params["fine_ref"]) in owner_record.citations
			if(!citation?.valid || citation.fine <= 0)
				return FALSE

			var/datum/bank_account/account = id_card?.registered_account
			var/datum/bank_account/security_account = SSeconomy.get_dep_account(ACCOUNT_SEC)
			if(!account || !security_account)
				to_chat(user, span_warning("Unable to access the required bank account."))
				return FALSE

			var/amount = citation.fine
			if(!account.has_money(amount))
				to_chat(user, span_warning("Insufficient funds to pay this fine."))
				return FALSE
			if(!account.adjust_money(-amount, "Paid fine for [owner_record.name]"))
				to_chat(user, span_warning("Fine payment failed."))
				return FALSE
			if(!security_account.adjust_money(amount, "Security fine payment"))
				account.adjust_money(amount, "Security fine payment refund")
				to_chat(user, span_warning("Fine payment failed. Your account has been refunded."))
				return FALSE

			if(!citation.pay_fine(amount))
				security_account.adjust_money(-amount, "Refund for failed security fine payment")
				account.adjust_money(amount, "Security fine payment refund")
				to_chat(user, span_warning("Fine payment failed. Your account has been refunded."))
				return FALSE
			SSblackbox.record_feedback("amount", "credits_transferred", amount)
			SSblackbox.ReportCitation(REF(citation), paid = amount)
			account.bank_card_talk("You have paid [amount][MONEY_SYMBOL] towards [owner_record.name]'s fine.")
			log_econ("[amount][MONEY_SYMBOL] was transferred from [user]'s account to [owner_record.name]'s security fine")

			if(citation.fine <= 0)
				citation.valid = FALSE
				citation.alert_owner(user, computer, owner_record.name, "One of your outstanding fines has been completely paid.")
			return TRUE

/datum/computer_file/program/security_fines/proc/can_issue_fine(mob/user)
	if(HAS_SILICON_ACCESS(user))
		return TRUE

	var/obj/item/card/id/id_card = computer?.stored_id
	if(!id_card)
		return FALSE

	var/list/access = id_card.GetAccess()
	return ACCESS_SECURITY in access || ACCESS_FLAG_COMMAND in access

/datum/computer_file/program/security_fines/tap(atom/tapped_atom, mob/living/user, list/modifiers)
	if(!can_issue_fine(user) || !isliving(tapped_atom))
		return FALSE

	var/mob/living/target = tapped_atom
	var/datum/record/crew/target_record = find_record(target.real_name)
	if(!target_record)
		computer.balloon_alert(user, "no crew record found")
		return TRUE

	selected_target = target_record
	computer.update_tablet_open_uis(user)
	return TRUE
