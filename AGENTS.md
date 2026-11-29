# Omega Telepathy (`omega-telepathy`)

Canonical repository for the **Omega Telepathy** unified multi-host zero-header fabric (`src/telepathy.om`, `src/telepathy_l2.om`, `src/telepathy_mac.om`).

## Rules
1. **100% Pure Seeded OM-2:** Zero `.c`, zero `.h`, zero `gcc`, zero `libc`, zero Linux `rdma_rxe` / `libibverbs`, and zero Python on the runtime path.
2. **Unified 96-byte Telepathy payload:** Every node (Spark, Pi 5, MacBook, and bare-metal Aienux `SPARK.EFI`) shares the exact same 96-byte zero-header `raddr` + 128-bit Goldilocks Poseidon2-`E2M1` per-aperture capability MAC payload.
3. **Lean 4 base gate:** `proofs/OmkBaseProofs.lean` must remain `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]` (or `[]`), and retain all broken-model negative controls (`negative_controls: PASS`).
4. **License & Notice:** Canonical `Apache-2.0 WITH LLVM-exception` (`LICENSE` SHA-256 `c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2`) + `NOTICE`.
5. **Interplane first, then GitHub:** Land on `spark:git/omega-telepathy.git` `main` first, then mirror to `github.com/drakestapleton/omega-telepathy`.
