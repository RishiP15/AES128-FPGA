# AES-128 Encryption and Decryption on FPGA

## Project Overview

This project aims to implement the Advanced Encryption Standard (AES-128)
on an FPGA using Verilog HDL.

The complete project is divided into two parts:

- AES-128 Encryption
- AES-128 Decryption

## My Contribution

I am working with my groupmate on the AES-128 Decryption part of the project.

Our objective is to design and simulate the AES-128 decryption logic using
Verilog HDL and later implement it on an FPGA.

## AES-128 Decryption

The decryption process involves the following major operations:

- AddRoundKey
- InvShiftRows
- InvSubBytes
- InvMixColumns
- Key Expansion

AES-128 operates on:

- 128-bit ciphertext
- 128-bit key
- 128-bit plaintext

The decryption module will take the encrypted ciphertext and the required
key as inputs and produce the original plaintext as output.

## Tools and Technologies

- Verilog HDL
- Visual Studio Code
- Icarus Verilog
- GTKWave
- FPGA development tools

## Project Structure

```text
AES-FPGA-Decryption/
│
├── README.md
│
├── src/
│   ├── aes_decrypt.v
│   ├── inv_sub_bytes.v
│   ├── inv_shift_rows.v
│   ├── inv_mix_columns.v
│   ├── add_round_key.v
│   └── key_expansion.v
│
├── tb/
│   └── aes_decrypt_tb.v
│
└── simulation/

### One important thing

Don't worry if some of the modules listed above don't exist yet. **The README is describing the planned project structure**, and we'll create the actual files gradually.

For now, your VS Code should simply look like:

```text
AES-FPGA-Decryption
└── README.md
