; UART transmitter, 8N1, LSB first
; Tick = one bit period
; Pins: tx (out, idles high)

Main:
    SET   count, 8
    LOAD  tx_data, tx_fifo    ; stalls while FIFO is empty
    WAIT  1                   ; finishes stop bit, then aligns to tick
    SET   tx, 0               ; start bit
Loop:
    WAIT  1
    SENDL tx, tx_data         ; send data bits LSB first
    DNE   count, Loop
    WAIT  1                   ; hold last data bit
    SET   tx, 1               ; stop bit
    J     Main
    