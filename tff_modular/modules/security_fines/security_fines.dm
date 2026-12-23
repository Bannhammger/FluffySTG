#include "tff_modular\modules\security_fines\security_fines_program.dm"

/datum/crime/citation
	var/datum/bank_account/issuer_account

/datum/crime/citation/New(name = "Citation", details = "No details provided.", author = "Anonymous", fine = 0)
	. = ..()
	if(isliving(author))
		var/mob/living/issuer = author
		issuer_account = issuer.get_idcard(TRUE)?.registered_account

/datum/crime/citation/proc/pay_fine(amount)
	if(amount <= 0 || fine <= 0)
		return FALSE

	var/amount_paid = min(amount, fine)
	var/issuer_share = round((paid + amount_paid) * 0.3) - round(paid * 0.3)
	if(issuer_account && issuer_share > 0)
		var/datum/bank_account/security_account = SSeconomy.get_dep_account(ACCOUNT_SEC)
		if(!security_account || !security_account.adjust_money(-issuer_share, "Security fine commission"))
			return FALSE
		if(!issuer_account.adjust_money(issuer_share, "Security fine commission"))
			security_account.adjust_money(issuer_share, "Security fine commission refund")
			return FALSE

	paid += amount_paid
	fine -= amount_paid
	return TRUE

/datum/computer_file/program/security_fines/can_issue_fine(mob/user)
	if(HAS_SILICON_ACCESS(user))
		return TRUE

	var/obj/item/card/id/id_card = computer?.stored_id
	if(!id_card)
		return FALSE

	var/list/access = id_card.GetAccess()
	return ACCESS_SECURITY in access || ACCESS_COMMAND in access

/obj/item/modular_computer/pda/install_default_programs()
	. = ..()
	if(!has_pda_programs || find_file_by_name("securityfines"))
		return

	var/datum/computer_file/program/security_fines/fines_app = new
	if(!store_file(fines_app))
		qdel(fines_app)
		stack_trace("Unable to install the Security Fines PDA program.")
