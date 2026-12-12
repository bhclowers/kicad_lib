# Design blocks

Reusable schematic blocks. Planned first entries, from the teensy-daq design:

- Protected analog input channel: BNC, 1 MΩ to ground, series protection resistor, low-leakage clamps to the analog rails, unity-gain buffer, ADC input.
- Protected TTL input: series resistor, TVS, Schmitt buffer powered at 3.3 V with 5 V tolerant inputs.
- 5 V trigger output: AHCT/ACT buffer at 5 V with back-termination resistor and TVS.

Each block states its tested input range, protection rating and the board revision on which it was verified.
