vlib work
vlog wrapper.sv -sv +cover
vsim -voptargs=+acc work.top -classdebug -uvmcontrol=all -coverage
run 0
add wave /top/vif/*
coverage save AES.ucdb -onexit
run -all
quit -sim
vcover report AES.ucdb -details -annotate -all -output cov1.txt
