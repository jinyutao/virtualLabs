# VLab 2.1.0 中文化 · 添加试剂 · 调字号

> 环境：`D:\Virtual Labs\vlab2.1.0`，用 `D:\Android Studio\jre\bin\java.exe`（OpenJDK 1.8）运行 `vlab.jar`。
> 结论均在本机实测过。配套的启动器、`vlab-bigfont.jar`、`工具-改字号.ps1`、`RepositoryIndex_zh.xml` 曾被清理、现已重建；5 张截图（`截图\`）还没重拍。

---

## 0. 先看结论

| 问题 | 答案 |
|---|---|
| **能显示中文吗** | 能。程序内置 `-l` 语言开关，`lang.xml` 里有 210 条繁体中文词条，查不到的回退英文。注意原版 `Default_zh.xml` 指向英文目录，光加 `-l zh` 只汉化菜单；现在已改好 |
| **怎么加其他试剂** | 储藏室是纯文本 XML：`species.xml`（物质）+ `reactions.xml`（反应）+ `filesystem.xml`（货架上摆哪瓶）。界面里没有"新建物质"按钮。已加好 0.1M 硫酸铜示例 |
| **能改字号吗** | 能，但程序里没有设置项——字号（11/10 点）写死在 jar 里。已生成 15 点副本 `vlab-bigfont.jar`（双击 `启动-中文-大字体.bat`），想换字号用第 4 节的脚本 |
| **中英能共用数据吗** | 能。现已改成：`species.xml / reactions.xml / spectra.xml` 中英共用，只有 `filesystem.xml` 分中英两份 |
| **其他作业包里的试剂呢** | 已把英文作业包里 57 个新物种 + 35 条反应并入基础库（`default\`）；现在分在「盐-固体」25 瓶、「盐-溶液」12 瓶、「单质」6 瓶、「其他试剂」8 瓶，详见第 8 节 |

---

## 1. 中文界面是怎么来的（实测机制）

```
"D:\Android Studio\jre\bin\java.exe" -jar vlab.jar -l zh
```

程序（`irydium.vlab.e` / `irydium.international.a`）的行为，按字节码核对：

| 环节 | 实际逻辑 |
|---|---|
| 词条文件 | 读根目录 `language.xml` 的 `<TERM en="..."/>` 列表 + 程序内置的 `lang.xml / lang_ar.xml / lang_el.xml / lang_ru.xml` |
| 建词典 | 对每个 `<term>` 取 `zh=` 属性的值，建成 `英文原串 → 中文` 的映射（先出现的优先） |
| 查词 | 查不到就**原样返回英文**，不会崩、不会空白 |
| 作业文件 | 没指定 `-p` 时先用 `assignments\Default.xml`；若 `assignments\Default_<lang>.xml` 存在，则**自动改用它**（`-l zh` → `Default_zh.xml`） |
| 字体文件 | `lang.xml` 的 `<font>` 只给一个**字体文件名**（拼成 `fonts\xxx.TTF` 当字体族用，Java 认不出会回退 `Dialog`），**换它不影响字号** |

> 副作用（无害）：`-l zh` 时控制台会打印 `FileNotFoundException: lang_ar.xml / lang_el.xml / lang_ru.xml / lang_he.xml`，因为程序固定会去试这几门语言。用 .bat 启动时看不到。
> 语言代码要写 `zh`，不是 `zh-CN`（程序按原样拼文件名和词条属性）。

---

## 2. 我改了什么（逐项可撤回）

| 文件 | 改动 | 撤回方法 |
|---|---|---|
| `assignments\Default_zh.xml` | `filesystem` 用 `default_zh\filesystem.xml`（中文货架）；`species / reactions / spectra` 共用 `default\`；标题「默认实验室（中文）」，橱柜名「试剂储藏室」 | `git checkout HEAD -- vlab2.1.0/assignments/Default_zh.xml` |
| `assignments\default_zh\filesystem.xml` | ① 目录「股票解决方案」→「储备溶液」；② 末尾新增示例目录「其他试剂」+ 0.1M 硫酸铜 | 删掉带 `===== 追加试剂示例` 注释的那段，名字改回 |
| `assignments\default_zh\species.xml`、`reactions.xml`、`spectra.xml` | **已删除**，改由 `default\` 共用一份 | `git checkout HEAD -- vlab2.1.0/assignments/default_zh/` |
| `assignments\default\species.xml` | 新增共享示例物质 `Cu2+`（id=60，蓝色） | 删掉 `===== shared sample reagent` 注释段 |
| `assignments\default\filesystem.xml` | 末尾新增英文示例「Other Reagents / 0.1M CuSO4」 | 删掉 `===== sample reagent` 注释段 |

- 这几处改动**已经 `git add` 进暂存区**（仓库里只有 `init commit`，HEAD 是改动前的原始状态，所以随时能对比/回滚：`git diff --cached`）。
- 这些辅助文件（git 不跟踪，删了要重建）：`启动-中文.bat`、`启动-中文-大字体.bat`、`vlab-bigfont.jar`、`工具-改字号.ps1`、`RepositoryIndex_zh.xml`、`截图\`（截图暂缺）。

---

## 3. 怎么添加其他试剂

### 3.1 一个试剂由四个文件决定

```
assignments\Default_zh.xml          ← 中文入口：数据路径从这里开始
 ├─ default\species.xml             ← 物质表（中英共享）：id、名字、ΔH、ΔS、状态、颜色、分子量
 ├─ default\reactions.xml           ← 反应表（中英共享）：谁能和谁反应（决定 pH、变色、沉淀）
 ├─ default\spectra.xml             ← 分光光度计用的吸收带（中英共享）
 ├─ default\filesystem.xml          ← 英文货架：哪个目录摆哪瓶、体积、各物种多少 mol
 └─ default_zh\filesystem.xml       ← 中文货架（同结构，只有名字/描述是中文）
