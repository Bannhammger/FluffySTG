/* Includes:
/datum/uplink_category/ammo
/datum/uplink_item/ammo
*/

// LOW COST
/datum/uplink_item/ammo/toydarts
	purchasable_from = NONE //unnecessary

/datum/uplink_item/ammo/pistol
	cost = /datum/uplink_item/low_cost/ammunition::cost
//	cost = 2

/datum/uplink_item/ammo/pistolap
	cost = /datum/uplink_item/low_cost/ammunition::cost
//	cost = 2

/datum/uplink_item/ammo/pistolhp
	cost = /datum/uplink_item/low_cost/ammunition::cost
//	cost = 3

/datum/uplink_item/ammo/pistolfire
	cost = /datum/uplink_item/low_cost/ammunition::cost
//	cost = 2

/datum/uplink_item/ammo/revolver
	cost = /datum/uplink_item/low_cost/ammunition::cost
//	cost = 4

/datum/uplink_item/ammo/milspec_buck
	cost = /datum/uplink_item/high_cost/ammunition::cost
	limited_stock = 3
	stock_key = "milspec_shotgun_ammo"

/datum/uplink_item/ammo/milspec_slugs
	cost = /datum/uplink_item/high_cost/ammunition::cost
	limited_stock = 3
	stock_key = "milspec_shotgun_ammo"

// MEDIUM COST


// HIGH COST
