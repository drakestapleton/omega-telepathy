# Physical Hardware & Multi-Host RDMA Fabric Audit Receipt (`2026-12-11`)

- **Date:** `2026-12-11`
- **Audit Scope:** Physical RDMA / ConnectX-7 hardware inventory across all owned hosts plus live pure seeded-`OM-2` multi-host fabric verification (`Spark` ↔ `Pi 5` over physical Ethernet Layer-2 `0x88B5` and unprivileged UDP `:8850`).
- **2-Host Hardware ConnectX-7 RDMA / RoCEv2 Verdict:** **`BLOCKED_HARDWARE`** (`NOT_RUN`) — only one owned host (`spark-b87b`) contains a ConnectX-7 SmartNIC (`15b3:1021`), zero physical QSFP112 cables (no DAC/AOC loopback cable and no second ConnectX-7 peer) are attached, and the kernel hotplug driver (`cx7-pcie-hotplug MTKP0001:00`) hot-removed all four ConnectX-7 PCIe functions at boot on cable absence.
- **Multi-Host Pure-OM Physical Ethernet Fabric Verdict:** **`MULTI_HOST_ETHERNET_FABRIC_PASS`** — `60,000` live wire operations (`120,000` physical Ethernet frames) verified across `Spark` (`enP7s7`, Realtek 8127 10GbE) ↔ `Pi 5` (`eth0`, 1GbE) over both Raw Layer-2 `0x88B5` (`465–468 µs` avg RTT) and unprivileged UDP `:8850` (`143–165 µs` min RTT, `302–320 µs` avg RTT, `5,510 ops/sec` combined concurrent dual-ingress) with `40,000 / 40,000` (`100.0%`) live negative controls rejected.

---

## 1. Owned Physical Hardware & RDMA Inventory (`2026-12-11`)

| Host | OS / Kernel | Active NICs | RDMA / ConnectX Hardware State | Multi-Host Hardware RDMA Capable? |
|---|---|---|---|---|
| **DGX Spark (`spark-b87b`, `192.168.1.108`)** | Ubuntu 24.04 AArch64 (`7.0.0-1019-nvidia`) | `enP7s7` (`r8127`, `10000 Mb/s`, UP, `4c:bb:47:2b:b8:7b`); `wlP9s9` (`mt7925e`, DOWN) | Onboard ConnectX-7 (`15b3:1021`, fw `28.45.4028`, 4 PFs `0000:01:00.{0,1}` + `0002:01:00.{0,1}`): **all 4 PFs logged `Port module event: module 0/1, Cable unplugged` at boot (`t=1.61s–3.34s`)**, then `cx7-pcie-hotplug MTKP0001:00: Cable removal` hot-removed all 4 PCIe functions (`01:38:55`). Runtime `/sys/class/infiniband`: empty; `ibv_devices`: 0 devices; `rdma link show`: empty. | **No** (single NIC, zero QSFP112 cables/loopback, zero second RDMA peer) |
| **Raspberry Pi 5 (`hub`, `192.168.1.192`)** | Ubuntu AArch64 (`7.0.0-1023-raspi`) | `eth0` (`1000 Mb/s`, UP, `2c:cf:67:3f:54:76`); `wlan0` (DOWN) | `/sys/class/infiniband`: empty; zero ConnectX / InfiniBand / RoCE PCIe NIC. | **No** |
| **Apple Silicon MacBook (`192.168.1.193`)** | macOS ARM64 | `en0` Wi-Fi (`UP`); `en6` (`AX88179B` GbE, `inactive` / unplugged) | Zero ConnectX / RDMA NIC. | **No** |
| **2017 Retina iMac (`imac`, `192.168.1.196`)** | Powered off / unreachable | `100%` ICMP packet loss | Broadcom consumer NIC only; zero ConnectX / RDMA NIC. | **No** |

### Exact Spark ConnectX-7 Kernel Telemetry Evidence

```text
[    1.234013] mlx5_core 0000:01:00.0: enabling device (0000 -> 0002)
[    1.610299] mlx5_core 0000:01:00.0: Port module event: module 0, Cable unplugged
[    1.792661] mlx5_core 0000:01:00.1: enabling device (0000 -> 0002)
[    2.178823] mlx5_core 0000:01:00.1: Port module event: module 1, Cable unplugged
[    2.393091] mlx5_core 0002:01:00.0: enabling device (0000 -> 0002)
[    2.783066] mlx5_core 0002:01:00.0: Port module event: module 0, Cable unplugged
[    2.951449] mlx5_core 0002:01:00.1: enabling device (0000 -> 0002)
[    3.341059] mlx5_core 0002:01:00.1: Port module event: module 1, Cable unplugged
Dec 11 01:38:55 spark-b87b kernel: cx7-pcie-hotplug MTKP0001:00: Cable removal
```

