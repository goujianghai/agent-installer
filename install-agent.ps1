     1|﻿# ============================================================
# Agent 一键安装器 v2.0 (Open Source)
     3|# 适配: Windows 11 | 公网环境 | 国内镜像优先
     4|# ============================================================
     5|
     6|# ---- 参数 ----
     7|param(
     8|    [switch]$TestMode    # -TestMode: 强制走安装流程，忽略已安装的组件
     9|)
    10|
    11|# 抑制非关键错误弹窗
    12|$ErrorActionPreference = "SilentlyContinue"
    13|
    14|# 强制 TLS 1.2（Windows 默认可能是 1.0，导致 HTTPS 下载失败）
    15|[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    16|
    17|# ---- 全局配置 ----
    18|$script:CONFIG = @{
    19|    # 镜像源
    20|    NodeMirror    = "https://npmmirror.com/mirrors/node"
    21|    NpmMirror     = "https://registry.npmmirror.com"
    22|    PythonMirror  = "https://mirrors.huaweicloud.com/python"
    23|    PipMirror     = "https://pypi.tuna.tsinghua.edu.cn/simple"
    24|    GitMirror     = "https://gh-proxy.com/https://github.com/git-for-windows/git/releases/download"
    25|    # 版本
    26|    NodeVersion   = "20.18.0"
    27|    PythonVersion = "3.11.9"
    28|    GitVersion    = "2.47.1"
    29|    # 安装目录
    30|    InstallDir    = "$env:USERPROFILE\Agent"
    31|    TmpDir        = "$env:TEMP\agent-installer"
    32|}
    33|
    34|# ---- XAML 界面 ----
    35|[xml]$XAML = @"
    36|<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    37|        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
    38|        Title="Agent 一键安装向导" Height="780" Width="720"
    39|        WindowStartupLocation="CenterScreen" ResizeMode="NoResize"
    40|        Background="#1e1e2e">
    41|    <Window.Resources>
    42|        <Style x:Key="CardBorder" TargetType="Border">
    43|            <Setter Property="Background" Value="#2d2d3f"/>
    44|            <Setter Property="CornerRadius" Value="8"/>
    45|            <Setter Property="Padding" Value="16"/>
    46|            <Setter Property="Margin" Value="0,0,0,10"/>
    47|        </Style>
    48|        <Style x:Key="StepText" TargetType="TextBlock">
    49|            <Setter Property="Foreground" Value="#cdd6f4"/>
    50|            <Setter Property="FontSize" Value="13"/>
    51|            <Setter Property="Margin" Value="0,4"/>
    52|        </Style>
    53|        <Style x:Key="AccentButton" TargetType="Button">
    54|            <Setter Property="Background" Value="#89b4fa"/>
    55|            <Setter Property="Foreground" Value="#1e1e2e"/>
    56|            <Setter Property="FontSize" Value="14"/>
    57|            <Setter Property="FontWeight" Value="SemiBold"/>
    58|            <Setter Property="Padding" Value="24,10"/>
    59|            <Setter Property="BorderThickness" Value="0"/>
    60|            <Setter Property="Cursor" Value="Hand"/>
    61|            <Setter Property="Template">
    62|                <Setter.Value>
    63|                    <ControlTemplate TargetType="Button">
    64|                        <Border Background="{TemplateBinding Background}" 
    65|                                CornerRadius="6" 
    66|                                Padding="{TemplateBinding Padding}">
    67|                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
    68|                        </Border>
    69|                        <ControlTemplate.Triggers>
    70|                            <Trigger Property="IsMouseOver" Value="True">
    71|                                <Setter Property="Background" Value="#74c7ec"/>
    72|                            </Trigger>
    73|                            <Trigger Property="IsEnabled" Value="False">
    74|                                <Setter Property="Background" Value="#45475a"/>
    75|                                <Setter Property="Foreground" Value="#6c7086"/>
    76|                            </Trigger>
    77|                        </ControlTemplate.Triggers>
    78|                    </ControlTemplate>
    79|                </Setter.Value>
    80|            </Setter>
    81|        </Style>
    82|        <Style x:Key="SecondaryButton" TargetType="Button">
    83|            <Setter Property="Background" Value="Transparent"/>
    84|            <Setter Property="Foreground" Value="#89b4fa"/>
    85|            <Setter Property="FontSize" Value="13"/>
    86|            <Setter Property="Padding" Value="16,8"/>
    87|            <Setter Property="BorderThickness" Value="1"/>
    88|            <Setter Property="BorderBrush" Value="#45475a"/>
    89|            <Setter Property="Cursor" Value="Hand"/>
    90|            <Setter Property="Template">
    91|                <Setter.Value>
    92|                    <ControlTemplate TargetType="Button">
    93|                        <Border Background="{TemplateBinding Background}" 
    94|                                CornerRadius="6" 
    95|                                BorderThickness="{TemplateBinding BorderThickness}"
    96|                                BorderBrush="{TemplateBinding BorderBrush}"
    97|                                Padding="{TemplateBinding Padding}">
    98|                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
    99|                        </Border>
   100|                    </ControlTemplate>
   101|                </Setter.Value>
   102|            </Setter>
   103|        </Style>
   104|    </Window.Resources>
   105|    
   106|    <Grid Margin="24">
   107|        <Grid.RowDefinitions>
   108|            <RowDefinition Height="Auto"/>
   109|            <RowDefinition Height="Auto"/>
   110|            <RowDefinition Height="*"/>
   111|            <RowDefinition Height="Auto"/>
   112|            <RowDefinition Height="Auto"/>
   113|        </Grid.RowDefinitions>
   114|
   115|        <!-- 标题 -->
   116|        <StackPanel Grid.Row="0" Margin="0,0,0,16">
   117|            <TextBlock Text="🤖 Agent 一键安装向导" FontSize="22" FontWeight="Bold" Foreground="#cdd6f4"/>
   118|            <TextBlock Text="Claude Code + Hermes Agent  傻瓜式安装" FontSize="12" Foreground="#6c7086" Margin="0,4,0,0"/>
   119|        </StackPanel>
   120|
   121|        <!-- 进度条 -->
   122|        <ProgressBar Grid.Row="1" x:Name="progressBar" Height="4" Minimum="0" Maximum="100" Value="0"
   123|                     Background="#313244" Foreground="#89b4fa" BorderThickness="0" Margin="0,0,0,12"/>
   124|
   125|        <!-- 主内容区 -->
   126|        <Grid Grid.Row="2">
   127|            <!-- 第一页：环境检测 -->
   128|            <StackPanel x:Name="pageCheck" Visibility="Visible">
   129|                <Border Style="{StaticResource CardBorder}">
   130|                    <StackPanel>
   131|                        <TextBlock Text="🔍 系统环境检测" FontSize="15" FontWeight="SemiBold" Foreground="#f5c2e7" Margin="0,0,0,8"/>
   132|                        <TextBlock x:Name="txtNodeCheck" Style="{StaticResource StepText}" Text="⏳ 检测 Node.js..."/>
   133|                        <TextBlock x:Name="txtPythonCheck" Style="{StaticResource StepText}" Text="⏳ 检测 Python..."/>
   134|                        <TextBlock x:Name="txtGitCheck" Style="{StaticResource StepText}" Text="⏳ 检测 Git..."/>
   135|                        <TextBlock x:Name="txtNpmCheck" Style="{StaticResource StepText}" Text="⏳ 检测 npm..."/>
   136|                    </StackPanel>
   137|                </Border>
   138|                <Border Style="{StaticResource CardBorder}">
   139|                    <StackPanel>
   140|                        <TextBlock Text="📋 系统信息" FontSize="15" FontWeight="SemiBold" Foreground="#f5c2e7" Margin="0,0,0,8"/>
   141|                        <TextBlock x:Name="txtSysInfo" Style="{StaticResource StepText}" Text="正在获取..."/>
   142|                    </StackPanel>
   143|                </Border>
   144|            </StackPanel>
   145|
   146|            <!-- 第二页：配置 -->
   147|            <StackPanel x:Name="pageConfig" Visibility="Collapsed">
   158|                <Border Style="{StaticResource CardBorder}">
   159|                    <StackPanel>
   160|                        <TextBlock Text="⚙️ 模型配置" FontSize="15" FontWeight="SemiBold" Foreground="#f5c2e7" Margin="0,0,0,8"/>
   161|                        <TextBlock Text="不填则使用 Claude Code 原生 API（需要 Anthropic 官方 Key）" 
   162|                                   FontSize="11" Foreground="#6c7086" Margin="0,0,0,12"/>
   163|                        
   164|                        <TextBlock Text="API 提供商" Foreground="#a6adc8" FontSize="12" Margin="0,0,0,4"/>
   165|                        <ComboBox x:Name="cmbProvider" Height="32" FontSize="13" Background="#313244" Foreground="#cdd6f4" 
   166|                                  BorderBrush="#45475a" Padding="8,4" SelectedIndex="0">
   167|                            <ComboBoxItem Content="原生 Claude API (Anthropic)"/>
   168|                            <ComboBoxItem Content="自定义 OpenAI 兼容 API"/>
   169|                        </ComboBox>
   170|                        
   171|                        <TextBlock x:Name="lblApiUrl" Text="API URL" Foreground="#a6adc8" FontSize="12" Margin="0,12,0,4" Visibility="Collapsed"/>
   172|                        <TextBox x:Name="txtApiUrl" Height="32" FontSize="13" Background="#313244" Foreground="#cdd6f4" 
   173|                                 BorderBrush="#45475a" Padding="8,4" Visibility="Collapsed"
   174|                                 Text="https://api.anthropic.com"/>
   175|
   176|                        <TextBlock Text="API Key" Foreground="#a6adc8" FontSize="12" Margin="0,12,0,4"/>
   177|                        <TextBox x:Name="txtApiKey" Height="32" FontSize="13" Background="#313244" Foreground="#cdd6f4" 
   178|                                 BorderBrush="#45475a" Padding="8,4"/>
   179|
   180|                        <TextBlock x:Name="lblModel" Text="模型名称（可选）" Foreground="#a6adc8" FontSize="12" Margin="0,12,0,4" Visibility="Collapsed"/>
   181|                        <TextBox x:Name="txtModel" Height="32" FontSize="13" Background="#313244" Foreground="#cdd6f4" 
   182|                                 BorderBrush="#45475a" Padding="8,4" Visibility="Collapsed"/>
   183|                    </StackPanel>
   184|                </Border>
   185|            </StackPanel>
   186|
   187|            <!-- 第三页：安装进度 -->
   188|            <StackPanel x:Name="pageInstall" Visibility="Collapsed">
   189|                <Border Style="{StaticResource CardBorder}">
   190|                    <StackPanel>
   191|                        <TextBlock Text="📦 安装进度" FontSize="15" FontWeight="SemiBold" Foreground="#f5c2e7" Margin="0,0,0,8"/>
   192|                        <TextBlock x:Name="txtStep1" Style="{StaticResource StepText}" Text="⬜ 安装 Node.js"/>
   193|                        <TextBlock x:Name="txtStep2" Style="{StaticResource StepText}" Text="⬜ 安装 Python"/>
   194|                        <TextBlock x:Name="txtStepGit" Style="{StaticResource StepText}" Text="⬜ 安装 Git"/>
   195|                        <TextBlock x:Name="txtStep3" Style="{StaticResource StepText}" Text="⬜ 配置镜像源"/>
   196|                        <TextBlock x:Name="txtStep4" Style="{StaticResource StepText}" Text="⬜ 安装 Claude Code"/>
   197|                        <TextBlock x:Name="txtStep5" Style="{StaticResource StepText}" Text="⬜ 安装 Hermes Agent"/>
   198|                        <TextBlock x:Name="txtStep6" Style="{StaticResource StepText}" Text="⬜ 写入配置"/>
   199|                        <TextBlock x:Name="txtStep7" Style="{StaticResource StepText}" Text="⬜ 验证安装"/>
   200|                    </StackPanel>
   201|                </Border>
   202|                <Border Style="{StaticResource CardBorder}">
   203|                    <StackPanel>
   204|                        <TextBlock Text="📝 安装日志" FontSize="15" FontWeight="SemiBold" Foreground="#f5c2e7" Margin="0,0,0,8"/>
   205|                        <TextBox x:Name="txtLog" Height="280" FontSize="11" Background="#181825" Foreground="#a6e3a1"
   206|                                 BorderBrush="#45475a" Padding="8" IsReadOnly="True" 
   207|                                 TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
   208|                                 FontFamily="Consolas"/>
   209|                    </StackPanel>
   210|                </Border>
   211|            </StackPanel>
   212|
   213|            <!-- 第四页：完成 -->
   214|            <StackPanel x:Name="pageDone" Visibility="Collapsed" VerticalAlignment="Top" Margin="20,10,20,10">
   215|                <Border Style="{StaticResource CardBorder}">
   216|                    <StackPanel HorizontalAlignment="Center">
   217|                        <TextBlock Text="🎉" FontSize="42" HorizontalAlignment="Center" Margin="0,0,0,6"/>
   218|                        <TextBlock Text="安装完成！" FontSize="18" FontWeight="Bold" Foreground="#a6e3a1" HorizontalAlignment="Center"/>
   219|                        <TextBlock x:Name="txtDoneMsg" Text="" FontSize="12" Foreground="#cdd6f4" 
   220|                                   HorizontalAlignment="Center" Margin="0,8,0,0" TextWrapping="Wrap" MaxWidth="560"/>
   221|                    </StackPanel>
   222|                </Border>
   223|                <Border Style="{StaticResource CardBorder}" Margin="0,8,0,0">
   224|                    <StackPanel>
   225|                        <TextBlock Text="📋 后续步骤" FontSize="13" FontWeight="SemiBold" Foreground="#f5c2e7" Margin="0,0,0,6"/>
   226|                        <TextBlock x:Name="txtDoneUsage" Text="" FontSize="12" Foreground="#cdd6f4" 
   227|                                   TextWrapping="Wrap" FontFamily="Consolas" LineHeight="22"/>
   228|                    </StackPanel>
   229|                </Border>
   230|            </StackPanel>
   231|        </Grid>
   232|
   233|        <!-- 底部按钮 -->
   234|        <StackPanel Grid.Row="3" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,8,0,0">
   235|            <Button x:Name="btnBack" Content="← 上一步" Style="{StaticResource SecondaryButton}" 
   236|                    Margin="0,0,8,0" Visibility="Collapsed"/>
   237|            <Button x:Name="btnNext" Content="开始检测 →" Style="{StaticResource AccentButton}"/>
   238|        </StackPanel>
   239|
   240|        <!-- 底部信息 -->
   241|        <TextBlock Grid.Row="4" Text="国内镜像加速 | Node.js 淘宝源 | Python 华为源 | pip 清华源 | npm 淘宝源"
   242|                   FontSize="10" Foreground="#45475a" HorizontalAlignment="Center" Margin="0,12,0,0"/>
   243|    </Grid>
   244|</Window>
   245|"@
   246|
   247|# ---- 加载 WPF ----
   248|Add-Type -AssemblyName PresentationFramework
   249|Add-Type -AssemblyName PresentationCore
   250|Add-Type -AssemblyName WindowsBase
   251|
   252|$reader = [System.Xml.XmlReader]::Create([System.IO.StringReader]($XAML.OuterXml))
   253|$window = [System.Windows.Markup.XamlReader]::Load($reader)
   254|
   255|# ---- 获取控件引用 ----
   256|$controls = @{}
   257|@("progressBar",
   258|  "pageCheck","pageConfig","pageInstall","pageDone",
   259|  "txtNodeCheck","txtPythonCheck","txtGitCheck","txtNpmCheck","txtSysInfo",
   260|  "cmbProvider","lblApiUrl","txtApiUrl","txtApiKey","lblModel","txtModel",
   262|  "txtStep1","txtStep2","txtStepGit","txtStep3","txtStep4","txtStep5","txtStep6","txtStep7",
   263|  "txtLog","txtDoneMsg","txtDoneUsage",
   264|  "btnBack","btnNext"
   265|) | ForEach-Object {
   266|    $controls[$_] = $window.FindName($_)
   267|}
   268|
   269|# ---- 工具函数 ----
   270|function Log($msg) {
   271|    $timestamp = Get-Date -Format "HH:mm:ss"
   272|    $controls.txtLog.AppendText("[$timestamp] $msg`r`n")
   273|    $controls.txtLog.ScrollToEnd()
   274|}
   275|
   276|function Set-Step($ctrl, $status, $text) {
   277|    $icon = switch ($status) {
   278|        "running"  { [char]0x1F504 }
   279|        "done"     { [char]0x2705 }
   280|        "skip"     { [char]0x23ED }
   281|        "fail"     { [char]0x274C }
   282|        default    { [char]0x2B1C }
   283|    }
   284|    $ctrl.Text = "$icon $text"
   285|}
   286|
   287|function Test-CommandExists($cmd) {
   288|    $null -ne (Get-Command $cmd -ErrorAction SilentlyContinue)
   289|}
   290|
   307|
   308|function Get-LatestNodeLTSVersion {
   309|    try {
   310|        $resp = Invoke-RestMethod -Uri "$($CONFIG.NodeMirror)/index.json" -TimeoutSec 15
   311|        $lts = $resp | Where-Object { $_.lts -ne $false } | Sort-Object { [version]($_.lts -replace '[^0-9.]','') } | Select-Object -Last 1
   312|        return $lts.version -replace '^v',''
   313|    } catch {
   314|        return $CONFIG.NodeVersion
   315|    }
   316|}
   317|
   318|function Download-File($url, $dest, $timeoutSec=90) {
   319|    Log "下载: $url (超时 ${timeoutSec}s)"
   320|    $wc = New-Object System.Net.WebClient
   321|    $wc.Headers.Add("User-Agent", "Agent-Installer/1.0")
   322|    $task = $wc.DownloadFileTaskAsync($url, $dest)
   323|    if ($task.Wait([TimeSpan]::FromSeconds($timeoutSec))) {
   324|        if (Test-Path $dest) {
   325|            $sizeMB = [math]::Round((Get-Item $dest).Length / 1MB, 1)
   326|            Log "已下载: $dest ($sizeMB MB)"
   327|        }
   328|    } else {
   329|        $wc.CancelAsync()
   330|        throw "下载超时 (${timeoutSec}s)"
   331|    }
   332|}
   333|
   334|function Refresh-Path {
   335|    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
   336|}
   337|
   338|# ---- 检测阶段逻辑 ----
   339|$script:detectResults = @{}
   340|
   341|function Run-Detection {
   342|    $controls.txtSysInfo.Text = "Windows $((Get-CimInstance Win32_OperatingSystem).Version) | $env:PROCESSOR_ARCHITECTURE | $env:USERNAME"
   343|
   344|    if ($TestMode) {
   345|        # 测试模式：全部标记为未安装，方便验证完整流程
   346|        $controls.txtNodeCheck.Text = "[测试模式] Node.js 未安装（将自动安装）"
   347|        $detectResults.NodeInstalled = $false
   348|        $controls.txtPythonCheck.Text = "[测试模式] Python 未安装（将自动安装）"
   349|        $detectResults.PythonInstalled = $false
   350|        $controls.txtGitCheck.Text = "[测试模式] Git 未安装（将自动安装）"
   351|        $detectResults.GitInstalled = $false
   352|        $controls.txtNpmCheck.Text = "[测试模式] npm 未安装"
   353|        $controls.progressBar.Value = 100
   354|        return
   355|    }
   356|
   357|    # Node.js
   358|    if (Test-CommandExists "node") {
   359|        $ver = (node --version 2>$null)
   360|        $controls.txtNodeCheck.Text = "✅ Node.js $ver 已安装"
   361|        $detectResults.NodeInstalled = $true
   362|    } else {
   363|        $controls.txtNodeCheck.Text = "❌ Node.js 未安装（将自动安装）"
   364|        $detectResults.NodeInstalled = $false
   365|    }
   366|
   367|    # Python
   368|    if (Test-CommandExists "python") {
   369|        $ver = (python --version 2>$null)
   370|        $controls.txtPythonCheck.Text = "✅ $ver 已安装"
   371|        $detectResults.PythonInstalled = $true
   372|    } elseif (Test-CommandExists "python3") {
   373|        $ver = (python3 --version 2>$null)
   374|        $controls.txtPythonCheck.Text = "✅ $ver 已安装"
   375|        $detectResults.PythonInstalled = $true
   376|    } else {
   377|        $controls.txtPythonCheck.Text = "❌ Python 未安装（将自动安装）"
   378|        $detectResults.PythonInstalled = $false
   379|    }
   380|
   381|    # Git
   382|    if (Test-CommandExists "git") {
   383|        $ver = (git --version 2>$null)
   384|        $controls.txtGitCheck.Text = "✅ $ver 已安装"
   385|        $detectResults.GitInstalled = $true
   386|    } else {
   387|        $controls.txtGitCheck.Text = "❌ Git 未安装（将自动安装）"
   388|        $detectResults.GitInstalled = $false
   389|    }
   390|
   391|    # npm
   392|    if (Test-CommandExists "npm") {
   393|        $ver = (npm --version 2>$null)
   394|        $controls.txtNpmCheck.Text = "✅ npm $ver 已安装"
   395|    } else {
   396|        $controls.txtNpmCheck.Text = "❌ npm 未安装（随 Node.js 一起安装）"
   397|    }
   398|
   399|    $controls.progressBar.Value = 100
   400|}
   401|
   402|# ---- 安装阶段逻辑 ----
   403|function Run-Installation {
   404|    $steps = @(
   405|        @{ name="Node.js"; ctrl=$controls.txtStep1 },
   406|        @{ name="Python"; ctrl=$controls.txtStep2 },
   407|        @{ name="镜像源"; ctrl=$controls.txtStep3 },
   408|        @{ name="Claude Code"; ctrl=$controls.txtStep4 },
   409|        @{ name="Hermes Agent"; ctrl=$controls.txtStep5 },
   410|        @{ name="配置"; ctrl=$controls.txtStep6 },
   411|        @{ name="验证"; ctrl=$controls.txtStep7 }
   412|    )
   413|
   414|    $totalSteps = $steps.Count
   415|    $currentStep = 0
   416|
   417|    function Advance($stepCtrl, $status, $text, $increment = $true) {
   418|        Set-Step $stepCtrl $status $text
   419|        if ($increment) { $script:currentStep++ }
   420|        $controls.progressBar.Value = [math]::Min(100, ($currentStep / $totalSteps) * 100)
   421|    }
   422|
   423|    # 确保临时目录存在
   424|    if (!(Test-Path $CONFIG.TmpDir)) { New-Item -ItemType Directory -Path $CONFIG.TmpDir -Force | Out-Null }
   425|
   426|    # ---- Step 1: Node.js ----
   427|    if ($detectResults.NodeInstalled) {
   428|        Advance $controls.txtStep1 "skip" "Node.js 已安装，跳过"
   429|        Log "Node.js 已存在，跳过安装"
   430|    } else {
   431|        Advance $controls.txtStep1 "running" "正在安装 Node.js..."
   432|        try {
   433|            $nodeVer = $CONFIG.NodeVersion
   434|            $arch = if ($env:PROCESSOR_ARCHITECTURE -eq "ARM64") { "arm64" } else { "x64" }
   435|            $nodeFile = "node-v$nodeVer-$arch.msi"
   436|            $nodeUrl = "$($CONFIG.NodeMirror)/v$nodeVer/$nodeFile"
   437|            $nodePath = Join-Path $CONFIG.TmpDir $nodeFile
   438|
   439|            if (!(Test-Path $nodePath)) {
   440|                Download-File $nodeUrl $nodePath
   441|            }
   442|
   443|            Log "静默安装 Node.js..."
   444|            $proc = Start-Process "msiexec.exe" -ArgumentList "/i `"$nodePath`" /qn /norestart" -Wait -PassThru -Verb RunAs
   445|            if ($proc.ExitCode -eq 0 -or $proc.ExitCode -eq 3010) {
   446|                Refresh-Path
   447|                Advance $controls.txtStep1 "done" "Node.js v$nodeVer 安装完成"
   448|                Log "Node.js 安装成功"
   449|            } else {
   450|                Advance $controls.txtStep1 "fail" "Node.js 安装失败 (exit: $($proc.ExitCode))"
   451|                Log "Node.js 安装失败，退出码: $($proc.ExitCode)"
   452|            }
   453|        } catch {
   454|            Advance $controls.txtStep1 "fail" "Node.js 安装异常: $($_.Exception.Message)"
   455|            Log "Node.js 安装异常: $_"
   456|        }
   457|    }
   458|
   459|    # ---- Step 2: Python ----
   460|    if ($detectResults.PythonInstalled) {
   461|        Advance $controls.txtStep2 "skip" "Python 已安装，跳过"
   462|        Log "Python 已存在，跳过安装"
   463|    } else {
   464|        Advance $controls.txtStep2 "running" "正在安装 Python..."
   465|        try {
   466|            $pyVer = $CONFIG.PythonVersion
   467|            $pyFile = "python-$pyVer-amd64.exe"
   468|            $pyUrl = "$($CONFIG.PythonMirror)/$pyVer/$pyFile"
   469|            $pyPath = Join-Path $CONFIG.TmpDir $pyFile
   470|
   471|            if (!(Test-Path $pyPath)) {
   472|                Download-File $pyUrl $pyPath
   473|            }
   474|
   475|            Log "静默安装 Python..."
   476|            $proc = Start-Process $pyPath -ArgumentList "/quiet InstallAllUsers=0 PrependPath=1 Include_pip=1" -Wait -PassThru -Verb RunAs
   477|            if ($proc.ExitCode -eq 0) {
   478|                Refresh-Path
   479|                Advance $controls.txtStep2 "done" "Python $pyVer 安装完成"
   480|                Log "Python 安装成功"
   481|            } else {
   482|                Advance $controls.txtStep2 "fail" "Python 安装失败 (exit: $($proc.ExitCode))"
   483|                Log "Python 安装失败，退出码: $($proc.ExitCode)"
   484|            }
   485|        } catch {
   486|            Advance $controls.txtStep2 "fail" "Python 安装异常: $($_.Exception.Message)"
   487|            Log "Python 安装异常: $_"
   488|        }
   489|    }
   490|
   491|    # ---- Step Git: Git ----
   492|    if ($detectResults.GitInstalled) {
   493|        Advance $controls.txtStepGit "skip" "Git 已安装，跳过"
   494|        Log "Git 已存在，跳过"
   495|    } else {
   496|        Advance $controls.txtStepGit "running" "正在下载安装 Git..."
   497|        try {
   498|            $gitVer = $CONFIG.GitVersion
   499|            $gitFile = "Git-$gitVer-64-bit.exe"
   500|            $gitUrl = "$($CONFIG.GitMirror)/v$gitVer.windows.1/$gitFile"
   501|            $gitPath = Join-Path $CONFIG.TmpDir $gitFile
   502|
   503|            if (!(Test-Path $gitPath)) {
   504|                Download-File $gitUrl $gitPath
   505|            }
   506|
   507|            Log "静默安装 Git..."
   508|            $proc = Start-Process $gitPath -ArgumentList "/VERYSILENT /NORESTART /NOCANCEL /SP- /CLOSEAPPLICATIONS /RESTARTAPPLICATIONS /COMPONENTS=icons,ext\reg\shellhere,assoc,assoc_sh" -Wait -PassThru
   509|            if ($proc.ExitCode -eq 0) {
   510|                Refresh-Path
   511|                Advance $controls.txtStepGit "done" "Git v$gitVer 安装完成"
   512|                Log "Git 安装成功"
   513|            } else {
   514|                Advance $controls.txtStepGit "fail" "Git 安装失败 (exit: $($proc.ExitCode))"
   515|            }
   516|        } catch {
   517|            Advance $controls.txtStepGit "fail" "Git 异常: $($_.Exception.Message)"
   518|            Log "Git 安装异常: $_"
   519|        }
   520|    }
   521|
   522|    # ---- Step 3: 配置镜像源 ----
   523|    Advance $controls.txtStep3 "running" "正在配置镜像源..."
   524|    try {
   525|        # npm 淘宝源
   526|        if (Test-CommandExists "npm") {
   527|            npm config set registry $CONFIG.NpmMirror 2>$null
   528|            Log "npm 镜像源已设置: $($CONFIG.NpmMirror)"
   529|        }
   530|
   531|        # pip 清华源
   532|        $pipCmd = if (Test-CommandExists "pip") { "pip" } elseif (Test-CommandExists "python") { "python -m pip" } else { $null }
   533|        if ($pipCmd) {
   534|            & $pipCmd.Split(" ")[0] $pipCmd.Split(" ")[1..99] config set global.index-url $CONFIG.PipMirror 2>$null
   535|            Log "pip 镜像源已设置: $($CONFIG.PipMirror)"
   536|        }
   537|
   538|        Advance $controls.txtStep3 "done" "镜像源配置完成（npm 淘宝源 / pip 清华源）"
   539|    } catch {
   540|        Advance $controls.txtStep3 "fail" "镜像源配置异常: $($_.Exception.Message)"
   541|        Log "镜像源配置异常: $_"
   542|    }
   543|
   544|    # ---- Step 4: Claude Code ----
   545|    Advance $controls.txtStep4 "running" "正在安装 Claude Code..."
   546|    try {
   547|        if (Test-CommandExists "npm") {
   548|            Log "执行: npm install -g @anthropic-ai/claude-code"
   549|            $output = npm install -g @anthropic-ai/claude-code 2>&1
   550|            Log ($output | Out-String).Trim()
   551|
   552|            if (Test-CommandExists "claude") {
   553|                $ver = claude --version 2>$null
   554|                Advance $controls.txtStep4 "done" "Claude Code 安装完成 ($ver)"
   555|                Log "Claude Code 安装成功: $ver"
   556|            } else {
   557|                Refresh-Path
   558|                if (Test-CommandExists "claude") {
   559|                    $ver = claude --version 2>$null
   560|                    Advance $controls.txtStep4 "done" "Claude Code 安装完成 ($ver)"
   561|                } else {
   562|                    Advance $controls.txtStep4 "fail" "Claude Code 安装后找不到命令"
   563|                    Log "警告: claude 命令不在 PATH 中"
   564|                }
   565|            }
   566|        } else {
   567|            Advance $controls.txtStep4 "fail" "npm 不可用，无法安装 Claude Code"
   568|        }
   569|    } catch {
   570|        Advance $controls.txtStep4 "fail" "Claude Code 安装异常: $($_.Exception.Message)"
   571|        Log "Claude Code 安装异常: $_"
   572|    }
   573|
   574|    # ---- Step 5: Hermes Agent ----
   575|    Advance $controls.txtStep5 "running" "正在安装 Hermes Agent..."
   576|    try {
   577|        $pipCmd = if (Test-CommandExists "pip") { "pip" } elseif (Test-CommandExists "python") { "python -m pip" } else { $null }
   578|        if ($pipCmd) {
   579|            Log "执行: $pipCmd install hermes-agent"
   580|            $parts = $pipCmd.Split(" ")
   581|            $output = & $parts[0] $parts[1..99] install hermes-agent 2>&1
   582|            Log ($output | Out-String).Trim()
   583|
   584|            Refresh-Path
   585|            if (Test-CommandExists "hermes") {
   586|                Advance $controls.txtStep5 "done" "Hermes Agent 安装完成"
   587|                Log "Hermes Agent 安装成功"
   588|            } else {
   589|                Advance $controls.txtStep5 "fail" "Hermes Agent 安装后找不到命令"
   590|                Log "警告: hermes 命令不在 PATH 中"
   591|            }
   592|        } else {
   593|            Advance $controls.txtStep5 "fail" "pip 不可用，无法安装 Hermes Agent"
   594|        }
   595|    } catch {
   596|        Advance $controls.txtStep5 "fail" "Hermes Agent 安装异常: $($_.Exception.Message)"
   597|        Log "Hermes Agent 安装异常: $_"
   598|    }
   599|
   600|    # ---- Step 6: 写入配置 ----
   601|    Advance $controls.txtStep6 "running" "正在写入配置..."
   602|    try {
   603|        $providerIdx = $controls.cmbProvider.SelectedIndex
   604|        $apiKey = $controls.txtApiKey.Text.Trim()
   605|        $apiUrl = $controls.txtApiUrl.Text.Trim()
   606|        $model = $controls.txtModel.Text.Trim()
   607|
   608|        if ($apiKey) {
   609|            # 写入 Hermes 配置
   610|            $hermesDir = "$env:USERPROFILE\.hermes"
   611|            if (!(Test-Path $hermesDir)) { New-Item -ItemType Directory -Path $hermesDir -Force | Out-Null }
   612|
   613|            if ($providerIdx -eq 0) {
   614|                # 原生 Anthropic
   615|                if (!$model) { $model = "claude-sonnet-4-20250514" }
   616|                $configYml = @"
   617|model:
   618|  provider: anthropic
   619|  model: $model
   620|"@
   621|                # 设置环境变量
   622|                [System.Environment]::SetEnvironmentVariable("ANTHROPIC_API_KEY", $apiKey, "User")
   623|                $env:ANTHROPIC_API_KEY = $apiKey
   624|                Log "已设置 ANTHROPIC_API_KEY 环境变量"
   625|            } else {
   626|                # 自定义 API
   627|                if (!$apiUrl) { $apiUrl = "https://api.anthropic.com" }
   628|                if (!$model) { $model = "claude-sonnet-4-20250514" }
   629|                $configYml = @"
   630|model:
   631|  provider: custom
   632|  model: $model
   633|  base_url: $apiUrl
   634|"@
   635|                [System.Environment]::SetEnvironmentVariable("ANTHROPIC_API_KEY", $apiKey, "User")
   636|                $env:ANTHROPIC_API_KEY = $apiKey
   637|                Log "已设置自定义 API: $apiUrl"
   638|            }
   639|
   640|            $configPath = Join-Path $hermesDir "config.yaml"
   641|            $configYml | Out-File -FilePath $configPath -Encoding utf8 -Force
   642|            Log "Hermes 配置已写入: $configPath"
   643|
   644|            # Claude Code 也设置环境变量
   645|            [System.Environment]::SetEnvironmentVariable("ANTHROPIC_API_KEY", $apiKey, "User")
   646|            Log "Claude Code ANTHROPIC_API_KEY 已设置"
   647|        } else {
   648|            Log "未填写 API Key，跳过配置（首次运行时手动配置）"
   649|        }
   650|
   651|        Advance $controls.txtStep6 "done" "配置写入完成"
   652|    } catch {
   653|        Advance $controls.txtStep6 "fail" "配置写入异常: $($_.Exception.Message)"
   654|        Log "配置异常: $_"
   655|    }
   656|
   657|    # ---- Step 7: 验证 ----
   658|    Advance $controls.txtStep7 "running" "正在验证安装..."
   659|    $allOk = $true
   660|    $results = @()
   661|
   662|    if (Test-CommandExists "node") {
   663|        $v = node --version 2>$null
   664|        $results += "Node.js $v ✓"
   665|        Log "验证 Node.js: $v ✓"
   666|    } else {
   667|        $results += "Node.js ✗"
   668|        $allOk = $false
   669|    }
   670|
   671|    if (Test-CommandExists "python") {
   672|        $v = python --version 2>$null
   673|        $results += "$v ✓"
   674|        Log "验证 Python: $v ✓"
   675|    } else {
   676|        $results += "Python ✗"
   677|        $allOk = $false
   678|    }
   679|
   680|    if (Test-CommandExists "git") {
   681|        $v = git --version 2>$null
   682|        $results += "$v ✓"
   683|        Log "验证 Git: $v ✓"
   684|    } else {
   685|        $results += "Git ✗"
   686|        $allOk = $false
   687|    }
   688|
   689|    $v = cmd.exe /c "claude.cmd --version" 2>$null
   690|    if ($v) {
   691|        $results += "Claude Code $v ✓"
   692|        Log "验证 Claude Code: $v ✓"
   693|    } else {
   694|        $results += "Claude Code ✗"
   695|        $allOk = $false
   696|    }
   697|
   698|    if (Test-CommandExists "hermes") {
   699|        $results += "Hermes Agent ✓"
   700|        Log "验证 Hermes Agent: ✓"
   701|    } else {
   702|        $results += "Hermes Agent ✗"
   703|        $allOk = $false
   704|    }
   705|
   706|    if ($allOk) {
   707|        Advance $controls.txtStep7 "done" "全部验证通过！"
   708|        $controls.txtDoneMsg.Text = "所有组件安装成功！`n`n$($results -join '  |  ')"
   709|        $controls.txtDoneUsage.Text = "关闭此窗口，打开新的 PowerShell 窗口，依次输入：`n`nhermes setup`nhermes`nclaude`n`n注意：必须重新打开终端窗口才能生效"
   710|    } else {
   711|        Advance $controls.txtStep7 "fail" "部分组件验证失败"
   712|        $controls.txtDoneMsg.Text = "部分组件安装失败，请查看日志排查`n`n$($results -join '  |  ')"
   713|        $controls.txtDoneUsage.Text = "可以重新运行安装器重试，或手动安装失败的组件"
   714|    }
   715|
   716|    Log "=== 安装完成 ==="
   717|}
   718|
   719|# ---- 页面切换 ----
   720|$script:currentPage = 0
   721|$sharedState = @{ currentPage = 0 }
   722|$pages = @($controls.pageCheck, $controls.pageConfig, $controls.pageInstall, $controls.pageDone)
   723|
   724|function Show-Page($idx) {
   725|    $pages | ForEach-Object { $_.Visibility = "Collapsed" }
   726|    $pages[$idx].Visibility = "Visible"
   727|    $controls.progressBar.Value = 0
   728|
   729|    if ($idx -gt 0 -and $idx -lt 3) {
   730|        $controls.btnBack.Visibility = "Visible"
   731|    } else {
   732|        $controls.btnBack.Visibility = "Collapsed"
   733|    }
   734|
   735|    switch ($idx) {
   736|        0 { $controls.btnNext.Content = "开始检测 →" }
   737|        1 { $controls.btnNext.Content = "开始安装 →" }
   738|        2 { 
   739|            $controls.btnNext.Content = "安装中..."
   740|            $controls.btnNext.IsEnabled = $false
   741|        }
   742|        3 { 
   743|            $controls.btnNext.Content = "完成"
   744|            $controls.btnNext.IsEnabled = $true
   745|        }
   746|    }
   747|    $script:currentPage = $idx
   748|    $sharedState.currentPage = $idx
   749|}
   750|
   751|# ---- Provider 切换 ----
   752|$controls.cmbProvider.Add_SelectionChanged({
   753|    $isCustom = $controls.cmbProvider.SelectedIndex -eq 1
   754|    if ($isCustom) { $vis = "Visible" } else { $vis = "Collapsed" }
   755|    $controls.lblApiUrl.Visibility = $vis
   756|    $controls.txtApiUrl.Visibility = $vis
   757|    $controls.lblModel.Visibility = $vis
   758|    $controls.txtModel.Visibility = $vis
   759|    
   760|    if ($isCustom) {
   761|        $controls.txtApiUrl.Text = ""
   762|        $controls.txtApiUrl.Focus()
   763|    } else {
   764|        $controls.txtApiUrl.Text = "https://api.anthropic.com"
   765|    }
   766|})
   767|
   768|# ---- 按钮事件 ----
   769|$controls.btnNext.Add_Click({
   770|    switch ($sharedState.currentPage) {
   771|        0 {
   772|            # 检测完成 → 进入配置页
   773|            Show-Page 1
   774|        }
   775|        1 {
   790|
   791|            # 配置完成 → 开始安装
   792|            Show-Page 2
   793|            $sharedState.installDone = $false
   794|            $sharedState.installOk = $false
   795|
   796|            # UI 定时器：轮询安装完成标志，自动切到完成页
   797|            $timer = New-Object System.Windows.Threading.DispatcherTimer
   798|            $timer.Interval = [TimeSpan]::FromMilliseconds(500)
   799|            $timer.Add_Tick({
   800|                if ($sharedState.installDone) {
   801|                    $timer.Stop()
   802|                    $pages = @($controls.pageCheck, $controls.pageConfig, $controls.pageInstall, $controls.pageDone)
   803|                    $pages | ForEach-Object { $_.Visibility = "Collapsed" }
   804|                    $controls.pageDone.Visibility = "Visible"
   805|                    $controls.progressBar.Value = 100
   806|                    $controls.btnNext.Content = "完成"
   807|                    $controls.btnNext.IsEnabled = $true
   808|                    $controls.btnBack.Visibility = "Collapsed"
   809|                    $sharedState.currentPage = 3
   810|                    # 直接在这里设置完成页文字（避免 BeginInvoke 竞争）
   811|                    $controls.txtDoneMsg.Text = $sharedState.doneMsg
   812|                    $controls.txtDoneUsage.Text = $sharedState.doneUsage
   813|                }
   814|            })
   815|            $timer.Start()
   816|
   817|            # 异步执行安装
   818|            $runspace = [runspacefactory]::CreateRunspace()
   819|            $runspace.Open()
   820|            $runspace.SessionStateProxy.SetVariable("controls", $controls)
   821|            $runspace.SessionStateProxy.SetVariable("window", $window)
   822|            $runspace.SessionStateProxy.SetVariable("sharedState", $sharedState)
   823|            $runspace.SessionStateProxy.SetVariable("detectResults", $detectResults)
   824|            $runspace.SessionStateProxy.SetVariable("CONFIG", $CONFIG)
   825|
   826|            $ps = [powershell]::Create()
   827|            $ps.Runspace = $runspace
   828|            $ps.AddScript({
   829|                # 重新定义函数（runspace 中不可用主线程的函数）
   830|                function Log($msg) {
   831|                    $timestamp = Get-Date -Format "HH:mm:ss"
   832|                    $controls.txtLog.Dispatcher.Invoke([action]{
   833|                        $controls.txtLog.AppendText("[$timestamp] $msg`r`n")
   834|                        $controls.txtLog.ScrollToEnd()
   835|                    })
   836|                }
   837|
   838|                function Set-Step($ctrl, $status, $text) {
   839|                    $icon = switch ($status) {
   840|                        "running"  { [char]0x1F504 }
   841|                        "done"     { [char]0x2705 }
   842|                        "skip"     { [char]0x23ED }
   843|                        "fail"     { [char]0x274C }
   844|                        default    { [char]0x2B1C }
   845|                    }
   846|                    $ctrl.Dispatcher.Invoke([action]{ $ctrl.Text = "$icon $text" })
   847|                }
   848|
   849|                function Download-File($url, $dest, $timeoutSec=90) {
   850|                    Log "下载: $url (超时 ${timeoutSec}s)"
   851|                    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
   852|                    $wc = New-Object System.Net.WebClient
   853|                    $wc.Headers.Add("User-Agent", "Agent-Installer/1.0")
   854|                    # 异步下载 + 超时
   855|                    $task = $wc.DownloadFileTaskAsync($url, $dest)
   856|                    if ($task.Wait([TimeSpan]::FromSeconds($timeoutSec))) {
   857|                        if (Test-Path $dest) {
   858|                            $sizeMB = [math]::Round((Get-Item $dest).Length / 1MB, 1)
   859|                            Log "已下载: $dest ($sizeMB MB)"
   860|                        }
   861|                    } else {
   862|                        $wc.CancelAsync()
   863|                        throw "下载超时 (${timeoutSec}s)"
   864|                    }
   865|                }
   866|
   867|                function Refresh-Path {
   868|                    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
   869|                }
   870|
   871|                function Test-CommandExists($cmd) {
   872|                    $null -ne (Get-Command $cmd -ErrorAction SilentlyContinue)
   873|                }
   874|
   875|                # ---- 安装流程 ----
   876|                $totalSteps = 8
   877|                $currentStep = 0
   878|
   879|                function Advance($ctrl, $status, $text) {
   880|                    Set-Step $ctrl $status $text
   881|                    $script:currentStep++
   882|                    $val = [math]::Min(100, ($currentStep / $totalSteps) * 100)
   883|                    $controls.progressBar.Dispatcher.Invoke([action]{ $controls.progressBar.Value = $val })
   884|                }
   885|
   886|                $tmpDir = $CONFIG.TmpDir
   887|                if (!(Test-Path $tmpDir)) { New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null }
   888|
   889|                # Step 1: Node.js
   890|                if ($detectResults.NodeInstalled) {
   891|                    Advance $controls.txtStep1 "skip" "Node.js 已安装，跳过"
   892|                    Log "Node.js 已存在，跳过"
   893|                } else {
   894|                    Advance $controls.txtStep1 "running" "正在下载安装 Node.js..."
   895|                    try {
   896|                        $nodeVer = $CONFIG.NodeVersion
   897|                        $arch = if ($env:PROCESSOR_ARCHITECTURE -eq "ARM64") { "arm64" } else { "x64" }
   898|                        $nodeFile = "node-v$nodeVer-$arch.msi"
   899|                        $nodeUrl = "$($CONFIG.NodeMirror)/v$nodeVer/$nodeFile"
   900|                        $nodePath = Join-Path $tmpDir $nodeFile
   901|
   902|                        if (!(Test-Path $nodePath)) {
   903|                            $nodeUrls = @(
   904|                                "$($CONFIG.NodeMirror)/v$nodeVer/$nodeFile",
   905|                                "https://nodejs.org/dist/v$nodeVer/$nodeFile",
   906|                                "https://npmmirror.com/mirrors/node/v$nodeVer/$nodeFile"
   907|                            )
   908|                            $downloaded = $false
   909|                            foreach ($nodeUrl in $nodeUrls) {
   910|                                try { Download-File $nodeUrl $nodePath; $downloaded = $true; break } catch { Log "失败，切换..." }
   911|                            }
   912|                            if (!$downloaded) { throw "Node.js 所有镜像源下载失败" }
   913|                        }
   914|                        Log "静默安装 Node.js..."
   915|                        $proc = Start-Process "msiexec.exe" -ArgumentList "/i `"$nodePath`" /qn /norestart" -Wait -PassThru -Verb RunAs
   916|                        if ($proc.ExitCode -eq 0 -or $proc.ExitCode -eq 3010) {
   917|                            Refresh-Path
   918|                            Advance $controls.txtStep1 "done" "Node.js v$nodeVer 安装完成"
   919|                        } else {
   920|                            Advance $controls.txtStep1 "fail" "Node.js 安装失败 (exit: $($proc.ExitCode))"
   921|                        }
   922|                    } catch {
   923|                        Advance $controls.txtStep1 "fail" "Node.js 异常: $($_.Exception.Message)"
   924|                        Log "异常: $_"
   925|                    }
   926|                }
   927|
   928|                # Step 2: Python
   929|                if ($detectResults.PythonInstalled) {
   930|                    Advance $controls.txtStep2 "skip" "Python 已安装，跳过"
   931|                } else {
   932|                    Advance $controls.txtStep2 "running" "正在下载安装 Python..."
   933|                    try {
   934|                        $pyVer = $CONFIG.PythonVersion
   935|                        $pyFile = "python-$pyVer-amd64.exe"
   936|                        $pyUrl = "$($CONFIG.PythonMirror)/$pyVer/$pyFile"
   937|                        $pyPath = Join-Path $tmpDir $pyFile
   938|
   939|                        if (!(Test-Path $pyPath)) {
   940|                            $pyUrls = @(
   941|                                "$($CONFIG.PythonMirror)/$pyVer/$pyFile",
   942|                                "https://www.python.org/ftp/python/$pyVer/$pyFile",
   943|                                "https://npmmirror.com/mirrors/python/$pyVer/$pyFile"
   944|                            )
   945|                            $downloaded = $false
   946|                            foreach ($pyUrl in $pyUrls) {
   947|                                try { Download-File $pyUrl $pyPath; $downloaded = $true; break } catch { Log "失败，切换..." }
   948|                            }
   949|                            if (!$downloaded) { throw "Python 所有镜像源下载失败" }
   950|                        }
   951|                        Log "静默安装 Python..."
   952|                        $proc = Start-Process $pyPath -ArgumentList "/quiet InstallAllUsers=0 PrependPath=1 Include_pip=1" -Wait -PassThru -Verb RunAs
   953|                        if ($proc.ExitCode -eq 0) {
   954|                            Refresh-Path
   955|                            Advance $controls.txtStep2 "done" "Python $pyVer 安装完成"
   956|                        } else {
   957|                            Advance $controls.txtStep2 "fail" "Python 安装失败 (exit: $($proc.ExitCode))"
   958|                        }
   959|                    } catch {
   960|                        Advance $controls.txtStep2 "fail" "Python 异常: $($_.Exception.Message)"
   961|                    }
   962|                }
   963|
   964|                # Step Git: Git
   965|                if ($detectResults.GitInstalled) {
   966|                    Advance $controls.txtStepGit "skip" "Git 已安装，跳过"
   967|                } else {
   968|                    Advance $controls.txtStepGit "running" "正在下载安装 Git..."
   969|                    try {
   970|                        $gitVer = $CONFIG.GitVersion
   971|                        $gitFile = "Git-$gitVer-64-bit.exe"
   972|                        $gitPath = Join-Path $tmpDir $gitFile
   973|                        if (!(Test-Path $gitPath)) {
   974|                            # 多镜像源下载，失败自动切换
   975|                            $gitUrls = @(
   976|                                "$($CONFIG.GitMirror)/v$gitVer.windows.1/$gitFile",
   977|                                "https://github.com/git-for-windows/git/releases/download/v$gitVer.windows.1/$gitFile",
   978|                                "https://registry.npmmirror.com/-/binary/git-for-windows/v$gitVer.windows.1/$gitFile"
   979|                            )
   980|                            $downloaded = $false
   981|                            foreach ($gitUrl in $gitUrls) {
   982|                                try {
   983|                                    Log "尝试: $gitUrl"
   984|                                    Download-File $gitUrl $gitPath
   985|                                    if (Test-Path $gitPath) { $downloaded = $true; break }
   986|                                } catch {
   987|                                    Log "失败，切换下一个源..."
   988|                                }
   989|                            }
   990|                            if (!$downloaded) { throw "所有镜像源下载失败" }
   991|                        }
   992|                        Log "静默安装 Git..."
   993|                        $proc = Start-Process $gitPath -ArgumentList "/VERYSILENT /NORESTART /NOCANCEL /SP- /CLOSEAPPLICATIONS /RESTARTAPPLICATIONS /COMPONENTS=icons,ext\reg\shellhere,assoc,assoc_sh" -Wait -PassThru
   994|                        if ($proc.ExitCode -eq 0) {
   995|                            Refresh-Path
   996|                            Advance $controls.txtStepGit "done" "Git v$gitVer 安装完成"
   997|                        } else {
   998|                            Advance $controls.txtStepGit "fail" "Git 安装失败 (exit: $($proc.ExitCode))"
   999|                        }
  1000|                    } catch {
  1001|