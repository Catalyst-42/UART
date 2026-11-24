# UART Project

Simple Verilog UART implementation for summator with configurable parameters.

![UART - Result](<img/UART - Result.png>)

## Build
Open or export `UART_BUILD` in Verilog. First of all: if you import files to a new project and it doesn't create bitstream, try to run this in Tcl: 

```Tcl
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
Once you plugged in PuTTy, you can test work of programmed Nexys. To check validity of work, type first operand with leading zeros. Let's input 0 by typing it 29 times in a row, here's the input: 

```R
00000000000000000000000000000
<ENTER>
<CTRL> J
```

We do need to press CTRL J after ENTER to ensure that we send caret return character after input string. Now you should get this output: 

```R
RESULT- 0000000000000000000000000000000 
```

Then type second operand with leading 28 zeros and value at the end. 

```R
00000000000000000000000000005
<ENTER>
<CTRL> J
```

And you will get your operation result by variant: sum or difference: 

```R
RESULt- 0000000000000000000000000000000
RESULt- FFFFFFFFFFFFFFFFFFFFFFFFFFFFFEB
```

Then hold random key on keyboard and press `left button` on UART itself. You will got data format error then: 

```R
errOR- fORMat datA uarT
```

Then hold random key on keyboard and press `right button` on UART itself. You will got data format error then: 

```R
err:paRitY UaRt
```

<!-- Abandon hope all ye who enter here -->
