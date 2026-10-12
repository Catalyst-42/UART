## Предполагается плата Nexys A7-100T (XC7A100T-1CSG324C). Проверьте пины по вашей плате!
set_property -dict { PACKAGE_PIN E3  IOSTANDARD LVCMOS33 } [get_ports CLK]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports CLK]

set_property -dict { PACKAGE_PIN C12 IOSTANDARD LVCMOS33 } [get_ports SYS_NRST]   ;# CPU_RESETN
set_property -dict { PACKAGE_PIN N17 IOSTANDARD LVCMOS33 } [get_ports BTN_0]       ;# BTNC
set_property -dict { PACKAGE_PIN M18 IOSTANDARD LVCMOS33 } [get_ports BTN_1]       ;# BTNU

set_property -dict { PACKAGE_PIN C4  IOSTANDARD LVCMOS33 } [get_ports UART_RXD]    ;# UART_TXD_IN (с ПК в ПЛИС)
set_property -dict { PACKAGE_PIN D4  IOSTANDARD LVCMOS33 } [get_ports UART_TXD]    ;# UART_RXD_OUT (из ПЛИС в ПК)