```

- **species.xml**：不只是"物理特性"——是**身份**（id/名字）+ **热力学**（ΔHf°、S°）+ **物理**（状态、摩尔质量、密度、颜色）。平衡常数不写在 reactions.xml 里，而是由物种的热力学数据推出：程序里 `TextKnowledgebase` 解析 `enthalpy`/`entropy`，化学层用 `exp(−ΔG/RT)`（R=0.00831451）算。
- **reactions.xml**：只有"谁 + 谁 ↔ 谁"的**配平系数**，是反应网络；反应强弱由 species 的 ΔH/ΔS 决定。
- **spectra.xml**：分光光度计的吸收带（波长/带宽/ε）。
- **filesystem.xml**：不是化学，是**货架/配方**——只有它写"摆哪瓶、体积多少、初始多少 mol"，所以它可以按语言各写一份。
- **只加 species 不加 reaction**：物质能倒能显示浓度，但不参与平衡、pH 不变。
- **只加 filesystem 不改 species**：引用到不存在的 id，加载即报错。

### 3.2 三步照抄（以 0.1M 硫酸铜为例）

**第一步 `species.xml`**（共享文件 `assignments\default\species.xml`）：

```xml
<SPECIES id="60" name="Cu&lt;sup&gt;2+&lt;/sup&gt;"
         enthalpy="64.77"          <!-- ΔHf°，kJ/mol -->
         entropy="-99.6"           <!-- S°，J/mol·K -->
         hue="210"                 <!-- 颜色：色相 0-360 -->
         saturation="90"           <!-- 饱和度 0-100 -->
         value="90"                <!-- 亮度 0-100 -->
         colorConcentration=".5"   <!-- 达到满色所需摩尔浓度 -->
         molecularWeight="63.546"/>
```

| 字段 | 含义 | 备注 |
|---|---|---|
| `id` | 唯一编号 | 本包现有 0–60，新增从 61 起 |
| `state` | `s` 固体 / `l` 液体 / `g` 气体 | 不写＝水溶液 `aq` |
| `density` | 密度 g/mL | 固体、纯液体才需要 |
| `name` | 显示名 | 用 `&lt;sub&gt;`/`&lt;sup&gt;` 做上下标 |

**第二步 `reactions.xml`**（需要参与平衡时才写）——配平方程式，左正右负：

```xml
<REACTION>
    <SPECIES_REF id="1" coefficient="1"/>    <!-- H+ -->
    <SPECIES_REF id="2" coefficient="-1"/>   <!-- OH- -->
    <SPECIES_REF id="0" coefficient="-1"/>   <!-- H2O -->
