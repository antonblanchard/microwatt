# Load a bitstream into the PYNQ-Z2 over JTAG.
#
# usage: vivado -mode batch -source scripts/program_pynq_z2.tcl [-tclargs <file.bit>]

set bitfile [lindex $argv 0]
if {$bitfile eq ""} {
    set bitfile build/microwatt_0/pynq_z2-vivado/microwatt_0.bit
}

open_hw_manager
connect_hw_server
open_hw_target

set dev [lindex [get_hw_devices xc7z020*] 0]
current_hw_device $dev
set_property PROGRAM.FILE $bitfile $dev
program_hw_devices $dev
puts "Programmed $bitfile into $dev"

close_hw_target
disconnect_hw_server
close_hw_manager
