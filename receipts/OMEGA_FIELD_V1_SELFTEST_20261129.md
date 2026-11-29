# OMEGA-FIELD v1.0 (`OMFD`) Reference Build, Selftest & Lean 4 Receipt (`2026-11-29`)

- **Date:** `2026-11-29`
- **Specification:** [`specs/OMEGA_FIELD_V1.md`](../specs/OMEGA_FIELD_V1.md) (`5,745 MHz` Channel 149 Sovereign Wireless Protocol, 156-byte `OMFD` MPDU, Goldilocks $\mathbb{F}_p$ Vandermonde RLNC, Two-Tier `FIF_FCSFAIL` Damaged-Wave Healer)
- **Reference Implementation:** [`src/omega_field.om`](../src/omega_field.om) (100% pure seeded `OM-2`, zero C, zero `libc`, zero `wpa_supplicant`, zero IP/ARP/DHCP/TCP/UDP)
- **Spark AArch64 Binary (`~/canon/omega-mv/seed/out/omc`):**
  - Size: **`21,436` bytes** static AArch64 ELF (`< 32 KB` acceptance ceiling)
  - SHA-256: `637d069f2238bc95ee25882757ca28b26c13f9a8172ef6034d87e1f15f18a7dc`

---

## 1. Synthetic Corruption & Erasure Selftest (`spark-b87b` Grace Cortex-X925)

| Test Suite | Specification Target | Observed Result |
|---|---|---|
| **Tier-2 Single-Packet 1-Bit Heal** (`K = 1` 24-byte E4 Wormhole `x0 = 0x9d5f21e92b568a80`) | `100 / 100` healed within `<= 256` Poseidon2 trials | **`100 / 100` PASS** (`tier2_1bit_heal PASS healed=100/100`) |
| **Tier-1 Multi-Frame Limb Splice** (distinct multi-byte burst wipes across 2 copies) | `100 / 100` spliced & `OMH08` root verified | **`100 / 100` PASS** (`tier1_limb_splice PASS healed=100/100`) |
| **Goldilocks $\mathbb{F}_p$ Vandermonde RLNC (`K = 8, R = 4`)** | Survive `4 / 12` (`33%`) complete packet erasures, 0 ACKs | **PASS** (`erased=4_of_12 bytes=448 root0=0xe6f700a0cf79ffc0`) |
| **Negative Control 1 (`Gate 90` Noise Floor)** | Non-Omega IEEE 802.11 Beacon (`FC=0x0080`) dropped | **PASS** (`gate90_beacon_drop=1`) |
| **Negative Control 2 (`Gate 85` Unhealed Forgery)** | Multi-bit corrupted payload dropped | **PASS** (`gate85_forge_drop=1`) |
| **Canonical Seal Digest** | Deterministic `frame_seal[0]` | **`0xb883a6e274e5f08d`** |

---

## 2. Lean 4 Kernel-Verified Proofs (`proofs/OmegaFieldProofs.lean`)

- **Toolchain:** `leanprover/lean4:v4.36.0` on DGX Spark (`lean -DwarningAsError=true OmegaFieldProofs.lean`, `exit 0`)
- `sorry_count: 0`
- `native_decide_count: 0`
- `axioms: [propext, Classical.choice, Quot.sound]` (strictly standard core axioms; `neg_unsealed_hamming_ball_unsound` is axiom-free `[]`)
- `broken_model_controls: 2/2` (`negative_controls: PASS` — `neg_duplicate_row_singular` and `neg_unsealed_hamming_ball_unsound`)
- **Theorems Proved (`10 / 10 PASS`):**
  1. `pack56_range_canonical`
  2. `pack56_overflow_detects_high_bit_error`
  3. `vandermonde_pair_invertible`
  4. `vandermonde_k_unique_solution`
  5. `anchor_snap_idempotent`
  6. `splice_fusion_completeness`
  7. `healer_bounded_work_invariant`
  8. `healer_gate64_omh08_soundness`
  9. `neg_duplicate_row_singular` *(broken-model negative control 1)*
  10. `neg_unsealed_hamming_ball_unsound` *(broken-model negative control 2)*

---

## 3. Honest Scope Boundary

- **Verified Today:** Pure-OM-2 `src/omega_field.om` (`21,436`-byte static AArch64 ELF), full `--selftest` (`100/100` Tier-2, `100/100` Tier-1, `K=8, R=4` 33% erasure RLNC, Gate 90 & Gate 85 negative controls), and `10/10` Lean 4.36.0 kernel proofs (`0 sorry`, `0 native_decide`).
- **Still `NOT_RUN`:** Physical 5,745 MHz over-the-air Spark `MT7925` (`omair0`) ↔ 2017 Retina iMac `BCM43602` (`BOOTX64.EFI`) + Zyxel `C3510XZ` Channel 149 RF interference torture run.