</REACTION>
```

**第三步 `filesystem.xml`**——加在 `stockroom` 这个最外层 `<DIRECTORY>` 里（中文版写到 `default_zh\filesystem.xml`，英文版写到 `default\filesystem.xml`）：

```xml
<DIRECTORY name="其他试剂">
    <SOLUTION name="0.1M CuSO&lt;sub&gt;4&lt;/sub&gt;"
              description="0.1M 硫酸铜（示例试剂）"
              volume="1.0">                     <!-- 升 -->
        <SPECIES_REF id="0"/>                   <!-- 水：不写 amount = 余量 -->
        <SPECIES_REF id="60" amount="0.1"/>     <!-- mol，不是克 -->
        <SPECIES_REF id="30" amount="0.1"/>     <!-- SO4^2- -->
    </SOLUTION>
</DIRECTORY>
```

> `amount` 单位是 **mol**（0.1 mol / 1.0 L = 0.1 M），`volume` 单位是 **L**。
> 可选 `vessel="100mlBottle" / "2500mlBottle" / "3lCarboy" / "SolidBottle"` 指定瓶子外观。
> **固体试剂**：`volume="0.0" vessel="SolidBottle"`，`amount` 按 mol 写（参考 `NaCl`）。

改完**重启软件**生效（XML 只在启动时读一次）。

### 3.3 三条省事路线

1. **借现成作业包**：`assignments\` 下每个作业（`acidbase`、`molarity`、`equilibrium`、`problems_*` …）都自带 species/reactions，复制需要的段落即可，比从零查热力学数据靠谱。
2. **在线仓库**：`檔案 → 載入作業…` → `Online Repositories`，会去 `http://ir.chem.cmu.edu/vlabrepository/Repositories2.xml`（自动跳转 chemcollective.org）拉各学校的作业包，下载后自带的试剂就进储藏室。
   ⚠️ 注意：离线模式（`-l zh`）下程序先找 `RepositoryIndex_zh.xml`、再找 `RepositoryIndex.xml`。目录里已补了一份 `RepositoryIndex_zh.xml`（复制自 `_en`）；如果它再被删掉，载入作业会读不到索引。
3. **界面内 Store / Retrieve**：可以把配好的溶液存下来再取回；储藏室里**双击**一瓶溶液就放到工作台（见 `docs\ObtainingSolution.htm`）。但储藏室本身在界面上是只读的。

---

## 4. 界面字号（能改，但要动 jar）

### 为什么界面里找不到设置

字号是**硬编码**的：`irydium\widgets\d\{b,d,f}.class` 里这样造字体——

```java
new FontUIResource("fonts\" + fontName, Font.PLAIN, 11);   // 正文
new FontUIResource("fonts\" + fontName, Font.PLAIN, 10);   // 副文本
```

三个主题类共 **16 处 11 点 + 5 处 10 点**。`lang.xml` 的 `<font>` 只给字体名，改不了大小；`-Dsun.java2d.uiScale` 本机 Java 8 实测无效。

### 办法 A：直接用 `vlab-bigfont.jar`（15 点），或自己生成别的字号

双击 `启动-中文-大字体.bat`，或 `java -jar vlab-bigfont.jar -l zh`。`vlab-bigfont.jar` 由 `vlab.jar` 打补丁得到（11→15、10→14，共 21 处，去掉签名文件），原 jar 不动。

脚本已放在 `vlab2.1.0\工具-改字号.ps1`（UTF-8 带 BOM，Windows PowerShell 5.1 才认得中文注释），直接跑：

```bat
cd /d "D:\Virtual Labs\vlab2.1.0"
powershell -ExecutionPolicy Bypass -File 工具-改字号.ps1 -Size 18
```

生成 `vlab-18.jar`（副文本自动取 17）。运行：`java -jar vlab-18.jar -l zh`。原 `vlab.jar` 不动。

