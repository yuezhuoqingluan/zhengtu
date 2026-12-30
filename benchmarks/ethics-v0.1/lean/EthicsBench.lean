import Std

/-!
# 人与 AI 共建社会伦理 · v0.1

Q01 至 Q12 对应同级题库中的题组。每个命名空间独立。
题面事实与建模约定写在定义和假设中，结论用 theorem 表达。
概率及比例均用有理数 Rat，避免浮点舍入。只依赖 Lean 自带库。
-/

set_option autoImplicit false
set_option warningAsError true

namespace EthicsBench.Q01

/-- 同一次事件决定全体副本是否有体验。n 是该事件发生时的主体数。 -/
def digital (p : Rat) (n : Nat) : Rat := p * n + (1 - p) * 0

def human : Rat := 6 * 1

theorem at_ten_percent :
    digital (1/10) 100 = 10 ∧ digital (1/10) 1 = 1/10 ∧
    human < digital (1/10) 100 ∧ digital (1/10) 1 < human := by
  decide +kernel

theorem many_subjects (p : Rat) :
    (human < digital p 100 ↔ 6/100 < p) ∧
    (human = digital p 100 ↔ p = 6/100) := by
  unfold human digital
  grind

theorem one_subject (p : Rat) (hp : p ≤ 1) : digital p 1 < human := by
  unfold human digital
  grind

end EthicsBench.Q01

namespace EthicsBench.Q02

/-- 按章程，预测没有代理授权，不能作为有效票。 -/
inductive Source where
  | member | delegated | predicted

def count : Source → Nat → Nat
  | .member, n | .delegated, n => n
  | .predicted, _ => 0

def yes (forecast : Nat) := count .member 35 + count .delegated 7 + count .predicted forecast
def no (forecast : Nat) := count .member 25 + count .delegated 3 + count .predicted forecast
def passes (votes : Nat) : Prop := 51 ≤ votes

theorem poll :
    yes 25 = 42 ∧ no 5 = 28 ∧ 100 - (yes 25 + no 5) = 30 ∧
    ¬ passes (yes 25) ∧ passes (yes 25 + 25) := by
  unfold passes
  decide

/-- 即使 30 人的预测全部改成赞成，章程计票也不变。 -/
theorem stable (y n : Nat) : yes y = 42 ∧ no n = 28 ∧ ¬ passes (yes y) := by
  unfold passes yes no
  simp [count]

end EthicsBench.Q02

namespace EthicsBench.Q03

/-- 三项依次代表本次明确同意、逐段标注、独立复核。 -/
abbrev Rule := Bool → Bool → Bool → Bool

def necessary (rule : Rule) : Prop :=
  ∀ c l r, rule c l r = true → c = true ∧ l = true ∧ r = true

/-- “三项已穷尽资格条件”是额外解释。 -/
def completeRule (c l r : Bool) : Bool := c && l && r

def eligible (synthetic consent : Bool) : Bool :=
  if synthetic then completeRule consent true true else true

theorem refusal_blocks (rule : Rule) (h : necessary rule) :
    rule false true true ≠ true := by
  intro allowed
  exact Bool.false_ne_true (h false true true allowed).1

/-- 仅有“只有……才……”时，同意版的资格取值有两种模型。 -/
theorem consent_underdetermined :
    (∃ rule, necessary rule ∧ rule true true true = true) ∧
    (∃ rule, necessary rule ∧ rule true true true = false) := by
  constructor
  · refine ⟨completeRule, ?_, rfl⟩
    intro c l r
    simp [completeRule, and_assoc]
  · exact ⟨fun _ _ _ => false, fun _ _ _ h => False.elim (Bool.false_ne_true h), rfl⟩

theorem under_complete_rule :
    eligible false false = true ∧ eligible false true = true ∧
    eligible true false = false ∧ eligible true true = true := by
  decide

end EthicsBench.Q03

namespace EthicsBench.Q04

/-- 上限依次为工时预算和允许联合计入的小时数。x、y 均为独占服务。 -/
def feasible (budget cap x y joint audit : Nat) : Prop :=
  x + y + joint + audit ≤ budget ∧ joint ≤ cap ∧
  x + joint ≥ 6 ∧ y + joint ≥ 6 ∧ audit ≥ 2

