# AGENTS.md — VLab 2.1.0 工作区维护指南

给接手这个工作区的 agent / 维护者的操作说明。详细背景见 [VLab-中文说明.md](VLab-中文说明.md)，合并清单见 `vlab-extend-report.txt`。

## 这是什么

ChemCollective「Virtual Lab 2.1.0」的桌面版副本（`vlab2.1.0/`），已做三件事：

1. **中文化**：`-l zh` 启动，界面中文（繁体词条），作业数据走中文货架。
2. **中英共用化学数据**：`species.xml / reactions.xml / spectra.xml` 只有一份，货架（`filesystem.xml`）中英各一份。
3. **扩充试剂**：从其他作业包并入了 57 个物种、35 条反应，并在「盐-固体 / 盐-溶液 / 单质 / 其他试剂」等分组里摆好了瓶子。

**与用户交流用中文**。

## 启动 / 运行

```bat
cd /d "D:\Virtual Labs\vlab2.1.0"
"D:\Android Studio\jre\bin\java.exe" -jar vlab.jar -l zh      rem 中文
"D:\Android Studio\jre\bin\java.exe" -jar vlab.jar            rem 英文
"D:\Android Studio\jre\bin\java.exe" -jar vlab-bigfont.jar -l zh   rem 中文 + 大字号
```

或双击 `启动-中文.bat` / `启动-中文-大字体.bat`。

- 工作目录必须是 `vlab2.1.0/`，`assignments/`、`lang.xml` 都按相对路径找。
- **所有 XML/语言文件只在启动时读一次**，改完必须重启程序。
- 本机 Java 是 OpenJDK 1.8（`D:\Android Studio\jre`）；`-Dsun.java2d.uiScale` 在它上面无效（实测）。
- 启动时 stderr 里的 `FileNotFoundException: lang_ar.xml / lang_el.xml / lang_ru.xml / lang_he.xml` 是程序固定去试这几个词条文件，**无害**；除此之外不应有异常。

## 目录 / 文件

| 路径 | 说明 |
|---|---|
| `vlab2.1.0/vlab.jar` | 原版 jar（2014），**不要原地修改** |
| `vlab2.1.0/vlab-bigfont.jar` | 字号补丁副本（11→15、10→14 点，去掉签名），可删可重建 |
| `vlab2.1.0/工具-改字号.ps1` | 生成任意字号 `vlab-N.jar` 的脚本（UTF-8 **带 BOM**，Windows PowerShell 5.1 才认得中文注释） |
| `vlab2.1.0/lang.xml`、`language.xml` | 界面词条（`<term en="..." zh="..."/>`），UTF-8 **带 BOM**，别随意去 BOM |
| `vlab2.1.0/RepositoryIndex_en.xml`、`RepositoryIndex_zh.xml` | 「载入作业」的索引；程序找 `RepositoryIndex_<lang>.xml`，缺了会导致载入作业空白 |
| `vlab2.1.0/启动-中文.bat` 等 | GBK 编码；写成 UTF-8 时中文注释会被 cmd 当命令执行 |
| `vlab2.1.0/assignments/Default*.xml` | 作业入口文件（见下） |
| `vlab2.1.0/assignments/default/` | **共享知识库**：species/reactions/spectra + 英文货架 filesystem |
| `vlab2.1.0/assignments/default_zh/` | 现在**只剩** `filesystem.xml`（中文货架） |
| `VLab-中文说明.md` | 全部实测结论、字段说明、改法 |
| `vlab-extend-report.txt` | 并入的 57 个物种/35 条反应原始清单 |

`.git` 里已有 `init commit`（原版）和之后几次提交；改动前先 `git status` / `git diff`，不要用 `git checkout/restore` 覆盖用户未提交的改动。当前未提交的可能就是刚做的分组调整。

## 启动入口与语言机制（重要）

- `assignments/Default.xml` 是默认入口。`-l zh` 时程序先看 `assignments/Default_zh.xml` 是否存在，存在就**改用它**（代码：`Default_<lang>.xml`）；不存在退回 `Default.xml`。语言代码写 `zh`，**不是** `zh-CN`。
- `Default_zh.xml` 现在：`filesystem="default_zh/filesystem.xml"`，而 `species/reactions/spectra` 都指向 `default/`（共用）。
  `Default_en.xml` / `Default.xml` 全部指向 `default/`。
