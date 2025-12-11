transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+C:/pbl3quartus {C:/pbl3quartus/DFF_simples.v}
vlog -vlog01compat -work work +incdir+C:/pbl3quartus {C:/pbl3quartus/DivisorFreq.v}
vlog -vlog01compat -work work +incdir+C:/pbl3quartus {C:/pbl3quartus/sistema_vinhovasf_top.v}