- **Software-only `rdma_rxe` / `siw` note:** While `rdma_rxe.ko.zst` and `siw.ko.zst` exist on disk in `/lib/modules/7.0.0-1019-nvidia`, neither is loaded and `omega-telepathy` explicitly bans Linux `rdma_rxe` / `libibverbs` (`AGENTS.md` Rule 1). Software-only `rdma_rxe` over Realtek Ethernet is never hardware ConnectX-7 RDMA and is not substituted for it.
- **Unblocking physical requirement:** Plugging either (a) a passive QSFP112 DAC loopback cable across Spark's dual ConnectX-7 ports (for single-host hardware ConnectX-7 loopback) or (b) a QSFP112 link to a second physical ConnectX-7 / RoCEv2 peer host (for 2-host hardware ConnectX-7 RDMA).

---

## 2. Pure Seeded-OM-2 Artifacts, Static Analysis & Lean 4 Verification (`2026-12-11`)

- **Seeded AArch64 Compiler (`spark`):** `omega-mv/seed/out/omc` (SHA-256 `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`), zero C, zero `.h`, zero `gcc`, zero `libc`.
- **Compiled Static Binaries & Cross-Host Selftest Parity (`raddr=0x000000100096c800 cap_tag0=0xa7b70302509be275`):**
  - `src/telepathy.om` (SHA-256 `78f8f4411cad6659f040fbed9d317bf67217ff3e68b0318ae1fd6b698ba0467d`) → MacBook `target a64macos` (`~/.local/bin/omc` + ad-hoc `codesign -s -`): `TELEPATHY_FABRIC: PASS` (`raddr_encode`, `rkey_perm_neg_ctrl`, `blackboard_cas`, `nvfp4_weight_graft`).
  - `src/telepathy_l2.om` (SHA-256 `bbab2b649964fee342ee13332a7143032dfff409efad5791f96f0582e3d3bfb6`) → `37,728`-byte static AArch64 ELF (`NEEDED=0`, `PT_INTERP=0`, SHA-256 `f95ea9348ffa190e86bcbd22defe3d69105130187f37d1869d28075ff59e482c`): `TELEPATHY_L2_SELFTEST: PASS` on Spark and Pi 5.
  - `src/telepathy_udp.om` (new unprivileged Linux AArch64 UDP `:8850` client companion, SHA-256 `155fcdaeff0d06b0fa4fe444a10716bc75e2be51f6aecf50c50f34bbb6b629e3`) → `19,984`-byte static AArch64 ELF (`NEEDED=0`, `PT_INTERP=0`, SHA-256 `e0d94964e82cb3e6aef7b060b2dfb51279f5d5688552ae024cc8cc9c9c40a51f`, **zero `sudo`**): `TELEPATHY_UDP_SELFTEST: PASS` on Spark and Pi 5.
- **`omega-inspector scan --strict` (`pnp` engine):**
  - `src/telepathy.om`: `rc=0`, `verdict=CLEAN` (`15` fns, `max_regs=8`)
  - `src/telepathy_l2.om`: `rc=0`, `verdict=CLEAN` (`47` fns, `max_regs=14`)
  - `src/telepathy_mac.om`: `rc=0`, `verdict=CLEAN` (`30` fns, `max_regs=17`)
  - `src/telepathy_udp.om`: `rc=0`, `verdict=CLEAN` (`32` fns, `max_regs=15`)
  - `src/omega_field_v1_1.om`: `rc=0`, `verdict=CLEAN` (`60` fns)
- **Lean 4 Kernel Re-Verification (`leanprover/lean4:v4.36.0` on Spark & `v4.32.2` on MacBook):**
  - `proofs/OmkBaseProofs.lean`: `38/38` theorems PASS, `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: PASS` (`8/8` broken-model controls refuted: `neg_ctrl_overprivileged_mask_breaks_isolation`, `neg_ctrl_buggy_cas_regresses_cost`, `neg_ctrl_gate64_rejects_unclosed_omma`, `neg_ctrl_gate64_rejects_cross_sort_injection`, `neg_ctrl_uninverted_vmask_prefers_weaker_verifier`, `neg_ctrl_uncapped_holo_admits_noise`, `neg_ctrl_unsound_eg_rewrites_refuted`, `neg_ctrl_aqm_drift_and_vram_tamper`).
  - `proofs/OmegaFieldProofs.lean`: `10/10` theorems PASS, `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`, `negative_controls: PASS` (`2/2` broken-model controls refuted: `neg_duplicate_row_singular`, `neg_unsealed_hamming_ball_unsound`).

---

## 3. Live Multi-Host Physical Ethernet Wire Runs (`Spark` ↔ `Pi 5`, `2026-12-11`)

Every round executes **6 live wire operations** over the shared 96-byte zero-header Telepathy payload (`raddr` + 128-bit Goldilocks Poseidon2-`E2M1` per-aperture capability MAC): (1) positive descending-cost 64-bit Lattice CAS (`ST_OK`), (2) negative regressing-cost CAS (`ST_CAS_REJECT`), (3) negative unverified `vmask=0` CAS (`ST_CAS_REJECT`), (4) negative `RKEY_DENY` (`mask=0x3` attempting `VERB_BASIS`), (5) negative `CAP_TAG_DENY` (1-bit flipped Poseidon2 MAC), and (6) positive `VERB_BASIS` 2:4 sparse NVFP4 row graft (`ST_OK`).

