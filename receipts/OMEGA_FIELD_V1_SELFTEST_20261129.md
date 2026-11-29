# OMEGA-FIELD v1.0 (`OMFD`) Live 5,745 MHz Air Proof, Selftest & Lean 4 Receipt (`2026-11-29`)

- **Date:** `2026-11-29`
- **Specification:** [`specs/OMEGA_FIELD_V1.md`](../specs/OMEGA_FIELD_V1.md) (`5,745 MHz` Channel 149 Sovereign Wireless Protocol, 156-byte `OMFD` MPDU, Goldilocks $\mathbb{F}_p$ Vandermonde RLNC, Two-Tier `FIF_FCSFAIL` Damaged-Wave Healer)
- **Implementation:** [`src/omega_field.om`](../src/omega_field.om) (100% pure seeded `OM-2`, zero C, zero `libc`, zero `wpa_supplicant`, zero IP/ARP/DHCP/TCP/UDP, zero `iw` binary on Pi 5)
- **Spark & Pi 5 AArch64 Static ELF (`~/canon/omega-mv/seed/out/omc`):**
  - Selftest-only build: `21,436` bytes (`637d069f2238bc95ee25882757ca28b26c13f9a8172ef6034d87e1f15f18a7dc`)
  - Full live-air (`air-tx` / `air-rx` / `nl-tx` / `nl-rx`) build: `48,688` bytes (`c2501e186d76511c782391b69526642a591afe8958f6e863b3f5bc3d4ac95b53`)

---

## 1. Live Physical `5,745 MHz` Over-the-Air Proof (Pi 5 `CYW43455` → Spark `MT7925`)

- **Scope:** **`LIVE_5745MHZ_AIR_HEAL_PASS`** — zero AP, zero SSID, zero IP, zero `wpa_supplicant`, zero Ethernet involved in the RF link.
- **Transmitter (`hub`, Raspberry Pi 5 `CYW43455` `brcmfmac` SDIO `wlan0`, `ifindex=3`):**
  - Stock `brcmfmac` FullMAC rejects unassociated `NL80211_CMD_FRAME` (`-ENOTCONN = -107`) on `IFTYPE_STATION`; engineered around this directly in pure-OM-2 `nl80211` (`fam=37`) using `NL80211_CMD_REQ_SET_REG("US")` + `NL80211_CMD_TRIGGER_SCAN` (`cmd=33`) locked to `5,745 MHz` carrying the exact 128-byte `OMFD` payload (`[28..155]`) inside a broadcast `0xDD` `4F:4D:47` (`"OMG"`) Vendor-Specific IE (zero ACK, zero association).
  - Observed TX output: `OMEGA_FIELD_NL_TX: PASS fam=37 freq=5745MHz frames=10`.
- **Receiver (`spark-b87b`, MediaTek `MT7925` `wlP9s9`, `ifindex=7`, `type monitor`, `flags fcsfail otherbss`, `channel 149 / 5745 MHz NOHT`):**
  - Ambient Channel 149 interference confirmed live on `wlP9s9` (`PrettyFlyForAWifi` at `-24 dBm` and `CenturyLink7955` Zyxel C3510XZ at `-25 dBm`).
  - Observed RX + Live `FIF_FCSFAIL` Healing output:
    - **`OMEGA_FIELD_AIR_RX: PASS clean_ok=2 healed_fcsfail=3 rlnc_k8_ok=0 gate90_wifi_noise_drop=67 gate85_drop=0`**
  - **2 clean** 256-bit Poseidon2-sealed `OMFD` waves decoded directly off `5,745 MHz`, **3 physical `RADIOTAP_F_BADFCS` damaged waves resurrected live** by the bounded `FIF_FCSFAIL` healer under real ambient Channel 149 interference, and **67 non-Omega ambient Wi-Fi frames** dropped in `Gate 90` (`0` false accepts).
- **Spark `MT7925` Monitor TX Verified:** `OMEGA_FIELD_AIR_TX: PASS freq=5745MHz frames=52` (`40` Wormhole + `12` `K=8, R=4` RLNC frames injected onto `5,745 MHz` with `RADIOTAP_F_TX_NOACK`).

---

## 2. Deterministic Corruption & Erasure Selftest (`spark-b87b` & `hub`)

| Test Suite | Specification Target | Observed Result |
|---|---|---|
| **Tier-2 Single-Packet 1-Bit Heal** (`K = 1` 24-byte E4 Wormhole `x0 = 0x9d5f21e92b568a80`) | `100 / 100` healed within `<= 256` Poseidon2 trials | **`100 / 100` PASS** (`tier2_1bit_heal PASS healed=100/100`) |
| **Tier-1 Multi-Frame Limb Splice** (distinct multi-byte burst wipes across 2 copies) | `100 / 100` spliced & `OMH08` root verified | **`100 / 100` PASS** (`tier1_limb_splice PASS healed=100/100`) |
| **Goldilocks $\mathbb{F}_p$ Vandermonde RLNC (`K = 8, R = 4`)** | Survive `4 / 12` (`33%`) complete packet erasures, 0 ACKs | **PASS** (`erased=4_of_12 bytes=448 root0=0xe6f700a0cf79ffc0`) |
| **Negative Control 1 (`Gate 90` Noise Floor)** | Non-Omega IEEE 802.11 Beacon (`FC=0x0080`) dropped | **PASS** (`gate90_beacon_drop=1`) |
| **Negative Control 2 (`Gate 85` Unhealed Forgery)** | Multi-bit corrupted payload dropped | **PASS** (`gate85_forge_drop=1`) |
| **Canonical Seal Digest** | Deterministic `frame_seal[0]` | **`0xb883a6e274e5f08d`** |

---

## 3. Lean 4 Kernel-Verified Proofs (`proofs/OmegaFieldProofs.lean`)

- **Toolchain:** `leanprover/lean4:v4.36.0` on DGX Spark (`lean -DwarningAsError=true OmegaFieldProofs.lean`, `exit 0`)
- `sorry_count: 0`
- `native_decide_count: 0`
- `axioms: [propext, Classical.choice, Quot.sound]` (strictly standard core axioms; `neg_unsealed_hamming_ball_unsound` is axiom-free `[]`)
- `broken_model_controls: 2/2` (`negative_controls: PASS` — `neg_duplicate_row_singular` and `neg_unsealed_hamming_ball_unsound`)
- **Theorems Proved (`10 / 10 PASS`):** `pack56_range_canonical`, `pack56_overflow_detects_high_bit_error`, `vandermonde_pair_invertible`, `vandermonde_k_unique_solution`, `anchor_snap_idempotent`, `splice_fusion_completeness`, `healer_bounded_work_invariant`, `healer_gate64_omh08_soundness`, `neg_duplicate_row_singular`, `neg_unsealed_hamming_ball_unsound`.

---

## 4. Honest Scope Boundary

- **Verified Today:** Live `5,745 MHz` over-the-air Pi 5 `CYW43455` → Spark `MT7925` (`clean_ok=2`, `healed_fcsfail=3`, `gate90_wifi_noise_drop=67`), Spark `MT7925` `air-tx` (`52` frames), full deterministic `--selftest` (`100/100` Tier-2, `100/100` Tier-1, `K=8, R=4` 33% erasure RLNC), and `10/10` Lean 4.36.0 proofs.
- **Still `NOT_RUN`:** Over-the-air `K=8, R=4` RLNC completion (`rlnc_k8_ok=1` over RF) and 2017 Retina iMac `BCM43602` (`BOOTX64.EFI` `imac_pid1.om`, currently offline).
