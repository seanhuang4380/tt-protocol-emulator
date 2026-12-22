; UART receiver, 8N1, LSB first, half duplex
; Tick = one bit period, shifted by half so samples land in the middle of bits
; Pins: rx (in, idles high)

Main:
    SET   count, 8
Idle:
    NE    rx, 1, Idle         ; wait for idle line to recover from stop bit
Start:
    NE    rx, 0, Start        ; wait for start bit
    RESYNC half               ; next tick lands mid-bit
    WAIT  1
    NE    rx, 0, Main         ; false start: line went high again
Byte:
    WAIT  1                   ; middle of next data bit
    READM rx_data, rx         ; LSB first: insert at MSB, shift right
    DNE   count, Byte 
    WAIT  1                   ; middle of stop bit
    NE    rx, 1, Main         ; bad stop bit: drop the byte
    WRITE rx_fifo, rx_data
    J     Main
