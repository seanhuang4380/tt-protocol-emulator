# 1. UART is half duplex 

* **Status:** Accepted
* **Date:** 2026-12-18

## Context

Receive must sample in the middle of each bit, requiring the tick generator to restart at each start bit. This would upset the timing of any tx bit being sent. 

## Options

* One shared generator between send and receive
* Separate generators for send and receive

## Decision 

Chosen Option: One shared generator since only one program runs at a time anyway. 

### Consequences

* Bytes that arrive while sending are missed.


# 2. Decrement (DNE) instead of Increment (INE) instruction 

* **Status:** Accepted
* **Date:** 2026-12-18

## Context

* Program must keep track of the number of bits sent/received. An increment/decrement, then compare, instruction is called every loop.

## Options

* DNE (decrement, then branch not equal)
* INE (increment, then branch not equal)

## Decision

Chosen Option: DNE instruction for comparison with a lower value (i.e. 0), requiring less memory.

## Consequences

* Pros: Less memory used.


# 3. I2C has separate write and read programs

* **Status:** Proposed 
* **Date:** 2026-12-18

## Context

Host must support read/write and switch between two branches

## Options

* Separate write and read programs
* Branch on the R/W bit
* Host sends a command byte

## Decision

Chosen option: Separate write and read programs to save memory and allow ease of adding additional programs later. 

### Consequences

* Pros: No need to check the last bit of the first byte.
        No extra memory for the command byte and extra program.
* Con: Switching between read and write programs cost time.