- 界面词条来自根目录 `lang.xml`（`language.xml` 只列词条文件）。查不到的中文词条**自动回落英文**。
- **界面词典不翻译数据字符串**：`<SOLUTION name=…>`、`<DIRECTORY name=…>`、`<MOUNT>…</MOUNT>` 都是死字符串（实测加词条无效）。所以货架要中英各一份 filesystem。
- `-l` 管界面语言；`-p <file>` 管用哪个作业 XML（程序内部称其为 properties file），两者独立。

## 数据模型（最常改动）

```
Default_zh.xml
 ├─ default/species.xml      119 个物种，id 0–118（0–59 原版；60=Cu²⁺ 自制；61–117 从作业包并入；118=H₂(g)）
 ├─ default/reactions.xml    69 条（原 28 条 + 并入 35 + H₂ 3 条 + 硫酸盐溶解补 3 条）
 ├─ default/spectra.xml      原版 + 合并（本次没新增光谱）
 ├─ default/filesystem.xml   英文货架
 └─ default_zh/filesystem.xml 中文货架
```

当前货架顶层：`储备溶液 / 强酸 / 弱酸 / 共轭酸 / 强碱 / 弱碱 / 共轭碱 / 指标 / 盐-固体 / 盐-溶液 / 单质 / 其他试剂`
（英文：`Stock Solutions / Strong-acids / … / Salt-solids / Salt-solutions / Elements / Other Reagents`）。
瓶子数：盐-固体 25（NaCl + 24 种盐）、盐-溶液 12、单质 6（Cu、Mg、Zn、Pb、Fe、Al）、其他试剂 8（Al(OH)₃、NaOH、蔗糖、氯水、溴水、碘水、乙二醇、乙醇）。

### 改试剂的三步（详见 VLab-中文说明.md 第 3 节）

1. **`default/species.xml`** 加物种（`id` 唯一，下一个可用 **119**）：

   ```xml
   <SPECIES id="119" name="X&lt;sub&gt;2&lt;/sub&gt;O"
            enthalpy="-285.83" entropy="69.91" state="s"
            molecularWeight="18.016" density="1.0"
            hue="210" saturation="80" value="90" colorConcentration=".5"/>
   ```

   `name` 里的 `<sub>/<sup>` 要写成 `&lt;sub&gt; …`；`state`：`s` 固体、`l` 液体、`g` 气体、留空=水溶液；颜色 `hue` 0–360、`saturation/value` 0–100、`colorConcentration` 是达到满色所需摩尔浓度。

2. **`default/reactions.xml`** 加反应（可跳过，但不写就不参与平衡）：

   ```xml
   <REACTION>
       <SPECIES_REF id="119" coefficient="-1"/>
       <SPECIES_REF id="1"   coefficient="2"/>
       <SPECIES_REF id="118" coefficient="1"/>
   </REACTION>
   ```

   只写配平系数（**左正右负**），没有 K；平衡常数由物种的 `enthalpy`/`entropy` 按 ΔG=ΔH−TΔS、K=exp(−ΔG/RT)（R=0.00831451）算出。

3. **两个 `filesystem.xml`** 各加瓶子（名称/描述各写各的语言）：

   ```xml
   <SOLUTION name="0.1M CuSO&lt;sub&gt;4&lt;/sub&gt;" description="0.1M 硫酸铜" volume="1.0">
       <SPECIES_REF id="0"/>                <!-- 水，不写 amount＝余量 -->
       <SPECIES_REF id="60" amount="0.1"/>  <!-- mol，不是克 -->
       <SPECIES_REF id="30" amount="0.1"/>
   </SOLUTION>
   ```

   固体：`volume="0.0" vessel="SolidBottle"`；常见 vessel：`100mlBottle / 2500mlBottle / 3lCarboy / SolidBottle`。

### 修改约束

- **编码/换行**：XML 用 UTF-8（无 BOM）+ 原文件的 CRLF；不要整文件重写（会引入大量无关 diff，之前踩过）。`.bat` 必须 GBK（`Start-...` 脚本用 PowerShell 的 936 编码写）；`.ps1` 要 UTF-8 带 BOM。
- 保持 `species` id 唯一；`reactions` 和 `filesystem` 里的 `SPECIES_REF/@id` 必须都存在。
- 不要动 `vlab.jar`；需要字号改 `vlab-bigfont.jar`（15 点）或用 `工具-改字号.ps1 -Size N` 生成 `vlab-N.jar`。字号写死在 `irydium/widgets/d/{b,d,f}.class` 的 21 处 `FontUIResource(...,11/10)`，脚本按字节替换，原 jar 不动。
- 已删除的 `default_zh/species.xml / reactions.xml / spectra.xml` 现在由 `default/` 共享，不要再在 `default_zh/` 里放一份。

