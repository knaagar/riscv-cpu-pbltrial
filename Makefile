test1:
	iverilog -g2012 -o buildt1 src/alu.v src/immgen.v src/cu.v tb/tb1.v
	vvp buildt1

clean:
	rm -f build* *.vcd