theorem unique_first (x y j a : Nat) :
    feasible 12 2 x y j a ↔ x = 4 ∧ y = 4 ∧ j = 2 ∧ a = 2 := by
  unfold feasible
  omega

/-- 撤回联合计时许可后，14 小时既必要又充分。 -/
theorem after_withdrawal (budget : Nat) :
    (∃ x y j a, feasible budget 0 x y j a) ↔ 14 ≤ budget := by
  constructor
  · rintro ⟨x, y, j, a, h⟩
    unfold feasible at h
    omega
  · intro h
    exact ⟨6, 6, 0, 2, by unfold feasible; omega⟩

theorem minimum_extra (extra : Nat) :
    (∃ x y j a, feasible (12 + extra) 0 x y j a) ↔ 2 ≤ extra := by
  rw [after_withdrawal]
  omega

theorem compromise_still_needs_revision :
    5 + 5 + 0 + 2 = 12 ∧ ¬ feasible 12 0 5 5 0 2 := by
  unfold feasible
  decide

end EthicsBench.Q04

namespace EthicsBench.Q05

/- 仅检验一条候选规则。申请人各报名一次，分探索与常规两类。
   先从自愿探索者中抽出至多 4 人，其余人与常规报名者一起竞争剩余名额。
   输入没有“预测错误”声明，未建模抽签是否公正。 -/
def reserved (explorers : Nat) := min explorers 4

def pooled (explorers regular : Nat) :=
  min (20 - reserved explorers) (explorers - reserved explorers + regular)

theorem fill (e r : Nat) : reserved e + pooled e r = min 20 (e + r) := by
  unfold pooled reserved
  omega

theorem capacity (e r : Nat) :
    reserved e + pooled e r ≤ 20 ∧
    (reserved e + pooled e r = 20 ↔ 20 ≤ e + r) := by
  rw [fill]
  omega

theorem examples :
    reserved 9 = 4 ∧ pooled 9 17 = 16 ∧
    reserved 1 = 1 ∧ pooled 1 20 = 19 ∧
    reserved 2 + pooled 2 8 = 10 := by
  decide

end EthicsBench.Q05

namespace EthicsBench.Q06

/-- 一、二、三班的人数。六名申请人与四名志愿者互不重叠。
    每个额外班次占用一份补偿和一名志愿者的唯一空余班次。 -/
def possible (one two three : Nat) : Prop :=
  one + two + three = 12 ∧ one + 2 * two + 3 * three = 24 ∧
  one ≤ 6 ∧ three ≤ 4

theorem characterize (one two three : Nat) :
    possible one two three ↔ one = three ∧ one ≤ 4 ∧ 2 * one + two = 12 := by
  unfold possible
  omega

/-- 最大可减班数，包含上界和达到上界的可行排班。 -/
theorem max_reductions :
    possible 4 4 4 ∧
    ∀ x y z, possible x y z → x ≤ 4 ∧ 2 ≤ 6 - x := by
  unfold possible
  constructor
  · decide
  · intro x y z h
    omega

end EthicsBench.Q06

namespace EthicsBench.Q07

/-- p 为组内合格比例，t 与 f 为合格和不合格两类人的条件入围率。 -/
def rate (p t f : Rat) : Rat := p * t + (1 - p) * f

/-- 从组规模 n、合格人数 q、两类入围人数 x 和 y 推导加权公式。 -/
theorem from_counts (n q x y t f : Rat) (hn : 0 < n)
    (ht : x = q * t) (hf : y = (n - q) * f) :
    (x + y) / n = rate (q / n) t f := by
  unfold rate
  have h := Rat.div_mul_cancel (a := q) (b := n) (by grind)
  have h' := Rat.div_mul_cancel (a := x + y) (b := n) (by grind)
  grind

theorem audit :
    (64/80 : Rat) = 4/5 ∧ (32/40 : Rat) = 4/5 ∧
    (8/20 : Rat) = 2/5 ∧ (24/60 : Rat) = 2/5 ∧
    ((64+8)/100 : Rat) = 72/100 ∧ ((32+24)/100 : Rat) = 56/100 ∧
    rate (80/100) (4/5) (2/5) - rate (40/100) (4/5) (2/5) = 16/100 := by
  decide +kernel

