transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+/home/aluno/Documentos/pbl {/home/aluno/Documentos/pbl/sistema_vinhovasf_top.v}
vlog -vlog01compat -work work +incdir+/home/aluno/Documentos/pbl {/home/aluno/Documentos/pbl/DivisorFreq_TEST.v}
vlog -vlog01compat -work work +incdir+/home/aluno/Documentos/pbl {/home/aluno/Documentos/pbl/DFF_simples_reset.v}
vlog -vlog01compat -work work +incdir+/home/aluno/Documentos/pbl {/home/aluno/Documentos/pbl/level_to_pulse_mealy.v}
vlog -vlog01compat -work work +incdir+/home/aluno/Documentos/pbl {/home/aluno/Documentos/pbl/mef1_coordenadora.v}
vlog -vlog01compat -work work +incdir+/home/aluno/Documentos/pbl {/home/aluno/Documentos/pbl/registrador_rolhas.v}
vlog -vlog01compat -work work +incdir+/home/aluno/Documentos/pbl {/home/aluno/Documentos/pbl/mef2_enchimento.v}
vlog -vlog01compat -work work +incdir+/home/aluno/Documentos/pbl {/home/aluno/Documentos/pbl/mef3_vedacao.v}
vlog -vlog01compat -work work +incdir+/home/aluno/Documentos/pbl {/home/aluno/Documentos/pbl/mef4_controle_qualidade.v}
vlog -vlog01compat -work work +incdir+/home/aluno/Documentos/pbl {/home/aluno/Documentos/pbl/decoder.v}
vlog -vlog01compat -work work +incdir+/home/aluno/Documentos/pbl {/home/aluno/Documentos/pbl/rolhasBcd.v}
vlog -vlog01compat -work work +incdir+/home/aluno/Documentos/pbl {/home/aluno/Documentos/pbl/contadorDuzias.v}
vlog -vlog01compat -work work +incdir+/home/aluno/Documentos/pbl {/home/aluno/Documentos/pbl/contadorGarrafas.v}

