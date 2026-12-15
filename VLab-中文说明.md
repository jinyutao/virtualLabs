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