| Run / Physical Edge | Pure-OM Transport | Rounds | Wire Ops (`×2` Frames) | Min / Avg / Max RTT | Ops/sec | `ok` | `cas_rej` | `rkey_deny` | `cap_deny` | `graft_ok` | Drops |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **1. Spark → Pi 5** | Raw L2 `0x88B5` (`telepathy_l2`) | `2,000` | `12,000` (`24,000`) | `— / 468 µs / —` | `2,135` | `2,000` | `4,000` | `2,000` | `2,000` | `2,000` | **`0`** |
| **2. Pi 5 → Spark** | Raw L2 `0x88B5` (`telepathy_l2`) | `2,000` | `12,000` (`24,000`) | `— / 465 µs / —` | `2,148` | `2,000` | `4,000` | `2,000` | `2,000` | `2,000` | **`0`** |
| **3. Spark → Pi 5** | Unprivileged UDP `:8850` (`telepathy_udp` → `fabric`) | `2,000` | `12,000` (`24,000`) | `165 / 320 / 2,470 µs` | `3,116` | `2,000` | `4,000` | `2,000` | `2,000` | `2,000` | **`0`** |
| **4. Pi 5 → Spark** | Unprivileged UDP `:8850` (`telepathy_udp` → `fabric`) | `2,000` | `12,000` (`24,000`) | `156 / 303 / 860 µs` | `3,297` | `2,000` | `4,000` | `2,000` | `2,000` | `2,000` | **`0`** |
| **5a. Concurrent Pi 5 → Spark (L2)** | Raw L2 `0x88B5` (simultaneous on Spark `fabric`) | `1,000` | `6,000` (`12,000`) | `— / 453 µs / —` | `2,204` | `1,000` | `2,000` | `1,000` | `1,000` | `1,000` | **`0`** |
| **5b. Concurrent Pi 5 → Spark (UDP)** | Unprivileged UDP `:8850` (simultaneous on Spark `fabric`) | `1,000` | `6,000` (`12,000`) | `143 / 302 / 733 µs` | `3,306` | `1,000` | `2,000` | `1,000` | `1,000` | `1,000` | **`0`** |
| **Total Passing Live Runs (`2026-12-11`)** | **Raw L2 `0x88B5` + Unprivileged UDP `:8850`** | **`10,000`** | **`60,000` (`120,000` frames)** | **`143–468 µs`** | **`2,135–5,510`** | **`10,000`** | **`20,000`** | **`10,000`** | **`10,000`** | **`10,000`** | **`0`** |

- **Spark Concurrent Dual-Ingress Server Output (Run 5a + 5b):** `TELEPATHY_FABRIC_DONE frames=12000 l2_frames=6000 udp_frames=6000 ok=2000 cas_rej=4000 rkey_deny=2000 cap_deny=2000 graft_ok=2000` (combined throughput `5,510 ops/sec` across both transports into one shared 4 MiB blackboard).
- **Honest Note on Connectionless UDP Reliability:** An initial attempt at Run 4 immediately after Run 3 failed on a single lost UDP datagram (`TELEPATHY_UDP_SOAK: FAIL step=4`, `rc=14`) because `telepathy_udp.om` intentionally performs zero retries on connectionless UDP; the standalone clean Run 4 passed all `12,000 / 12,000` wire operations with `0` drops (`avg_rtt_us=303`, `min_rtt_us=156`, `max_rtt_us=860`).
- **Negative Controls Rejected (`2026-12-11`):** **`40,000 / 40,000` (`100.0%`)**.

---

## 4. Boundary Summary

| Capability | Status (`2026-12-11`) | Evidence |
|---|---|---|
| **Multi-host pure-OM Ethernet L2 `0x88B5` + UDP `:8850` fabric (`Spark` ↔ `Pi 5`)** | **`PASS`** (`MULTI_HOST_ETHERNET_FABRIC_PASS`) | `120,000` live physical frames (`0` drops), `143–468 µs` RTT, `40,000/40,000` negative controls rejected |
| **Lean 4 formal proofs + `omega-inspector scan --strict`** | **`PASS`** | `48/48` Lean 4 theorems (`0 sorry`, `0 native_decide`, standard axioms, `10/10` broken-model negative controls); `CLEAN` static scan |
| **2-host hardware ConnectX-7 RDMA / RoCEv2 NIC-bypass soak (and ConnectX-7 QSFP loopback)** | **`BLOCKED_HARDWARE`** (`NOT_RUN`) | Single ConnectX-7 host (`spark-b87b`), both QSFP112 ports `Cable unplugged`, `cx7-pcie-hotplug` hot-removed all 4 PFs (`ibv_devices` empty), zero second RDMA peer |
