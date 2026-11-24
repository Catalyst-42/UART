# UART Project

Simple Verilog UART implementation with configurable parameters.

## Features
- Full-duplex UART communication
- Configurable baud rate and frequency
- RX/TX state machines
- Parity bit support
- Stop bit handling

## Files
- `MN_UART.v` - Main UART module
- `MN_DIVIDER.v` - Clock divider
- `MN_FSM.v` - Finite state machine helpers
- `MN_LR_TOP.v` - Left/right shift register
- `MN_ROM.v` - ROM memory
- `MN_BTN_FLTR.v` - Button filter
- `MN_DC_ASCII_HEX.v` - ASCII to hex converter
- `MN_DC_HEX_ASCII.v` - Hex to ASCII converter
- `ROM.mem` - ROM memory file

## Usage
First of all: if you import files to a new project and it doesn't create bitstream, try to run this in Tcl: 

```
set_property PART xc7a100tcsg324-1 [current_project]
```

Ok, then if you can compile bitstream, continue from there. Dump a `.bin` file to Nexys, then plug to it via `PuTTY` with settings by guide:

```
Serial line connect to: COM40   // You can get list of active ports via Windows CMD `mode` command
Speed (baud): 28800             // @Variant speed rate
Data bits: 8
Stop bits: 1
Parity: Mark
Row control: None
```

## Test run
To check validity of work, type first operand with leading zeros. Let's input 0 by typing it 29 times in a row, here's the input: 

```txt
00000000000000000000000000000
<ENTER>
<CTRL> J
```

We do need to press CTRL J after ENTER to ensure that we send caret return character after input string. Now you should get this output: 

```txt
RESULT- 0000000000000000000000000000000 
```

Then type second operand with leading 28 zeros and value at the end. 

```txt
00000000000000000000000000005
<ENTER>
<CTRL> J
```

And you will get your operation result by variant: sum or difference: 

```txt
RESULt- 0000000000000000000000000000000
RESULt- FFFFFFFFFFFFFFFFFFFFFFFFFFFFFEB
```

Then hold random key on keyboard and press `left button` on UART itself. You will got data format error then: 

```txt
errOR- fORMat datA uarT
```

Then hold random key on keyboard and press `right button` on UART itself. You will got data format error then: 

```txt
err:paRitY UaRt
```

<!-- Abandon hope all ye who enter here -->