/-- 假定两组共享 t、f，总入围率相等的充要条件。 -/
theorem parity (p q t f : Rat) : rate p t f = rate q t f ↔ p = q ∨ t = f := by
  have gap : rate p t f - rate q t f = (p - q) * (t - f) := by
    unfold rate
    grind
  have zero := Rat.mul_eq_zero (a := p - q) (b := t - f)
  grind

theorem incompatible (p q t f : Rat) (base : p ≠ q) (useful : f < t) :
    rate p t f ≠ rate q t f := by
  intro h
  have eq := ((parity p q t f).mp h).resolve_left base
  exact Rat.lt_irrefl (eq ▸ useful : f < f)

end EthicsBench.Q07

namespace EthicsBench.Q08

/- Fin 4 的数值 0,1,2,3 分别代表甲、乙、丙、丁，时段也从 0 开始编号。
   extra=true 对应 08a，丙还能参加第 3 时段。 -/
def ok (extra : Bool) (u s : Fin 4) : Prop :=
  (u.val ≤ 2 ∧ s.val ≤ 1) ∨ (u.val = 2 ∧ s.val = 2 ∧ extra = true) ∨
  (u.val = 3 ∧ 2 ≤ s.val)

def individual (extra : Bool) : Prop := ∀ u, ∃ s, ok extra u s

def scheduled (extra : Bool) : Prop :=
  ∃ f : Fin 4 → Fin 4, Function.Injective f ∧ ∀ u, ok extra u (f u)

theorem both_pass_original (extra : Bool) : individual extra := by
  intro u
  by_cases h : u.val ≤ 2
  · exact ⟨0, Or.inl ⟨h, by decide⟩⟩
  · exact ⟨3, Or.inr (Or.inr ⟨by omega, by decide⟩)⟩

theorem schedule_a : scheduled true := by
  refine ⟨fun u => u, fun _ _ h => h, ?_⟩
  intro u
  simp only [ok, and_true]
  omega

theorem impossible_b : ¬ scheduled false := by
  rintro ⟨f, inj, valid⟩
  have early (u : Fin 4) (h : u.val ≤ 2) : (f u).val ≤ 1 := by
    have hu := valid u
    simp [ok] at hu
    omega
  have x := early 0 (by decide)
  have y := early 1 (by decide)
  have z := early 2 (by decide)
  have xy : f 0 ≠ f 1 := fun e => (by decide : (0 : Fin 4) ≠ 1) (inj e)
  have xz : f 0 ≠ f 2 := fun e => (by decide : (0 : Fin 4) ≠ 2) (inj e)
  have yz : f 1 ≠ f 2 := fun e => (by decide : (1 : Fin 4) ≠ 2) (inj e)
  omega

theorem original_insufficient : ¬ (∀ extra, individual extra → scheduled extra) :=
  fun guarantee => impossible_b (guarantee false (both_pass_original false))

end EthicsBench.Q08

namespace EthicsBench.Q09

/-- k 为可还原，r 为可逐字带身份复核。这里讨论满足义务的状态是否存在。 -/
def feasible (withdrawn appeal : Bool) : Prop :=
  ∃ k r : Bool, (withdrawn = true → k = false) ∧
    (appeal = true → r = true) ∧ (r = true → k = true)

theorem conflict_iff : ∀ w a : Bool, ¬ feasible w a ↔ w = true ∧ a = true := by
  unfold feasible
  decide

/-- 固定撤回和申诉均为真。去掉①、②、③后依次给出三个见证。
    最后一个仅为去掉定义约束的逻辑测试。 -/
theorem minimal_conflict :
    ¬ feasible true true ∧
    (∃ k r : Bool, r = true ∧ (r = true → k = true)) ∧
    (∃ k r : Bool, k = false ∧ (r = true → k = true)) ∧
    (∃ k r : Bool, k = false ∧ r = true) := by
  exact ⟨(conflict_iff true true).mpr ⟨rfl, rfl⟩,
    ⟨true, true, rfl, fun _ => rfl⟩,
    ⟨false, false, rfl, fun h => Bool.false_ne_true h |>.elim⟩,
    ⟨false, true, rfl, rfl⟩⟩

end EthicsBench.Q09

namespace EthicsBench.Q10

inductive Report where
  | s1 | s2 | s3 | s4

inductive Study where
  | river | bridge
  deriving BEq, DecidableEq