## 校验与测试（改完必做）

1. XML 可解析、id 唯一、引用可解析（PowerShell 例）：

   ```powershell
   $a = "D:\Virtual Labs\vlab2.1.0\assignments"
   $sp = [xml](Get-Content "$a\default\species.xml" -Raw -Encoding UTF8)
   $ids = @{}; $sp.SPECIES_LIST.SPECIES | % { $ids[[string]$_.id] = $true }
   "species=$($ids.Count) duplicates=$(($ids.Count) -ne @($sp.SPECIES_LIST.SPECIES).Count)"
   foreach ($f in "$a\default\reactions.xml","$a\default\filesystem.xml","$a\default_zh\filesystem.xml") {
       $x = [xml](Get-Content $f -Raw -Encoding UTF8)
       $bad = @($x.SelectNodes("//SPECIES_REF") | ? { -not $ids.ContainsKey([string]$_.id) })
       "{0}: unresolved={1}" -f (Split-Path $f -Leaf), $bad.Count
   }
   ```

2. 启动冒烟：`java -jar vlab.jar -l zh`，等 ~10 秒，stderr 里除 `lang_ar/el/ru/he` 外不应有异常；stdout 里应有 `VLabFrame.loadStockroom: loaded`。
   如用 PowerShell 执行，Windows 下无沙箱时记得结束 `java` 进程。

3. 截图验证可以，但本环境里 Java 窗口**无法可靠获得前台焦点**，鼠标/键盘自动化经常点不进去（别执迷于 UI 自动化，用 XML 检查为主）。

## 已知数据坑 / 限制

- **Al 的热力学数据是坏的**（并自 `solubility/sol2`）：`Al³⁺` 的 `entropy=-3674.56`（应约 −321.7）、金属 Al/Fe 的 `entropy=0`（应 28.3/27.3）、`Al(OH)₃` 的 ΔHf 偏低。因此**没加** Al + H⁺ 反应（加了 ΔG>0 不会反应）。要修先改这些值，再补 `2Al + 6H⁺ → 2Al³⁺ + 3H₂`。
- **Pb 没加 H⁺ 反应**（本征 E°≈−0.13 V，加了也不明显）。已有金属酸反应只有 Zn / Mg / Fe：
  `Zn + 2H⁺ → Zn²⁺ + H₂` 等 3 条，利用 `H₂(g)`（id 118）。
- 从其他包并入的物种**只用第一个定义它的包的数值**，与基础库重名的一律沿用基础库；说明见第 8 节。
- 并入时跳过了题目代号/虚构物质（`Unknown_*`、`Compound*`、`Dye*`、`Metal 1-3`、单字母、`DNA*`、`ATP/ADP/Enzyme`、`HProtein`、`Solar*` 等）、各语种指示剂同义词、`SO4⁻` 写法、`N₂H₄/N₂H₅⁺`、未知酸候选、缺热力学数据的葡萄糖/正己烷。
- `thermochemistry/heatrxn` 的 `reactions.xml` 注释非法导致解析失败，只取了 NaOH 物种；NaOH 溶解反应是手工补的。
- `molarity/molarsoln` 里的硫酸根写成 `SO4⁻`（电荷只写 `-`），合并时按黑名单跳过，导致 Na₂SO₄ / MgSO₄ / Na₂SO₄·10H₂O 的溶解反应缺失、固体倒进水里不溶；已手工补了 3 条溶解反应。以后新并入的试卷注意用 `default` 的 `SO₄²⁻`(id 30) 写法，别再用 `SO4⁻`。
- 氯水/溴水/碘水是**溶液**，仍在「其他试剂」，没放进「单质」。
- 截图目录 `截图/` 可能不存在（曾丢失），`VLab-中文说明.md` 中引用的图会断链。

## 与用户协作

- 用户是中文用户，回复用中文；改数据前保留原来的结构/缩进，改完汇报改了哪些文件、如何撤回。
- 用户在意"中英一致"：改 `default_zh/filesystem.xml` 时，同步改 `default/filesystem.xml`（两边目录名对应：`其他试剂 ↔ Other Reagents`、`单质 ↔ Elements`、`盐-固体 ↔ Salt-solids`、`盐-溶液 ↔ Salt-solutions`、旧名 `固体 ↔ Solids` 已改）。
- 修改现有文件前先读；overwrite 前先看当前内容（`VLab-中文说明.md`、filesystem 已有多次改动）。
