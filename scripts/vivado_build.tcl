# Non-project mode Vivado synthesis & implementation script for Digilent Basys-3
# Usage: vivado -mode batch -source scripts/vivado_build.tcl

set part_name "xc7a35tcpg236-1"
set top_module "final_top"
set out_dir "build/vivado_out"
set rtl_dir "build/rtl_normalized"

file mkdir $out_dir

# Read normalized RTL and XDC
read_verilog [glob -nocomplain $rtl_dir/src/*.v]
read_xdc [glob -nocomplain $rtl_dir/constraints/*.xdc]

# Synthesize
synth_design -top $top_module -part $part_name
write_checkpoint -force $out_dir/post_synth.dcp
report_utilization -file $out_dir/post_synth_util.rpt
report_timing_summary -file $out_dir/post_synth_timing.rpt

# Optimize, Place, Route
opt_design
place_design
route_design
write_checkpoint -force $out_dir/post_route.dcp
report_utilization -file $out_dir/post_route_util.rpt
report_timing_summary -file $out_dir/post_route_timing.rpt
report_power -file $out_dir/post_route_power.rpt

# Generate Bitstream
write_bitstream -force $out_dir/intelliflow_basys3.bit
puts "Bitstream successfully generated at $out_dir/intelliflow_basys3.bit"