```powershell
param([int]$Size = 15)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$here   = Split-Path -Parent $MyInvocation.MyCommand.Path
$srcJar = Join-Path $here 'vlab.jar'
$dstJar = Join-Path $here ("vlab-{0}.jar" -f $Size)
if (-not (Test-Path $srcJar)) { throw "找不到 $srcJar" }
if ($Size -lt 11 -or $Size -gt 24) { throw "字号请取 11..24（原版 11）" }
$sub = $Size - 1
function Patch([byte[]]$bytes, [int]$from, [int]$to) {
    $out = $bytes.Clone(); $n = 0
    for ($i = 0; $i -lt $bytes.Length - 3; $i++) {
        if ($bytes[$i] -eq 0x03 -and $bytes[$i+1] -eq 0x10 -and
            $bytes[$i+2] -eq $from -and $bytes[$i+3] -eq 0xB7) {
            $out[$i+2] = [byte]$to; $n++
        }
    }
    return @{ Bytes = $out; Hits = $n }
}
$zipIn  = [System.IO.Compression.ZipFile]::OpenRead($srcJar)
if (Test-Path $dstJar) { Remove-Item $dstJar -Force }
$zipOut = [System.IO.Compression.ZipFile]::Open($dstJar, [System.IO.Compression.ZipArchiveMode]::Create)
$total = 0
foreach ($e in $zipIn.Entries) {
    if ($e.FullName -match '^META-INF/.*\.(SF|RSA|DSA)$') { continue }
    $ms = New-Object System.IO.MemoryStream
    $s = $e.Open(); $s.CopyTo($ms); $s.Dispose()
    $bytes = $ms.ToArray(); $ms.Dispose()
    if ($e.FullName -match '^irydium/widgets/d/(b|d|f)\.class$') {
        $a = Patch $bytes 11 $Size; $b = Patch $a.Bytes 10 $sub
        $bytes = $b.Bytes; $total += $a.Hits + $b.Hits
    }
    $ne = $zipOut.CreateEntry($e.FullName, [System.IO.Compression.CompressionLevel]::Optimal)
    $os = $ne.Open(); $os.Write($bytes, 0, $bytes.Length); $os.Dispose()
}
$zipOut.Dispose(); $zipIn.Dispose()
Write-Host ("已生成 {0}（字号 {1}/{2}，共替换 {3} 处）" -f $dstJar, $Size, $sub, $total)
```

### 办法 B：不动 jar

- **Windows 显示缩放 125%/150%**：Java 8 不认 DPI，Windows 会整窗位图拉伸——字变大但发虚。
- **放大镜**（`Win` + `+`）。
- **换 JDK 9+**：新 JDK 支持真正的 HiDPI，`-Dsun.java2d.uiScale=1.5` 可以整体放大且清晰；本机只有 Java 8。

> 字号越大越容易撞上固定宽度的面板（左侧储藏室、右侧标签栏），可能文字截断。15 点实测排版正常，再大建议自己先看一眼。

---

## 5. 已知限制

- **是繁体**：`檔案 / 編輯 / 觀察 / 說明`、`工作任務`(Workbench)、`探索儲藏室`(Stockroom Explorer)。
- **个别词条不在 lang.xml 里**（如 `Solids`），仍是英文——程序硬编码。
- **帮助文档 `docs\*.htm` 全是英文**。
- **要简体**：不用碰 jar。根目录 `lang.xml` 的 `zh="..."` 批量转简体即可，`Default_zh.xml`、`default_zh\*.xml` 里的中文同理。
- **数据里的名字不经过词典**：`<SOLUTION name=...>`、目录名、`<MOUNT>` 是死字符串。实测给 `Stock Solutions` / `Irydium Solutions` / `Distilled H&lt;sub&gt;2&lt;/sub&gt;O` 加中文词条也无效。

---

## 6. 常用命令

```bat
cd /d "D:\Virtual Labs\vlab2.1.0"

rem 中文
"D:\Android Studio\jre\bin\java.exe" -jar vlab.jar -l zh

rem 英文
"D:\Android Studio\jre\bin\java.exe" -jar vlab.jar
```

---

## 7. 中英共用一套数据（当前状态）

**化学数据可以共用，显示文字不行。**

- **共用**：`species.xml` / `reactions.xml` / `spectra.xml` 各一份，两个入口都指过去。
- **分开**：每个语言一份 `filesystem.xml`（货架/瓶子名字/描述）。
- **代价**：物种显示名也只能一份。`default_zh` 里原有的中文指示剂名（`NaranjaDeMetiloH` 等西语名）随之统一成了 `default\` 里的英文名（`MethylOrangeH` 等）。化学式类名字不受影响。

当前目录的实际布局：

```
assignments\
    Default_en.xml  →  default\filesystem.xml   （英文货架）
    Default_zh.xml  →  default_zh\filesystem.xml（中文货架）
                       ↳ 两者共用 default\species.xml / reactions.xml / spectra.xml
    default\species.xml  = 全部物质 + Cu2+(id 60)
    default_zh\ 只剩 filesystem.xml
