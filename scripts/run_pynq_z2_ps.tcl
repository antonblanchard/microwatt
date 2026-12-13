# Start Microwatt on the PYNQ-Z2 with the console on the USB serial port.
# Sets up the Zynq processing system, starts the UART bridge on the ARM and
# loads the pynq_z2_ps bitstream.
#
# usage: xsdb scripts/run_pynq_z2_ps.tcl [bridge.elf] [bitstream.bit] [ps7_init.tcl]
#
# The default files are the ones built from the top of the microwatt tree.

set repo [file normalize [file join [file dirname [info script]] ..]]
set bdir [file join $repo build microwatt_0 pynq_z2_ps-vivado]

set elf  [file join $repo pynq_z2_ps uart_bridge bridge.elf]
set bit  [file join $bdir microwatt_0.bit]
set init [file join $bdir microwatt_0.gen sources_1 bd pynq_z2_ps ip pynq_z2_ps_ps7_0_0 ps7_init.tcl]

if {[llength $argv] > 0} { set elf  [file normalize [lindex $argv 0]] }
if {[llength $argv] > 1} { set bit  [file normalize [lindex $argv 1]] }
if {[llength $argv] > 2} { set init [file normalize [lindex $argv 2]] }

foreach f [list $elf $bit $init] {
    if {![file exists $f]} {
        puts "ERROR: file not found: $f"
        exit 1
    }
}
puts "ELF:       $elf"
puts "Bitstream: $bit"
puts "ps7_init:  $init"

connect
targets -set -nocase -filter {name =~ "APU*"}
rst -system
after 1000
targets -set -nocase -filter {name =~ "APU*"}
source $init
ps7_init
ps7_post_config
# Start the bridge before loading the bitstream. Microwatt prints to the
# console as soon as it is loaded.
targets -set -nocase -filter {name =~ "*Cortex-A9 MPCore #0"}
dow $elf
con
puts "Bridge running on Cortex-A9 #0"
after 500
fpga -file $bit
puts "Bitstream loaded"
disconnect
