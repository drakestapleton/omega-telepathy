# OMEGA-FIELD v1.1 (`OMFD_MAC`) Keyed-MAC & 64-Epoch Anti-Replay Receipt (`2026-11-29`)

- **Companion Source:** [`src/omega_field_v1_1.om`](../src/omega_field_v1_1.om) (`100%` pure seeded `OM-2`, zero C, zero `libc`, zero `wpa_supplicant`)
- **Preserved `v1.0` Air Proof:** [`src/omega_field.om`](../src/omega_field.om) and [`receipts/OMEGA_FIELD_V1_SELFTEST_20261129.md`](OMEGA_FIELD_V1_SELFTEST_20261129.md) remain untouched and bit-for-bit pinned in [`receipts/SHA256SUMS.txt`](SHA256SUMS.txt).
- **Formal Proofs:** [`proofs/OmegaFieldProofs.lean`](../proofs/OmegaFieldProofs.lean) (`10/10` theorems, `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `2/2` broken-model negative controls refuted)
- **Pinned Rung-4 Basis:** `RUNG4_BASIS_HASH = 0x949e18774e11f38e` (`Slots 768..783`)

## 1. Hardened `v1.1` Security Closures (`Bellare, Canetti & Krawczyk 1996`)

1. **256-Bit Pre-Shared Fleet Key (`K_fleet`) Keyed Sponge MAC (`GATE_AUTH_DROP = 86`):** Separates random `5,745 MHz` RF error healing from active adversarial authentication using domain-separated `"OMFD_MAC"` (`0x4f4d46445f4d4143`) key-schedule whitening on both sponge init and tag squeeze (`frame_seal[0..3]`). Unkeyed or wrong-key forgeries are rejected cleanly (`GATE_AUTH_DROP = 86`).
2. **64-Epoch Sliding Anti-Replay Bitmap (`GATE_REPLAY_DROP = 87`):** Rejects duplicate and stale (`>= 64` generations behind high-water) replays on both clean ingress and post-heal commit, while preserving multi-row RLNC / dual-copy splice within the active generation ID.
3. **Ephemeral 256-Bit Keyed Loopback Transport:** Verified `tx-burst 18851 <keyfile>` loading a 32-byte `/dev/urandom` key file.

## 2. Measured DGX Spark (`Linux/aarch64`) Verification Results

- **Static Binary:** `46,156 B` (`readelf`: `NEEDED=0, PT_INTERP=0`, zero `libc`)
- **Unfiltered `aarch64` `strace -f` Syscall Audit:** `openat=0, unlinkat=0, child_execve=0` (`open/openat/openat2/unlink/unlinkat/execve/execveat/clone/clone3/fork=0` after initial process `execve`)
- **Selftest + Keyed TX Burst Output:**

```text
OMEGA_FIELD_V1_1_KEYED_SELFTEST START
  [1/6] rung4_pin_and_256b_kfleet_schedule PASS hash=0x949e18774e11f38e
  [2/6] pack56_bijection_and_msb_witness PASS limbs=8
  [3/6] step1_anchor_snap_and_keyed_mac PASS anchor_heals=32
  [4/6] tier2_wormhole24_single_bit_heal PASS healed=100 x0=0x9d5f21e92b568a80
  [5/6] tier1_dual_frame_limb_splice PASS fused=64
  [6/6] rlnc_k8_r4_fountain_and_auth_replay_ctrls PASS loss=4/12 neg_ctrls=7/7
OMEGA_FIELD_V1_1: PASS clean=9 healed=196 dropped=10
OMEGA_FIELD_TX_BURST keyed_mac=1 sent_frames=4 port=18851
```
