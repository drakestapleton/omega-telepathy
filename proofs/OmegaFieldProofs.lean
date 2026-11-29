/-
  OmegaFieldProofs.lean -- Lean 4 Kernel-Verified Proofs for OMEGA-FIELD v1.0 (OMFD)
  Zero sorry, zero native_decide, standard core axioms only.
  Covers Section 7 of specs/OMEGA_FIELD_V1.md (8 theorems + 2 broken-model negative controls).
-/

namespace OmegaField

def GL_P : Nat := 18446744069414584321
def PACK56_BOUND : Nat := 2 ^ 56
def MAX_HEAL_TRIALS : Nat := 256

/-- Bijective 56-bit limb packing of 7 bytes (little-endian). -/
def pack56 (b0 b1 b2 b3 b4 b5 b6 : Nat) : Nat :=
  (b0 % 256)
  + (b1 % 256) * 256
  + (b2 % 256) * 65536
  + (b3 % 256) * 16777216
  + (b4 % 256) * 4294967296
  + (b5 % 256) * 1099511627776
  + (b6 % 256) * 281474976710656

/-- Extract byte `k` (0..6) from a 56-bit limb. -/
def unpack56Byte (v k : Nat) : Nat :=
  (v / (256 ^ k)) % 256

/-- 1. pack56_range_canonical: every 7-byte tuple packs strictly below 2^56 < GL_P,
    with top byte (bits 56..63) equal to 0 and exact byte-0 roundtrip. -/
theorem pack56_range_canonical (b0 b1 b2 b3 b4 b5 b6 : Nat) :
    pack56 b0 b1 b2 b3 b4 b5 b6 < PACK56_BOUND ∧
    PACK56_BOUND < GL_P ∧
    pack56 b0 b1 b2 b3 b4 b5 b6 / PACK56_BOUND = 0 ∧
    unpack56Byte (pack56 b0 b1 b2 b3 b4 b5 b6) 0 = b0 % 256 := by
  unfold pack56 PACK56_BOUND GL_P unpack56Byte
  omega

/-- 2. pack56_overflow_detects_high_bit_error: any corrupted limb in [2^56, GL_P - 1]
    triggers non-zero high byte (limb / 2^56 != 0) deterministically. -/
theorem pack56_overflow_detects_high_bit_error (limb : Nat)
    (h_lo : PACK56_BOUND ≤ limb) (h_hi : limb < GL_P) :
    limb / PACK56_BOUND ≠ 0 := by
  unfold PACK56_BOUND GL_P at *
  omega

/-- Vandermonde evaluation point alpha_i = i + 2. -/
def alpha (i : Nat) : Nat := i + 2

/-- 3. vandermonde_pair_invertible: for distinct rows i1 != i2 in 0..254,
    alpha i1 != alpha i2 and both lie strictly inside (0, GL_P), so their
    2x2 Vandermonde determinant (alpha i2 - alpha i1) is non-zero mod GL_P. -/
theorem vandermonde_pair_invertible (i1 i2 : Nat)
    (h1 : i1 ≤ 254) (h2 : i2 ≤ 254) (hne : i1 ≠ i2) :
    alpha i1 ≠ alpha i2 ∧
    0 < alpha i1 ∧ alpha i1 < GL_P ∧
    0 < alpha i2 ∧ alpha i2 < GL_P ∧
    (alpha i2 + GL_P - alpha i1) % GL_P ≠ 0 := by
  unfold alpha GL_P
  omega

/-- 4. vandermonde_k_unique_solution (degree < 2 linear form):
    two linear polynomials agreeing on two distinct evaluation points are identical. -/
theorem vandermonde_k_unique_solution (v0 v1 w0 w1 a1 a2 : Int)
    (hne : a1 ≠ a2)
    (h1 : v0 + v1 * a1 = w0 + w1 * a1)
    (h2 : v0 + v1 * a2 = w0 + w1 * a2) :
    v0 = w0 ∧ v1 = w1 := by
  have hsub : v1 * a1 - v1 * a2 = w1 * a1 - w1 * a2 := by omega
  have hdiff : (v1 - w1) * (a1 - a2) = 0 := by
    rw [Int.sub_mul, Int.mul_sub, Int.mul_sub]
    omega
  have ha : a1 - a2 ≠ 0 := by omega
  have hv1 : v1 = w1 := by
    rcases Int.mul_eq_zero.mp hdiff with h | h
    · omega
    · exact absurd h ha
  subst hv1
  constructor
  · omega
  · rfl

/-- Model of static anchor snap on a byte array: anchor positions snap to reference. -/
def snapByte (isAnchor : Bool) (refByte gotByte : Nat) : Nat :=
  if isAnchor then refByte else gotByte

/-- 5. anchor_snap_idempotent: snapping a valid frame leaves every byte unchanged,
    and snapping any frame twice is identical to snapping once. -/
