# Architecture

```mermaid
flowchart LR
 AW[AW channel] --> A[Address buffer]
 W[W channel] --> D[Data and strobe buffer]
 A --> X[Write decode]
 D --> X
 X --> R[Register file]
 X --> B[B response register]
 AR[AR channel] --> Y[Read mux]
 R --> Y
 S[External status] --> Y
 Y --> O[R data and response registers]
```

AW and W capture on independent READY/VALID handshakes. Once both are buffered, the register file is updated using WSTRB and one write response is issued. Responses remain stable until the corresponding READY handshake. Read data is sampled when ARVALID and ARREADY are both asserted; simultaneous read and write to the same register reads its pre-write value on a shared clock edge.

- ACLK: common clock; ARESETN: active-low synchronous reset.
- AWADDR/ARADDR: 8-bit byte address; WDATA/RDATA: 32 bits.
- BRESP/RRESP: 00 OKAY, 10 SLVERR.
- WSTRB[i]: controls byte i. STATUS writes rejected.

## Intended self-checks
AW before W, W before AW, simultaneous channels, response backpressure, full and partial register writes, status reads, writes to read-only status, invalid addresses. Not executed in the authoring environment. Further work: randomized timing, protocol assertions and integration with vendor AXI VIP.
