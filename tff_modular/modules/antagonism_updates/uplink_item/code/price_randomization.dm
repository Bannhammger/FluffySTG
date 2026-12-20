/datum/uplink_category
	/// Minimum and maximum randomized uplink price, as a percentage of the item's base cost.
	var/price_randomization_min = 70
	var/price_randomization_max = 140

/datum/uplink_item
	/// Optional item-specific overrides for the category's randomized price range.
	var/price_randomization_min = null
	var/price_randomization_max = null

/datum/uplink_item/proc/get_price_randomization_range()
	var/minimum = price_randomization_min
	var/maximum = price_randomization_max
	if(isnull(minimum) && isnull(maximum))
		if(!category)
			return
		var/datum/uplink_category/price_category = new category()
		minimum = price_category.price_randomization_min
		maximum = price_category.price_randomization_max
		qdel(price_category)

	if(isnull(minimum) || isnull(maximum) || minimum < 1 || maximum < minimum)
		return
	return list(minimum, maximum)

/proc/create_uplink_sales(num, datum/uplink_category/category, limited_stock, list/sale_items)
	var/list/sales = list()
	var/list/per_category = list()

	for (var/datum/uplink_item/possible_sale as anything in sale_items)
		if (!(possible_sale.category in per_category))
			per_category[possible_sale.category] = list()
		per_category[possible_sale.category] += possible_sale

	for (var/i in 1 to min(length(per_category), num))
		var/datum/uplink_category/item_category = pick(per_category)
		var/datum/uplink_item/taken_item = pick(per_category[item_category])
		per_category -= item_category
		var/datum/uplink_item/uplink_item = new taken_item.type()
		var/base_cost = initial(uplink_item.cost)
		var/list/price_range
		if(category == /datum/uplink_category/discounts)
			price_range = uplink_item.get_price_randomization_range()
		if(price_range)
			uplink_item.cost = max(round(base_cost * rand(price_range[1], price_range[2]) / 100), 1)

		var/price_before_discount = uplink_item.cost
		var/price_was_randomized = price_before_discount != base_cost
		var/discount = uplink_item.get_discount()
		var/static/list/disclaimer = list(
			"Void where prohibited.",
			"Not recommended for children.",
			"Contains small parts.",
			"Check local laws for legality in region.",
			"Do not taunt.",
			"Not responsible for direct, indirect, incidental or consequential damages resulting from any defect, error or failure to perform.",
			"Keep away from fire or flames.",
			"Product is provided \"as is\" without any implied or expressed warranties.",
			"As seen on TV.",
			"For recreational use only.",
			"Use only as directed.",
			"16% sales tax will be charged for orders originating within Space Nebraska.",
		)

		// We want to limit the purchase amount of some items without adjusting the pricing.
		if (uplink_item.limited_discount_stock > 0)
			uplink_item.limited_stock = uplink_item.limited_discount_stock

		// If stock limited is passed into the function, we'll override everything.
		if (limited_stock > 0)
			uplink_item.limited_stock = limited_stock

		if(uplink_item.cost >= 20) // Tough love for nuke ops.
			discount *= 0.5

		if(price_was_randomized && price_before_discount > base_cost)
			uplink_item.cost = base_cost
		else if(!price_was_randomized)
			uplink_item.cost = max(round(uplink_item.cost * (1 - discount)), 1)

		uplink_item.stock_key = WEAKREF(uplink_item)
		uplink_item.category = category
		var/discount_percent = round((price_before_discount - uplink_item.cost) / price_before_discount * 100)
		if(price_was_randomized && !discount_percent)
			uplink_item.name += " (Randomized price)"
		else
			uplink_item.name += " ([discount_percent]% off!)"
		uplink_item.desc += " Normally costs [price_before_discount] TC."
		if(price_was_randomized)
			uplink_item.desc += " Base price: [base_cost] TC."
		uplink_item.desc += " All sales final. [pick(disclaimer)]"
		uplink_item.item = taken_item.item
		uplink_item.discounted = TRUE

		sales += uplink_item
	return sales
