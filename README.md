# custom-cpu

Run these in the Questa Transcript, from the `cpu` folder.

First time only:

```tcl
vlib work
```

Compile (after every change to a `.sv` file):

```tcl
vlog -sv src/alu.sv src/control_unit.sv src/register_file.sv src/imm_gen.sv src/data_mem.sv src/instruction_mem.sv src/cpu_single_cycle.sv tb/cpu_tb.sv
```

Start a new simulation (`-voptargs=+acc` keeps all signals visible for the waveform):

```tcl
quit -sim
vsim -voptargs=+acc cpu_tb
add wave -r /*
run -all
```

Or, if the simulation is already open:

```tcl
restart -f
run -all
```