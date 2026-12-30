# 文明的未来：Lean4 社会伦理学

## 研究起点

本项目的基本假设是，AI 将重塑社会伦理，人类与 AI 将共同参与新规范的形成。我们希望弄清楚，AI 在什么条件下能提出人类尚未想到的规则，受影响的人又如何质疑、修改或否决这些提案。

其中一个研究子题是评测前沿模型参与伦理研究的能力。如果 AI 协作提高了公约通过率，最终文本保留的少数意见却减少了，该怎样评价它的贡献？未来开发伦理学研究 Agent 时，也可以用这些题目检验它能否核对证据、追踪条款来源，并在授权范围内行动。

[人机共建社会伦理评测题本](benchmarks/ethics-v0.1/题本.md) · [评审手册](benchmarks/ethics-v0.1/评审手册.md) · [Lean 4 检验报告](benchmarks/ethics-v0.1/lean/README.md)

## Lean 4 能为社会伦理学证明什么？

*研究进展综述 · 检索截至 2026 年 12 月 29 日*

**Lean 4 已经能帮助研究者找出伦理论证中隐藏的假设，检验公平原则能否同时成立。** 下文选取九个案例。前四个直接讨论伦理原则，中间四个研究制度公平，最后一个展示了验证过的隐私算法如何进入实际服务。

假设你还不知道自己会处于社会的哪个位置。两种制度分别给处境不同的两个人带来 `(1, 1)` 和 `(0, 3)` 的收益。你会选哪一种？

| 决策原则 | 制度甲 (1, 1) | 制度乙 (0, 3) | 选择 |
| --- | ---: | ---: | --- |
| 尽量提高处境最差者的收益 | 最低为 1 | 最低为 0 | 甲 |
| 两个位置等概率，风险中性 | 平均为 1 | 平均为 1.5 | 乙 |