theorem anchor_snap_idempotent (isAnchor : Bool) (refByte gotByte : Nat) :
    snapByte isAnchor refByte (snapByte isAnchor refByte gotByte) =
      snapByte isAnchor refByte gotByte ∧
    snapByte isAnchor refByte refByte = refByte := by
  cases isAnchor <;> simp [snapByte]

/-- Tier-1 limb splice selector: pick copy A if its high byte is 0, else copy B. -/
def spliceLimb (limbA limbB : Nat) : Nat :=
  if limbA / PACK56_BOUND = 0 then limbA else limbB

/-- 6. splice_fusion_completeness: if copy A is uncorrupted (or its corruption sets
    top byte != 0 while copy B holds the valid transmitted limb), spliceLimb
    deterministically recovers the exact transmitted limb. -/
theorem splice_fusion_completeness (tx limbA limbB : Nat)
    (h_tx : tx < PACK56_BOUND)
    (h_disjoint : (limbA = tx) ∨ (limbA / PACK56_BOUND ≠ 0 ∧ limbB = tx)) :
    spliceLimb limbA limbB = tx := by
  unfold spliceLimb PACK56_BOUND at *
  rcases h_disjoint with hA | ⟨hAbad, hB⟩
  · subst hA
    split <;> omega
  · simp [hAbad, hB]

/-- Bounded trial counter update in omfd_heal_ball. -/
def boundedStep (trials : Nat) : Nat :=
  if trials < MAX_HEAL_TRIALS then trials + 1 else trials

/-- 7. healer_bounded_work_invariant: starting from <= MAX_HEAL_TRIALS, every
    step preserves trials <= MAX_HEAL_TRIALS (strictly bounded work <= 256). -/
theorem healer_bounded_work_invariant (trials : Nat)
    (h : trials ≤ MAX_HEAL_TRIALS) :
    boundedStep trials ≤ MAX_HEAL_TRIALS := by
  unfold boundedStep MAX_HEAL_TRIALS at *
  split <;> omega

/-- Acceptance predicate for GATE_HEALED_OK (Gate 64 arity + Poseidon2 seal >= 3). -/
def healerAccepts (gate64Ok : Bool) (sealMatches : Nat) : Bool :=
  gate64Ok && decide (sealMatches ≥ 3)

/-- 8. healer_gate64_omh08_soundness: any accepted repaired frame satisfies both
    Gate 64 stack-arity safety and >= 3-of-4 Poseidon2 seal limb equality. -/
theorem healer_gate64_omh08_soundness (gate64Ok : Bool) (sealMatches : Nat)
    (h : healerAccepts gate64Ok sealMatches = true) :
    gate64Ok = true ∧ sealMatches ≥ 3 := by
  unfold healerAccepts at h
  cases gate64Ok
  · simp at h
  · simp at h
    exact ⟨rfl, h⟩

/-- 9. NEGATIVE CONTROL 1 (neg_duplicate_row_singular):
    Repeating the same rlnc_row twice for K = 2 yields a singular system
    where distinct secrets (v0, v1) != (w0, w1) produce identical coded rows. -/
theorem neg_duplicate_row_singular (row_i : Nat) :
    ∃ v0 v1 w0 w1 : Int,
      (v0 ≠ w0 ∨ v1 ≠ w1) ∧
      v0 + v1 * (alpha row_i : Int) = w0 + w1 * (alpha row_i : Int) := by
  refine ⟨alpha row_i, 0, 0, 1, ?_, ?_⟩
  · right; decide
  · omega

/-- 10. NEGATIVE CONTROL 2 (neg_unsealed_hamming_ball_unsound):
    Gate 64 arity checking WITHOUT Poseidon2 OMH08 seal accepts distinct 1-token
    swaps (Slot 778 `9*x` vs Slot 779 `7*x`, both pop=1, push=1, sort=A64). -/
def slotMeta (slot : Nat) : Nat × Nat × Nat :=
  if slot = 778 then (1, 1, 2)
  else if slot = 779 then (1, 1, 2)
  else (0, 0, 0)

theorem neg_unsealed_hamming_ball_unsound :
    (778 : Nat) ≠ 779 ∧ slotMeta 778 = slotMeta 779 := by
  constructor
  · decide
  · rfl

end OmegaField

#print axioms OmegaField.pack56_range_canonical
#print axioms OmegaField.pack56_overflow_detects_high_bit_error
#print axioms OmegaField.vandermonde_pair_invertible
#print axioms OmegaField.vandermonde_k_unique_solution
#print axioms OmegaField.anchor_snap_idempotent
#print axioms OmegaField.splice_fusion_completeness
#print axioms OmegaField.healer_bounded_work_invariant
#print axioms OmegaField.healer_gate64_omh08_soundness
#print axioms OmegaField.neg_duplicate_row_singular
#print axioms OmegaField.neg_unsealed_hamming_ball_unsound
