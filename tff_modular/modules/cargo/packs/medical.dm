/datum/supply_pack/medical/advanced_packs
	name = "Advanced Mesh and Sutures Crate"
	desc = "Contains some advanced regenerative mesh and medicated sutures."
	cost = CARGO_CRATE_VALUE * 4
	access = ACCESS_MEDICAL
	contains = list(
		/obj/item/stack/medical/suture/medicated = 3,
		/obj/item/stack/medical/mesh/advanced = 3,
	)
	crate_name = "medical crate"
	crate_type = /obj/structure/closet/crate/deforest

/datum/supply_pack/medical/afad
	name = "AFAD"
	desc = "Contains AFAD"
	cost = CARGO_CRATE_VALUE * 3
	access = ACCESS_MEDICAL
	contains = list(
		/obj/item/gun/medbeam/afad
	)
	crate_name = "medical crate"
	crate_type = /obj/structure/closet/crate/deforest

/datum/supply_pack/medical/advanced_surgical_tools
	name = "Advanced Surgical Tools Crate"
	desc = "Contains an advanced health analyzer, scalpel, retractor, cautery, and blood filter."
	cost = CARGO_CRATE_VALUE * 8
	access = ACCESS_MEDICAL
	contains = list(
		/obj/item/healthanalyzer/advanced,
		/obj/item/scalpel/advanced,
		/obj/item/retractor/advanced,
		/obj/item/cautery/advanced,
		/obj/item/blood_filter/advanced,
	)
	crate_name = "advanced surgical tools crate"
	crate_type = /obj/structure/closet/crate/deforest

/datum/supply_pack/medical/anesthetics
	desc = "Contains morphine bottles, breath masks, and anesthetic tanks. Requires Medical Access to open."
	contains = list(
		/obj/item/reagent_containers/cup/bottle/morphine = 2,
		/obj/item/clothing/mask/breath = 2,
		/obj/item/tank/internals/anesthetic = 2,
	)

/datum/supply_pack/medical/compact_defib
	order_flags = ORDER_INVISIBLE

/datum/supply_pack/security/armory/battle_rifle
	contains = list(/obj/item/gun/ballistic/automatic/battle_rifle = 3)

/datum/supply_pack/security/armory/br_mag
	order_flags = ORDER_INVISIBLE

/datum/supply_pack/misc/painting
	contains = list(
		/obj/structure/easel = 2,
		/obj/item/storage/crayons = 2,
		/obj/item/toy/crayon/white = 2,
		/obj/item/toy/crayon/rainbow = 2,
		/obj/item/stack/sheet/cloth/ten = 2,
	)

/datum/supply_pack/service/buildabar
	desc = "Contains parts, materials, and basic bartending supplies, including drinking glasses."
	contains = list(
		/obj/item/storage/box/drinkingglasses = 2,
		/obj/item/storage/part_replacer/cargo,
		/obj/item/stack/sheet/iron/ten,
		/obj/item/stack/sheet/iron/five,
		/obj/item/stock_parts/power_store/cell/high = 2,
		/obj/item/stack/cable_coil,
		/obj/item/book/manual/wiki/barman_recipes,
	)

/datum/supply_pack/service/hydrohelper
	order_flags = ORDER_INVISIBLE

/datum/supply_pack/service/lamplight
	desc = "Contains four lamps to brighten up the station."
	contains = list(
		/obj/item/flashlight/lamp = 2,
		/obj/item/flashlight/lamp/green = 2,
	)
