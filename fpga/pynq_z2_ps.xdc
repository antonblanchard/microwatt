## TUL PYNQ-Z2 (xc7z020clg400-1), console through the Zynq processing system.
## The processing system IP constrains its own DDR and MIO pins.

## 125 MHz clock from the Ethernet PHY
set_property -dict { PACKAGE_PIN H16   IOSTANDARD LVCMOS33 } [get_ports { ext_clk }];
create_clock -name sys_clk_pin -period 8.000 [get_ports { ext_clk }];

## Reset: BTN0 (active high)
set_property -dict { PACKAGE_PIN D19   IOSTANDARD LVCMOS33 } [get_ports { ext_rst }];

set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
