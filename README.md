# aes128-verilog-dv
An AES-128 encryption core implemented in Verilog, verified against the official NIST FIPS-197 test vectors. Includes a Python reference model used for randomized testbench checking, module-level testbenches for each transformation(SubBytes,ShiftRows,MixColumns,key expansion), and SystemVerilog. Built and simulated using Icarus Verilog and GTKWave.
