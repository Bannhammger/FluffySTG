#include "tff_modular\modules\security_fines\security_fines.dm"

/datum/computer_file/program/department_order/can_see_pack(datum/supply_pack/to_check)
	. = ..()
	if(to_check.not_dept_order)
		return FALSE
