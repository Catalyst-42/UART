# Лабораторная: контроллер UART (вариант MN)

src/    - исходники (MN_LR_TOP, MN_UART, MN_FSM, MN_DC_*, MN_ROM, MN_DIVIDER, MN_BTN_FLTR, ROM.mem)
sim/    - testbench'и (MN_DC_TB, MN_UART_TB, MN_LR_TOP_TB)
constr/ - MN_LR_TOP.xdc (Nexys A7-100T; проверьте пины)

Vivado: Add Sources -> все *.v из src/ (Design Sources), sim/*.v (Simulation Sources),
ROM.mem добавить как Design Source (тип Memory File), чтобы $readmemh нашёл его и при
синтезе, и при симуляции. Top-модуль: MN_LR_TOP.