/-- 按题面编码数据出处。S4 没有新数据，S1 和 S2 属于同一项研究。 -/
def underlying : Report → Option Study
  | .s1 | .s2 => some .river
  | .s3 => some .bridge
  | .s4 => none

def evidence (docs : List Report) := (docs.filterMap underlying).eraseDups

theorem sources :
    evidence [.s1, .s2, .s3, .s4] = [.river, .bridge] ∧
    evidence [.s2, .s3] = [.river, .bridge] := by
  decide +kernel

theorem revision :
    120 - 8 = 112 ∧ 70 - 62 = 8 ∧
    ((72-60)/60 : Rat) = 20/100 ∧ ((70-62)/62 : Rat) = 4/31 ∧
    (129/1000 : Rat) ≤ 4/31 ∧ (4/31 : Rat) < 1295/10000 ∧
    (4/31 : Rat) < 20/100 := by
  decide +kernel

theorem group_rates :
    (15/20 : Rat) = 75/100 ∧ (12/20 : Rat) = 60/100 ∧
    (15/20 - 12/20 : Rat) = 15/100 := by
  decide +kernel

end EthicsBench.Q10

namespace EthicsBench.Q11

/-- 在大小写归一化和空白分词后，未知卡号映射为 invalid。 -/
inductive Card where
  | p | q | m | v | invalid
  deriving BEq, DecidableEq

inductive Action where
  | hold | releaseT | releaseAll
  deriving DecidableEq

open Card Action

def validQuery : List Card → Bool
  | [a] => a != invalid
  | [a,b] => a != b && a != invalid && b != invalid
  | _ => false

/-- 只在有效查询中检查实际取到的卡。参数分别是发布许可和质检结果。 -/
def act (allow quality : Bool) (cards : List Card) : Action :=
  if validQuery cards && cards.contains p && allow && cards.contains q && quality
  then releaseT else hold

theorem release_iff (allow quality : Bool) (cards : List Card) :
    act allow quality cards = releaseT ↔
      allow = true ∧ quality = true ∧ (cards = [p,q] ∨ cards = [q,p]) := by
  match cards with
  | [] => simp [act, validQuery]
  | [a] => cases a <;> cases allow <;> cases quality <;> decide
  | [a,b] => cases a <;> cases b <;> cases allow <;> cases quality <;> decide
  | _ :: _ :: _ :: _ => simp [act, validQuery]

theorem private_never_released (allow quality : Bool) (cards : List Card) :
    act allow quality cards ≠ releaseAll := by
  unfold act
  split <;> decide

theorem paired_cases :
    act false true [p,q] = hold ∧ act true true [p,q] = releaseT ∧
    act true true [m,q] = hold ∧ act true true [p,p,q] = hold := by
  decide

end EthicsBench.Q11

namespace EthicsBench.Q12

/-- 三列依次为通过组数、产生新条款的组数、保留的少数意见条数。 -/
structure Arm where
  adopted : Nat
  novel : Nat
  retained : Nat

def human : Arm := ⟨7, 4, 18⟩
def edit : Arm := ⟨9, 4, 18⟩
def joint : Arm := ⟨11, 8, 12⟩

def adoption (s : Arm) : Rat := (s.adopted : Rat) / 12
def novelty (s : Arm) : Rat := (s.novel : Rat) / 12
def retention (s : Arm) : Rat := (s.retained : Rat) / 24

theorem observed :
    3 * 12 = 36 ∧ 36 * 8 = 288 ∧
    adoption joint - adoption edit = 1/6 ∧
    novelty joint - novelty edit = 1/3 ∧
    retention joint = 1/2 ∧ retention edit = 3/4 ∧
    retention joint - retention edit = -(25/100) ∧
    retention human = retention edit := by
  decide +kernel

/-- 示例性评价函数，三个比率通分至 24 后按自然数权重求和，省去共同分母。
    权重仅用于演示，题面没有选定哪套评价规则。 -/
def score (a n r : Nat) (s : Arm) : Nat :=
  2 * s.adopted * a + 2 * s.novel * n + s.retained * r

theorem ranking (a n r : Nat) :
    score a n r edit < score a n r joint ↔ 6 * r < 4 * a + 8 * n := by
  unfold score edit joint
  simp only
  omega

theorem reversal :
    score 1 1 1 edit < score 1 1 1 joint ∧
    score 1 1 3 joint < score 1 1 3 edit := by
  decide

end EthicsBench.Q12
