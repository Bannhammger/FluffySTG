// Applied after ammunition, gun condition and attachment modifiers.
#define TFF_GUN_PROJECTILE_SPEED_MULTIPLIER 1.25

/obj/item/gun/Initialize(mapload)
	. = ..()
	if(. != INITIALIZE_HINT_QDEL)
		RegisterSignal(src, COMSIG_PROJECTILE_BEFORE_FIRE, PROC_REF(tff_boost_projectile_speed))

/// Only guns receive this signal handler. Natural ranged attacks can share the same projectile types.
/obj/item/gun/proc/tff_boost_projectile_speed(datum/source, obj/projectile/shot)
	SIGNAL_HANDLER
	var/mob/living/shooter = shot.firer
	if(!istype(shooter) || !shooter.client || isanimal_or_basicmob(shooter) || shot.hitscan)
		return
	shot.speed *= TFF_GUN_PROJECTILE_SPEED_MULTIPLIER

#undef TFF_GUN_PROJECTILE_SPEED_MULTIPLIER
