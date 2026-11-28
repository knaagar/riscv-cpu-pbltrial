test1:
	iverilog -g2012 -o buildt1 src/alu.v src/immgen.v src/cu.v tb/tb1.v
	vvp buildt1

test2:
	iverilog -g2012 -o buildt2 src/regfile.v src/imem.v src/dmem.v tb/tb2.v
	vvp buildt2

run:
	iverilog -g2012 -o buildcpu src/alu.v src/immgen.v src/cu.v src/regfile.v src/imem.v src/dmem.v src/forward.v src/cpu.v tb/tbcpu.v
	vvp buildcpu

clean:
	rm -f build* *.vcd

wave:
	gtkwave cpu.vcd layout.gtkw &