这个例子来自对罗尔斯《正义论》的一个 Lean 4 模型。分歧出在如何看待风险和最不利者的处境。Lean 4 是一种编程语言，也是一种证明助手。研究者用它写出前提、结论和推导，让计算机逐步检查。选择哪些前提，仍然需要伦理论证。[模型中的两种选择](https://github.com/EricNiehaus/rawls-theory-of-justice-lean/blob/81e011321dedd244b68189e06e192e477714ad24/Rawls/RawlsTheoryOfJustice.lean#L359-L377) · [Lean 4 官方导论](https://leanprover.github.io/theorem_proving_in_lean4/Introduction/)

## 一、直接研究伦理原则的四个案例

### 1. 分配正义与无知之幕

在 Eric Niehaus 的项目中，“无知之幕”被简化成所有人掌握相同信息。项目还假定所有人按同一规则做决定。两条前提合起来可以推出人人选择一致，却没有指定大家选甲还是选乙。要预测他们会选哪一种，还得说明他们如何权衡风险和收益。[一致性定理](https://github.com/EricNiehaus/rawls-theory-of-justice-lean/blob/81e011321dedd244b68189e06e192e477714ad24/Rawls/RawlsTheoryOfJustice.lean#L57-L73)

这版代码通过了自动构建。仓库披露，形式化和文字由 AI 完成，项目负责人尚未亲自复核。因此，这个例子适合分析论证结构，对罗尔斯原著的解读还需单独评议。[项目说明](https://github.com/EricNiehaus/rawls-theory-of-justice-lean/blob/81e011321dedd244b68189e06e192e477714ad24/README.md) · [构建记录](https://github.com/EricNiehaus/rawls-theory-of-justice-lean/actions/runs/49197979954)

### 2. 人口伦理与未来世代

假设一个社会只有一人，福祉为 10。新增一位福祉为 1 的人，原来那个人的生活没有变化。此时总福祉从 10 升到 11，平均福祉从 10 降到 5.5。按平均值评价，社会变差了。这就违反了“单纯增加原则”，即当新成员的生活值得过、其他人都不受影响时，社会不应变差。[两种评价规则](https://github.com/sjqtentacles/lean-population-ethics/blob/013607b4ea13b259cd095e4beb369ddd868364c2/PopEthics/Models.lean#L16-L70)

PopEthics 项目证明，要推出帕菲特的“令人厌恶的结论”，只需接受单纯增加原则和另外两条前提。第一，社会优劣的排序有传递性。第二，在人数相同的前提下，一个人人平等且总福祉更高的社会优于另一个福祉分配不均的社会。由此可得，无论原本人人享有多高的同等福祉，总能找到一个人口更多、每人福祉仅略高于零的社会，让这套规则判定后者更好。[前提定义](https://github.com/sjqtentacles/lean-population-ethics/blob/013607b4ea13b259cd095e4beb369ddd868364c2/PopEthics/Basic.lean#L37-L53) · [Lean 证明](https://github.com/sjqtentacles/lean-population-ethics/blob/013607b4ea13b259cd095e4beb369ddd868364c2/PopEthics/MereAddition.lean)

项目还用离散福祉模型重新检查了 Arrhenius 的第六不可能性定理。作者区分了“每个社会都能找到一组参数”和“有一组参数对所有社会都适用”，并构造出满足前一种条件、却不满足后一种条件的例子。这个反例能否推翻原定理，还取决于形式定义是否忠实于原文。[两种量词顺序](https://github.com/sjqtentacles/lean-population-ethics/blob/013607b4ea13b259cd095e4beb369ddd868364c2/PopEthics/SixthTheorem.lean#L76-L96) · [反例](https://github.com/sjqtentacles/lean-population-ethics/blob/013607b4ea13b259cd095e4beb369ddd868364c2/PopEthics/SixthTheorem.lean#L386-L405) · [构建记录](https://github.com/sjqtentacles/lean-population-ethics/actions/runs/45758093829)

### 3. 当事人和旁观者干预时，谁需要给出更多理由？

中文项目 EthicsIR 把一个有争议的判断写成公理。在手段和相关事实相同的条件下，当事人介入此事比旁观者承担的论证负担更轻。例如，乙阻止甲做自己的事。若甲和旁观者丙都可以用相同方式制止乙，模型推得甲比丙更容易为这次干预辩护。[中文项目说明](https://github.com/1105623876/EthicsIR/blob/340fcb7cf39fd28c6e6c5f3626dc0cb2f31e8a97/README.md) · [自卫命题](https://github.com/1105623876/EthicsIR/blob/340fcb7cf39fd28c6e6c5f3626dc0cb2f31e8a97/EthicsIR/Consequences.lean#L8-L19)

那同一个人第二次介入，是否一定比第一次更容易辩护？项目构造了两个都符合公理的模型，一个给出更低的论证负担，另一个给出更高的负担。因此，单凭当事人身份，无法推出负担会随介入次数递减。[两种模型的比较](https://github.com/1105623876/EthicsIR/blob/340fcb7cf39fd28c6e6c5f3626dc0cb2f31e8a97/EthicsIR/Countermodels.lean#L14-L24) · [构建记录](https://github.com/1105623876/EthicsIR/actions/runs/50577943632)

### 4. 理想选项消失后，原有义务还成立吗？

Bjørn Kjos-Hanssen 用成绩等级演示了条件义务逻辑中的异常。设 A 优于 B、B 优于 C、C 优于 D。在 A 和 B 中应争取 A，在 C 和 D 中应争取 C。采用 Carmo–Jones 体系中的三条推理规则后，可以推出一个意外结果。当 A 已不可得、B 仍可得时，面对 B、C、D 三个选项，学生应争取 C。

Lean 4 的推导指明了哪三条规则共同产生这一结果。研究者据此可以追问，原本适用的义务在可选范围缩小时是否仍应保留。[2026 年论文第 2、4 节](https://arxiv.org/pdf/2604.17703#page=2) · [Lean 4 中的推导](https://github.com/bjoernkjoshanssen/deontic/blob/ad93b838cba7e0d1bcb5c53467f2f046403506e3/Deontic/canon3.lean#L82-L100)

## 二、把制度公平写成可以检验的条件

### 5. 集体决策能同时满足哪些要求？

EconCSLib 把阿罗不可能定理写入 Lean 4 的可复用证明库。设选民人数有限且至少有一人，备选方案有限且至少有三个。每个人都可以提交任意严格排序，社会也要形成完整且传递的排序。若全体一致的意见必须被尊重，而且任意两项的社会排序只取决于个人对这两项的比较，那么必然存在一位选民，其偏好总能决定社会对任意两项的排序。[模型定义](https://github.com/gametheoryinlean/EconCSLib/blob/6860015295e45a99ffded7f135d4b699c91286a9/EconCSLib/SocialChoice/Voting/Basic.lean#L219-L247) · [阿罗定理](https://github.com/gametheoryinlean/EconCSLib/blob/6860015295e45a99ffded7f135d4b699c91286a9/EconCSLib/SocialChoice/Voting/Arrow.lean#L61-L73) · [EconCSLib 论文（2026）](https://arxiv.org/abs/2606.16144)

### 6. 如何检验选民是否得到了充分代表？

以认可投票为例。假设 100 人选 10 席，每人勾选自己认可的候选人。按比例，30 名选民可以提出一份 3 人名单。如果这 30 人各自一数，都发现自己在 3 人名单中认可的人比在原来 10 人名单中还多，他们就有理由质疑原结果。

Becker、Greger 和 Peters 的研究证明，按这种配额，总能选出一个委员会，让任何群体都找不到一份既符合其席位份额、又让全体成员严格受益的替代名单。这种性质叫作“核心稳定性”。ABCVotingLean 给出了存在性证明。它与阿罗定理可以同时成立，因为这里提交的是认可名单，输出的是一组代表，公平要求也随之改变。[2026 年预印本第 1 节](https://arxiv.org/pdf/2609.11912#page=2) · [核心存在性定理](https://github.com/DominikPeters/ABCVotingLean/blob/1cdea847e12f50c9905b045649ada808263fc8ea/ABCVoting/Existence/HarmonicEntropy/CoreExistence.lean#L15-L22)

### 7. 三个人分物品，公平保证在哪一步失效？

一项名为 EFX 的公平标准允许你更喜欢别人的那一份，但只要从对方那份里任意拿掉一件，你就应当觉得自己的那份至少一样好。这个比较适用于每一对参与者。拿掉物品只是假设，实际分配仍要分完全部物品。

Akrami 等人研究了三个人分不可分物品的情形。只要多得到物品不会降低估值，**至多 7 件时总有符合 EFX 的分法，8 件时已存在反例**。反例允许物品组合影响价值，不能据此否定三人估值可逐件相加时的保证。[2026 年预印本，定理 1.1、1.2](https://arxiv.org/pdf/2604.18216#page=2)

在 7 件物品的计算证明中，Lean 4 验证了“存在反例”与一个逻辑公式有解之间的等价关系。另一个工具 DRAT-trim 核验了该公式无解的证明。两部分合在一起才排除了反例。[附录 F.4](https://arxiv.org/pdf/2604.18216#page=63)

### 8. 四个人分物品，能否给每个人承诺一条底线？

“最大最小份额”提供了另一种标准。假设你先把物品分成五包，再由别人把你最不喜欢的一包给你。无论怎样分包，你都要看最差那包值多少。这个数能达到的最大值，就是你的保障线。

Schwerdtfeger 证明，在四人对物品的估值均非负且可相加时，总能把物品实际分成四份，让每个人都达到自己的保障线。先前的保证要按六包计算，五包能给出更高或相同的底线。作者公开了 Lean 4 的存在性证明，论文没有讨论如何高效找到这种分法。[2026 年预印本及 Lean 附件](https://arxiv.org/abs/2607.18139) · [定理 1](https://arxiv.org/pdf/2607.18139#page=2)

## 三、已有部署记录的相邻应用

### 9. 数据共享时，怎样兑现隐私承诺？

SampCert 团队用 Lean 4 形式化了差分隐私机制及其组合方式，并验证了用于添加随机噪声的离散拉普拉斯和高斯采样算法。项目报告，AWS Clean Rooms 的差分隐私服务已经使用了这项成果。[PLDI 2025 论文](https://pldi25.sigplan.org/details/pldi-2025-papers/45/Verified-Foundations-for-Differential-Privacy) · [项目部署说明](https://github.com/leanprover/SampCert/blob/170f03ac24af288719adb0eb2727516e53ddd61c/README.md)

这里的验证对象是具体机制及其数学保证。能接受多大的隐私损失、谁有权同意数据使用、研究收益由谁分享，仍需结合具体制度做出判断。

## 研究走到了哪一步？

这批案例中，**投票与分配研究已经把 Lean 4 用于检验新结果，直接重构伦理学说的工作则多为小规模公开模型**。后者的主要难题在于解释模型中的收益、义务或论证负担究竟保留了原有伦理概念的哪些含义。

投票研究尤其能看出这种变化。2021 年，Holliday 等人用 Lean 3 研究一种投票规则的性质。后来，SocialChoiceLean 将其中关于 Split Cycle 的定理移植到 Lean 4。到 2026 年，研究者已经在 Lean 4 中建立可复用的社会选择理论库，并验证了上文的委员会存在性新结果。[早期论文](https://arxiv.org/abs/2110.08453) · [移植说明](https://github.com/DominikPeters/SocialChoiceLean/blob/ca72badfb1952512a527ed8f3a6669ce65914e21/README.md) · [委员会选举论文](https://arxiv.org/abs/2609.11912)

回到开头的两种制度。为了让平均收益从 1 增至 1.5，我们是否愿意接受有人从 1 降至 0？Lean 4 能把这项取舍讲清楚。谁有权替承担风险的人作出决定，仍是社会伦理学要回答的问题。

---

*检索与核查范围*　本文定向查阅了 arXiv、会议论文集和 GitHub 上的中英文公开资料，涵盖正义论、人口伦理、条件义务、社会选择、公平分配与差分隐私。只纳入能从论文或项目确认使用 Lean 4 的案例。核对了关键定理、论文附录及部分项目的自动构建记录，未在本机逐项重新编译。所列案例不构成穷尽性统计。
