## TUL PYNQ-Z2 (xc7z020clg400-1), programmable logic only

## 125 MHz clock from the Ethernet PHY
set_property -dict { PACKAGE_PIN H16   IOSTANDARD LVCMOS33 } [get_ports { ext_clk }];
create_clock -name sys_clk_pin -period 8.000 [get_ports { ext_clk }];

## Reset: BTN0 (active high)
set_property -dict { PACKAGE_PIN D19   IOSTANDARD LVCMOS33 } [get_ports { ext_rst }];

## UART0 on the Arduino header: D1 = TX, D0 = RX.
## The USB serial port on the board is wired to the ARM side of the Zynq.
set_property -dict { PACKAGE_PIN U12   IOSTANDARD LVCMOS33 } [get_ports { uart0_txd }];
set_property -dict { PACKAGE_PIN T14   IOSTANDARD LVCMOS33 } [get_ports { uart0_rxd }];
set_property PULLUP true [get_ports { uart0_rxd }];

set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
