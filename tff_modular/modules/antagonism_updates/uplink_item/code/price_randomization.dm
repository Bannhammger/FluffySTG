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

/datum/uplink_item/proc/get_discount_sale_cost(datum/uplink_category/sale_category, discount)
	var/base_cost = initial(cost)
	if(sale_category != /datum/uplink_category/discounts)
		return max(round(cost * (1 - discount)), 1)

	var/list/price_range = get_price_randomization_range()
	if(!price_range)
		return max(round(cost * (1 - discount)), 1)

	var/randomized_cost = max(round(base_cost * rand(price_range[1], price_range[2]) / 100), 1)
	if(randomized_cost > base_cost)
		return base_cost
	if(randomized_cost < base_cost)
		return randomized_cost
	return max(round(randomized_cost * (1 - discount)), 1)
