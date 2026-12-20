/* Includes:
/datum/uplink_category/dangerous
/datum/uplink_item/dangerous
*/

// LOW COST
/datum/uplink_item/dangerous/foampistol
	cost = 1
//	cost = 6

/datum/uplink_item/dangerous/pistol
	cost = /datum/uplink_item/low_cost/weaponry::cost
//	cost = 7

/datum/uplink_item/dangerous/revolver
	cost = /datum/uplink_item/low_cost/weaponry::cost
//	cost = 13

/datum/uplink_item/dangerous/sword
	cost = /datum/uplink_item/low_cost/weaponry::cost
//	cost = 6

/datum/uplink_item/dangerous/powerfist
	cost = /datum/uplink_item/low_cost/weaponry::cost
//	cost = 6

/datum/uplink_item/dangerous/cat
	purchasable_from = NONE //low roleplay


// MEDIUM COST
/datum/uplink_item/dangerous/rapid
	cost = /datum/uplink_item/medium_cost/weaponry::cost
//	cost = 8

/datum/uplink_item/dangerous/guardian
	cost = /datum/uplink_item/medium_cost/weaponry::cost
//	cost = 18

/datum/uplink_item/dangerous/aps_traitor
	cost = /datum/uplink_item/low_cost/weaponry::cost

/datum/uplink_item/dangerous/shotgun_traitor
	item = /obj/item/gun/ballistic/shotgun/bulldog/standard_buckshot
	population_minimum = 40

/datum/uplink_item/dangerous/eshield
	cost = /datum/uplink_item/medium_cost::cost

/datum/uplink_item/dangerous/katana
	cost = /datum/uplink_item/medium_cost::cost

/datum/uplink_item/dangerous/wylom
	cost = /datum/uplink_item/low_medium_cost/weaponry::cost

/datum/uplink_item/dangerous/sol_rifle
	cost = /datum/uplink_item/low_medium_cost/weaponry::cost

/datum/uplink_item/dangerous/shitzu
	cost = /datum/uplink_item/medium_cost/weaponry::cost

/datum/uplink_item/dangerous/hook_shotgun
	cost = /datum/uplink_item/medium_cost/weaponry::cost


// HIGH COST
/datum/uplink_item/dangerous/doublesword
	cost = /datum/uplink_item/high_cost/weaponry::cost
//	cost = 13
