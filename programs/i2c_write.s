; I2C master, MSB first, 7-bit address, writes one data byte 
; tick = 1/4 a scl period
; Pins: scl (open-drain, idles high)
;        sda (open-drain, idles high)
; tx_fifo: (addr<<1) | 0

Main:
    SET   bytes, 2      ; one address byte, one data byte
    LOAD  tx_data, tx_fifo
    RESYNC full
    WAIT  2             ; at 100 kHz, need 2 ticks to cover hold time of 4.0 µs 
    SET   sda, 0        ; start protocol
    WAIT  2             
    SET   scl, 0
Byte:
    SET   count, 8
Bit:
    WAIT  1
    SENDM sda, tx_data    ; copies MSB bit from tx_data into sda, then shift left 
    WAIT  1
    SET   scl, 1
StretchBit:
    NE    scl, 1, StretchBit
    RESYNC full              ; slave may release at any time, so reset baud generator 
    WAIT  2                  ; high phase = low phase = 2 ticks
    SET   scl, 0
    DNE   count, Bit
    WAIT  1
    SET   sda, 1
    WAIT  1
    SET   scl, 1
StretchACK:
    NE    scl, 1, StretchACK
    RESYNC full 
    WAIT  2
    NE    sda, 0, Stop      ; check ack bit
    SET   scl, 0
    DNE   bytes, Next
Stop:
    SET   scl, 0
    WAIT  1
    SET   sda, 0
    WAIT  1
    SET   scl, 1
StretchStop:
    NE    scl, 1, StretchStop
    RESYNC full 
    WAIT  2
    SET   sda, 1
    NE    bytes, 2, Main    ; addressed was acked, so data byte already taken out of FIFO 
    LOAD  tx_data, tx_fifo  ; address NACKed, so take out the data byte and reset to main
    J     Main
Next:
    LOAD  tx_data, tx_fifo ; prepares next byte
    J     Byte