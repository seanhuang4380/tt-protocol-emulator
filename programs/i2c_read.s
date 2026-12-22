; I2C master, MSB first, 7-bit address, reads one data byte 
; tick = 1/4 a scl period
; Pins: scl (open-drain, idles high)
;        sda (open-drain, idles high)
; tx_fifo: (addr<<1) | 1 

Main:
    LOAD  tx_data, tx_fifo
    RESYNC full
    WAIT  2             ; at 100 kHz, need 2 ticks to cover hold time of 4.0 µs 
    SET   sda, 0        ; start protocol
    WAIT  2             
    SET   scl, 0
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
    SET   sda, 1            ; release sda to prep for ACK bit
    WAIT  1
    SET   scl, 1
StretchACK:
    NE    scl, 1, StretchACK
    RESYNC full 
    WAIT  2
    NE    sda, 0, Stop      ; check ack bit
    SET   scl, 0
    SET     count, 8
Read: 
    WAIT    2
    SET     scl, 1
StretchRead:
    NE      scl, 1, StretchRead
    RESYNC  full
    WAIT    1
    READL   rx_data, sda 
    WAIT    1
    SET     scl, 0
    DNE     count, Read 
    WRITE   rx_fifo, rx_data 
    WAIT    1
    SET     sda, 1          ; NACK bit, only one byte is ever read
    WAIT    1
    SET     scl, 1
Stop:
    NE      scl, 1, Stop
    RESYNC  full
    WAIT    2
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
    J     Main