```

两种模式都启动实测过：英文树底部是 `Other Reagents`，中文树是 `其他试剂 → 0.1M CuSO4`。

要另做一个完全独立的第三方包（不覆盖默认作业），照这个结构建目录，用 `-p` 指定入口：

```bat
java -jar vlab.jar -l en -p assignments/mylab/lab_en.xml
java -jar vlab.jar -l zh -p assignments/mylab/lab_zh.xml
```

`-l` 管界面语言（查 `lang.xml`），`-p` 管用哪份数据，两者独立（实测 `-l zh -p assignments/Default_en.xml` = 中文界面 + 英文货架）。想让程序**自动**按语言选入口，文件名必须是 `assignments\Default_<lang>.xml`，没有别的命名规则，而且会顶掉自带的那份。

---

## 8. 从其他作业包并入的新试剂（第 8 节）

以 `default\` 的 61 个物种（0–60，含 Cu²⁺）为基础，扫描了全部英文作业包的 `species.xml / reactions.xml / spectra.xml`，把**真实化学品**并入了共享知识库：

- **`default\species.xml`**：追加 **57 个**新物种，id **61–117**
- **`default\reactions.xml`**：追加 **35 条**反应（溶解、沉淀、金属置换、卤素置换、KMnO₄ 氧化还原、KHP 电离、NaOH 溶解、Co 配位、Ag₃AsO₄ 沉淀等）
- **`default\filesystem.xml` / `default_zh\filesystem.xml`**：在货架里各加 **49** 个新瓶子（含原有 1 个 0.1M CuSO₄ 示例）。后来重新分组为：盐-固体 25、盐-溶液 12、单质 6、其他试剂 8
- 完整清单见根目录 `vlab-extend-report.txt`

来源包：`solubility\sol`、`solubility\sol2`、`solubility\cuclsolu`、`stoichiometry\kmno4col_es`、`acidbase\titration`、`molarity\molarsoln`、`molarity\alcohol`、`redox\redox`、`dandsh`、`quant\arsgrav`、`equilibrium\cobalt`、`thermochemistry\freeze`、`thermochemistry\heatrxn`（只取物种）、`stoichiometry\hslimit1`、`molarity\cola_es`

**新瓶子（其他试剂）目录：**

| 类别 | 内容 |
|---|---|
| 固体（SolidBottle，1 mol） | 氯化钾、硝酸钾、硝酸钠、硫酸铈(III)、氯化锂、氯酸钾、重铬酸钾、硫酸铜(II)、碳酸铅(II)、氯化铅(II)、氢氧化铝、碳酸银、硫酸银、磷酸钙、硫酸锶、碘酸锶、氯化亚铜、高锰酸钾、硫酸亚铁铵(六水)、氯化镁、硫酸钠、硫酸镁、十水硫酸钠、氢氧化钠、硝酸银、砷酸银、蔗糖、铜、镁、锌、铅、铁、铝 |
| 纯液体 | 乙醇（100 mL）、乙二醇（100 mL） |
| 溶液 | 0.5M KHP、氯水、溴水、碘水 |
| 额外溶液 | 0.10M Cu(NO₃)₂、0.10M Mg(NO₃)₂、0.10M Zn(NO₃)₂、0.10M Pb(NO₃)₂、0.20M AgNO₃、0.1M NaBr、0.1M NaCl、0.1M NaI、1M CoCl₂、0.01M Na₃AsO₄ |

**没有并入的东西**（避免污染基础库）：题目代号类（`Unknown_*`、`Compound*`、`Metal 1-3`、`Dye*`、单字母 `A/B/C…`、`DNA*`、`ATP/ADP/Enzyme`、`HProtein`、`Solar*` 等）、各语种指示剂同义词（`NaranjaDeMetilo*`、`Fenolftaleína*`…）、写法重复的 `SO4⁻`、`N₂H₄/N₂H₅⁺`、未知酸候选（`C14H12O2` 等）、缺热力学数据的葡萄糖、正己烷，以及液体/气体溶液里没有物性的条目。

**注意点：**

1. 新物质的 ΔH/ΔS 等数据取自**第一个**定义它的作业包；与基础库重名的物种（如 Cu²⁺、SO₄²⁻、Cl⁻）一律沿用基础库的数值，不覆盖。
2. `thermochemistry\heatrxn` 的 `reactions.xml` 注释非法（XML 解析失败），只取了它的 NaOH 物种，NaOH 的溶解反应（NaOH → Na⁺ + OH⁻）是手工补的。
3. 只加了瓶子给有 `state="s"` / `"l"` 或被手工指定的物种；纯离子（K⁺、Fe²⁺、MnO₄⁻ 等）不单独出瓶，靠溶解放出来。
4. 新物种 id 从 61 起连续编号；若以后再加，从 118 往后接，别复用。
5. 试过：`-l zh` 与英文两种模式启动都正常，没有新增报错。

**补充：金属 + 酸（Zn + HCl）最初不反应的原因与修法**

- 原因：所有作业包里都**没有 H₂ 这个物种**，也没有"金属 + H⁺ → 盐 + H₂"的反应；基础库原来只有金属置换、卤素置换、KMnO₄ 等反应，所以 Zn 放进 HCl 里只是躺在那儿。
- 已补：`default\species.xml` 增加 **H₂**（id 118，state="g"，ΔHf=0，S°=130.68，MW=2.016）；`default\reactions.xml` 增加 3 条：
  `Zn + 2H⁺ → Zn²⁺ + H₂`、`Mg + 2H⁺ → Mg²⁺ + H₂`、`Fe + 2H⁺ → Fe²⁺ + H₂`
- 现在 Zn / Mg / Fe 倒入稀酸（HCl、H₂SO₄ 等）会溶解并放出 H₂（在 Species Viewer 里能看到 H₂）。H₂ 是气态物种（atm），不是溶液里的离子。
- **Al 和 Pb 没加**：Al³⁺ 在源数据里 S°=-3674（明显是错的，正常约 -321.7），Fe 金属的 S°=0、Al 金属的 S°=0（应该是 27.3 / 28.3），AlOH₃ 的 ΔHf 也偏低；按现状给 Al 加反应会算成 ΔG>0、照样不反应。Pb 对 H⁺ 本来就轻微放氢（E°≈-0.13V），加了也不会明显反应。要补 Al 得先修 Al³⁺/Al 的热力学数据。

**分组更新（单质）**

- 新增一级分组 **「单质」**（英文包对应 `Elements`），从「其他试剂 / Other Reagents」里把 6 种金属单质移了过去：**Cu、Mg、Zn、Pb、Fe、Al**（各 1 mol，SolidBottle）。
- 移动后：「其他试剂」剩 **44 瓶**，「单质」6 瓶；两个语言的 `filesystem.xml` 已同步（`default\filesystem.xml` 用 `Elements`）。
- 氯水、溴水、碘水是**溶液**，不算单质，仍留在「其他试剂」里。

**分组更新（盐）**

- 「固体」组改名为 **「盐-固体」**（英文 `Salt-solids`），并在其后新建 **「盐-溶液」**（英文 `Salt-solutions`）。
- 从「其他试剂」移出：**24 种盐类固体** → 盐-固体（连同原有的 NaCl，共 **25**）；**12 种盐溶液** → 盐-溶液（含 0.1M CuSO₄ 示例、0.5M KHP，以及 Cu/Mg/Zn/Pb/Ag 的硝酸盐、NaBr/NaCl/NaI、CoCl₂、Na₃AsO₄ 溶液）。
- 「其他试剂」剩 **8 瓶**：Al(OH)₃、NaOH、蔗糖、氯水、溴水、碘水、乙二醇、乙醇（氢氧化物、有机物、单质溶液不算盐）。
- 两个语言的 `filesystem.xml` 已同步；物种/反应未改动。

**修复：MgSO₄（以及 Na₂SO₄、Na₂SO₄·10H₂O）固体不溶于水**

- 原因：`molarity\molarsoln` 这个源包里硫酸根写成 `SO<sub>4</sub><sup>-</sup>`（电荷只写了一个 `-`，和基础库的 `SO₄²⁻` 不同名），合并时按"写法重复"跳过了；于是引用它的三条溶解反应都没被导进来。
- 已手工补上 `default\reactions.xml` 三条：
  `Na₂SO₄(s) → 2Na⁺ + SO₄²⁻`、`MgSO₄(s) → Mg²⁺ + SO₄²⁻`、`Na₂SO₄·10H₂O(s) → 2Na⁺ + SO₄²⁻ + 10H₂O`
  （现在反应共 69 条，无未解析引用）。
- 自检时发现：所有盐类固体瓶都已有溶解反应，除了「单质 / Al」（数据本身有问题，见前）和「其他试剂 / 蔗糖」（非电解质，VLab 不会自己"溶"）。
