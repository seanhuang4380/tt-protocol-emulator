; SPI master, mode 0, MSB first, full duplex, one byte per CS
; Tick = half a SCLK period
; Pins: cs   (out, idles high)
;       sclk (out, idles low)
;       mosi (out), miso (in)

Main:
    SET   count, 8
    LOAD  tx_data, tx_fifo    ; stalls while FIFO is empty
    WAIT  1                   ; align to tick, keep CS high between bytes
    SET   cs, 0               ; start
Loop:
    SENDM mosi, tx_data       ; change MOSI while SCLK is low
    WAIT  1
    SET   sclk, 1             ; rising edge, both M and S sample 
    READL rx_data, miso
    WAIT  1
    SET   sclk, 0             ; falling edge
    DNE   count, Loop
    WRITE rx_fifo, rx_data
    WAIT  1                   ; hold CS low after last falling edge
    SET   cs, 1               ; end transfer
    J     Main