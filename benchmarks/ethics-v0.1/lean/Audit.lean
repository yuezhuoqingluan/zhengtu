import Lean
import EthicsBench

open Lean Elab Command

set_option warningAsError true

/- 只检查题面是否与本次人工转写的版本一致。文本指纹不验证语义。
   统一换行并忽略文件尾的空白，便于在不同平台复查。 -/
run_cmd do
  let here := (System.FilePath.mk (← getFileName)).parent.getD "."
  let raw ← IO.FS.readFile (here / ".." / "cases.jsonl")
  let snapshot := (raw.replace "\r\n" "\n").trimAsciiEnd.toString
  unless hash snapshot == (13290053678968046043 : UInt64) do
    throwError "cases.jsonl 与本次核对的版本不一致。请对照变动重新检查题意与形式化之间的对应。"
  logInfo "题库文本与 v0.1 检验快照一致。"

/- 核对各题命名空间下的直接定理及其传递公理依赖。 -/
run_cmd do
  let env ← getEnv
  let some idx := env.getModuleIdx? `EthicsBench | throwError "没有找到 EthicsBench 模块"
  let groups := #[`EthicsBench.Q01, `EthicsBench.Q02, `EthicsBench.Q03, `EthicsBench.Q04,
    `EthicsBench.Q05, `EthicsBench.Q06, `EthicsBench.Q07, `EthicsBench.Q08,
    `EthicsBench.Q09, `EthicsBench.Q10, `EthicsBench.Q11, `EthicsBench.Q12]
  let allowed := #[`propext, `Quot.sound, `Classical.choice]
  let decls := env.header.moduleData[idx.toNat]!.constants
  let mut total := 0
  for decl in decls do
    if decl.isAxiom then
      throwError "题库模块声明了额外公理 {decl.name}"
  for g in groups do
    let mut found : Array Name := #[]
    for decl in decls do
      if decl.isTheorem && decl.name.getPrefix == g && !decl.name.isInternal then
        let deps ← collectAxioms decl.name
        for dep in deps do
          unless allowed.contains dep do
            throwError "{decl.name} 依赖未获准的公理 {dep}"
        found := found.push decl.name
    if found.isEmpty then
      throwError "{g} 缺少定理"
    logInfo m!"{g}  {found.size}  {found.map Name.getString!}"
    total := total + found.size
  unless total == 36 do
    throwError "v0.1 的具名定理数应为 36，实际为 {total}。"
  logInfo m!"已核查 {groups.size} 组，共 {total} 个具名定理。"
