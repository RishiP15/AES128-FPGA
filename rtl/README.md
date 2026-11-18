# AES-128 Encryption – RTL Implementation

## Overview

This directory contains the RTL modules developed for the encryption
phase of the AES-128 hardware accelerator project.

The encryption datapath is based on the AES-128 standard and is being
implemented using Verilog HDL for FPGA deployment.

## AES-128 Encryption

AES-128 operates on:

- 128-bit plaintext
- 128-bit key
- 128-bit ciphertext
- 10 encryption rounds

The AES-128 encryption process consists of:

1. Initial AddRoundKey
2. Rounds 1–9:
   - SubBytes
   - ShiftRows
   - MixColumns
   - AddRoundKey
3. Round 10:
   - SubBytes
   - ShiftRows
   - AddRoundKey

MixColumns is omitted in the final round.

## Current RTL Modules

| Module | Description | Status |
|---|---|---|
| `sbox.v` | AES 8-bit substitution box | Completed |
| `key_expansion.v` | Generates AES-128 round keys | Completed |
| `mix_columns.v` | Performs MixColumns on a 32-bit column | Completed |
| `add_round_key.v` | XORs the 128-bit state with a round key | Completed |
| `sub_bytes.v` | Applies the S-box to all 16 state bytes | Completed |
| `shift_rows.v` | Performs the AES ShiftRows transformation | Completed |

## Testbenches

The following testbenches are used to verify individual RTL modules:

- `sbox_tb.v`
- `key_expansion_tb.v`
- `mix_columns_tb.v`
- `add_round_key_tb.v`
- `sub_bytes_tb.v`
- `shift_rows_tb.v`

Each module is verified independently before integration into the
complete AES encryption datapath.

## AES State Representation

AES processes a 128-bit block as a 4 × 4 matrix of bytes.

For example:

    00112233445566778899AABBCCDDEEFF

is represented as:

    00 44 88 CC
    11 55 99 DD
    22 66 AA EE
    33 77 BB FF

The byte ordering is kept consistent across the encryption modules.

## Verification

The individual RTL modules are simulated using:

- Icarus Verilog
- GTKWave

Standard AES test vectors will be used for verification of the complete
encryption core.

### Standard AES-128 Test Vector

Key:

    000102030405060708090A0B0C0D0E0F

Plaintext:

    00112233445566778899AABBCCDDEEFF

Expected Ciphertext:

    69C4E0D86A7B0430D8CDB78070B4C55A

## Development Status

Current progress:

- [x] AES S-box
- [x] Key Expansion
- [x] MixColumns
- [x] AddRoundKey
- [x] SubBytes
- [x] ShiftRows
- [ ] Encryption round integration
- [ ] AES encryption controller/FSM
- [ ] Complete AES-128 encryption verification
- [ ] FPGA synthesis and implementation
- [ ] FPGA hardware testing

## Tools

- Verilog HDL
- VS Code
- Icarus Verilog
- GTKWave
- AMD/Xilinx Vivado
- PYNQ-Z1/Z2 FPGA

## Project Structure

    rtl/
    ├── sbox.v
    ├── sbox_tb.v
    ├── key_expansion.v
    ├── key_expansion_tb.v
    ├── mix_columns.v
    ├── mix_columns_tb.v
    ├── add_round_key.v
    ├── add_round_key_tb.v
    ├── sub_bytes.v
    ├── sub_bytes_tb.v
    ├── shift_rows.v
    └── shift_rows_tb.v

## Future Work

The next stage is to integrate the individual transformations into
the complete AES-128 encryption datapath and implement the required
control logic. The complete encryption core will then be verified
using standard AES test vectors before FPGA synthesis and hardware
deployment.
