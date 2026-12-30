# Mede o tempo das consultas principais (RNF04). Pede o login do administrador; nada de senha no arquivo.
$ErrorActionPreference = 'Stop'
$base = 'http://127.0.0.1:8080'
$repeticoes = 50

$c = Get-Credential -Message 'E-mail e senha do administrador'
$corpo = @{ email = $c.UserName; senha = $c.GetNetworkCredential().Password } | ConvertTo-Json
$login = Invoke-RestMethod -Method Post -Uri "$base/auth/login" -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($corpo))
$h = @{ Authorization = "Bearer $($login.token)" }

$primeira = Invoke-RestMethod -Uri "$base/solicitacoes?size=1" -Headers $h
$total = $primeira.totalElements
if ($null -eq $total) { $total = $primeira.page.totalElements }
$id = $primeira.content[0].id
$idPonto = $primeira.content[0].idPonto

$consultas = @(
    "/solicitacoes?size=100",
    "/solicitacoes?situacao=AGENDADA&size=20",
    "/solicitacoes?idPonto=$idPonto&situacao=SOLICITADA&size=20",
    "/solicitacoes/$id",
    "/historicos?idSolicitacao=$id",
    "/pontos?municipio=Aracaju&size=20",
    "/pontos?idMaterial=1&size=20",
    "/resumo/solicitacoes-por-situacao",
    "/resumo/quantidades-recolhidas"
)

function Percentil95($valores) {
    $ordenados = @($valores | Sort-Object)
    $ordenados[[Math]::Ceiling($ordenados.Count * 0.95) - 1]
}

$todos = @()
$linhas = foreach ($consulta in $consultas) {
    $tempos = foreach ($i in 1..$repeticoes) {
        $r = [Diagnostics.Stopwatch]::StartNew()
        Invoke-WebRequest -UseBasicParsing -Uri "$base$consulta" -Headers $h | Out-Null
        $r.Stop()
        $r.Elapsed.TotalMilliseconds
    }
    $todos += $tempos
    "| ``$consulta`` | {0:N0} | {1:N0} | {2:N0} |" -f ($tempos | Measure-Object -Average).Average, (Percentil95 $tempos), ($tempos | Measure-Object -Maximum).Maximum
}

$pc = Get-CimInstance Win32_ComputerSystem
$cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name
$so = (Get-CimInstance Win32_OperatingSystem).Caption
$p95 = Percentil95 $todos
$meta = if ($p95 -le 2000) { 'atingida' } else { 'NÃO atingida' }

$relatorio = @(
    "# Desempenho (RNF04)", "",
    "- Data: $(Get-Date -Format 'dd/MM/yyyy HH:mm')",
    "- Máquina: $cpu, $([Math]::Round($pc.TotalPhysicalMemory / 1GB)) GB de RAM, $so",
    "- Ferramenta: PowerShell $($PSVersionTable.PSVersion) (Invoke-WebRequest), $repeticoes repetições por consulta, em sequência",
    "- Solicitações no banco: $total", "",
    "| Consulta | Média (ms) | P95 (ms) | Máximo (ms) |", "|---|---|---|---|"
) + $linhas + @("", "P95 geral: $([Math]::Round($p95)) ms. Meta de 2.000 ms $meta.")

$saida = Join-Path $PSScriptRoot 'resultado_desempenho.md'
$relatorio | Set-Content -Path $saida -Encoding UTF8
$relatorio
