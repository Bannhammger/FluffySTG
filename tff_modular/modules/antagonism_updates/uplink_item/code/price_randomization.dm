/datum/uplink_category
	/// Minimum and maximum randomized uplink price, as a percentage of the item's base cost.
	var/price_randomization_min = 70
	var/price_randomization_max = 140

/datum/uplink_item
	/// Optional item-specific overrides for the category's randomized price range.
	var/price_randomization_min = null
	var/price_randomization_max = null
	/// Marks per-uplink item copies whose randomized price replaces the shared catalog entry.
	var/randomized_price = FALSE
	/// Base price before randomization for per-uplink item copies.
	var/randomized_price_base_cost = null

/datum/uplink_item/proc/get_price_randomization_range()
	var/minimum = price_randomization_min
	var/maximum = price_randomization_max
	if(category && (isnull(minimum) || isnull(maximum)))
		var/datum/uplink_category/price_category = new category()
		if(isnull(minimum))
			minimum = price_category.price_randomization_min
		if(isnull(maximum))
			maximum = price_category.price_randomization_max
		qdel(price_category)

	if(isnull(minimum) || isnull(maximum) || minimum < 1 || maximum < minimum)
		return
	return list(minimum, maximum)

/datum/uplink_item/proc/get_randomized_price()
	var/list/price_range = get_price_randomization_range()
	if(!price_range)
		return cost
	return max(round(cost * rand(price_range[1], price_range[2]) / 100), 1)

/datum/uplink_item/proc/get_discount_sale_cost(datum/uplink_category/sale_category, discount, base_cost)
	if(sale_category != /datum/uplink_category/discounts)
		return max(round(cost * (1 - discount)), 1)

	var/list/price_range = get_price_randomization_range()
	if(!price_range)
		return max(round(cost * (1 - discount)), 1)

	var/randomized_cost = cost
	if(randomized_cost > base_cost)
		return base_cost
	if(randomized_cost < base_cost)
		return randomized_cost
	return max(round(randomized_cost * (1 - discount)), 1)

/datum/uplink_handler/proc/add_randomized_traitor_inventory()
	if(uplink_flag != UPLINK_TRAITORS)
		return list()

	var/list/randomized_types = list()
	var/list/randomized_inventory = list()
	for(var/datum/uplink_item/existing_item as anything in extra_purchasable)
		if(existing_item.randomized_price)
			randomized_types += existing_item.type

	for(var/datum/uplink_item/base_item as anything in SStraitor.uplink_items)
		if(!base_item.item || base_item.cost <= 0 || base_item.cost_override_string || !(base_item.purchasable_from & uplink_flag))
			continue
		if(!base_item.get_price_randomization_range())
			continue
		if(base_item.type in randomized_types)
			continue
		if(length(base_item.restricted_roles) && !(assigned_role in base_item.restricted_roles))
			continue
		if(length(base_item.restricted_species) && !(assigned_species in base_item.restricted_species))
			continue

		var/datum/uplink_item/randomized_item = new base_item.type()
		randomized_item.randomized_price_base_cost = base_item.cost
		randomized_item.cost = base_item.get_randomized_price()
		randomized_item.stock_key = base_item.stock_key
		randomized_item.randomized_price = TRUE
		extra_purchasable += randomized_item
		randomized_inventory += randomized_item
		randomized_types += randomized_item.type

	return randomized_inventory
