param([string]$InterfaceAlias)

$ErrorActionPreference = 'Stop'
$kitRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMdd-HHmmssZ')
$outDir = Join-Path $kitRoot (Join-Path 'output' "LinksysAudit-$stamp")
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

function Test-TcpPort([string]$Address, [int]$Port) {
    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $async = $client.BeginConnect($Address, $Port, $null, $null)
        if (-not $async.AsyncWaitHandle.WaitOne(1200, $false)) { return [pscustomobject]@{ port=$Port; open=$false; result='timeout' } }
        $client.EndConnect($async)
        return [pscustomobject]@{ port=$Port; open=$true; result='connected' }
    } catch {
        return [pscustomobject]@{ port=$Port; open=$false; result=$_.Exception.GetBaseException().GetType().Name }
    } finally { $client.Close() }
}

function Get-PageSummary([string]$Url) {
    $request = [System.Net.HttpWebRequest]::Create($Url)
    $request.Method='GET'; $request.Timeout=1800; $request.ReadWriteTimeout=1800
    $request.AllowAutoRedirect=$false; $request.UseDefaultCredentials=$false
    $request.Credentials=$null; $request.Proxy=$null
    $request.UserAgent='Linksys-E2500-Audit-Kit/1.0 (read-only)'
    $response=$null
    try {
        $response=$request.GetResponse()
        $reader=New-Object System.IO.StreamReader($response.GetResponseStream())
        try {
            $buffer=New-Object char[] 8192
            $count=$reader.Read($buffer,0,$buffer.Length)
            $body=if($count -gt 0){-join $buffer[0..($count-1)]}else{''}
        } finally { $reader.Dispose() }
        $title=$null
        if ($body -match '(?is)<title[^>]*>\s*(.*?)\s*</title>') { $title=[System.Net.WebUtility]::HtmlDecode($Matches[1]).Trim() }
        return [pscustomobject]@{ url=$Url; status_code=[int]$response.StatusCode; server=[string]$response.Headers['Server']; title=$title; body_saved=$false }
    } catch [System.Net.WebException] {
        $code=$null
        if ($_.Exception.Response) { $code=[int]$_.Exception.Response.StatusCode; $_.Exception.Response.Close() }
        return [pscustomobject]@{ url=$Url; status_code=$code; error=$_.Exception.Status.ToString(); body_saved=$false }
    } catch {
        return [pscustomobject]@{ url=$Url; error=$_.Exception.GetBaseException().GetType().Name; body_saved=$false }
    } finally { if ($response) { $response.Close() } }
}

$os=Get-CimInstance Win32_OperatingSystem
$physical=@(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.MediaType -eq '802.3' -or $_.Name -match 'Ethernet' })
if ($InterfaceAlias) { $physical=@($physical | Where-Object Name -EQ $InterfaceAlias) }
$adapterRows=@(); $gatewaySet=[System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($nic in $physical) {
    $ipif=Get-NetIPInterface -InterfaceIndex $nic.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue
    $cfg=Get-NetIPConfiguration -InterfaceIndex $nic.ifIndex -ErrorAction SilentlyContinue
    $v4=@(); if($cfg.IPv4Address){$v4=@($cfg.IPv4Address | ForEach-Object {[pscustomobject]@{address=$_.IPAddress;prefix_length=$_.PrefixLength}})}
    $gw=@(); if($cfg.IPv4DefaultGateway){$gw=@($cfg.IPv4DefaultGateway | ForEach-Object {$_.NextHop} | Where-Object {$_}); foreach($g in $gw){[void]$gatewaySet.Add([string]$g)}}
    $dns=@(); if($cfg.DnsServer -and $cfg.DnsServer.ServerAddresses){$dns=@($cfg.DnsServer.ServerAddresses)}
    $neighbors=@(); try{$neighbors=@(Get-NetNeighbor -InterfaceIndex $nic.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object State -NotIn @('Unreachable','Incomplete') | Select-Object IPAddress,LinkLayerAddress,State)}catch{}
    $adapterRows += [pscustomobject]@{name=$nic.Name;description=$nic.InterfaceDescription;status=[string]$nic.Status;link_speed=[string]$nic.LinkSpeed;mac_address=$nic.MacAddress;interface_index=[int]$nic.ifIndex;dhcp_ipv4=if($ipif){[string]$ipif.Dhcp}else{$null};ipv4=$v4;default_gateways=$gw;dns_servers=$dns;neighbor_cache=$neighbors}
}

$gatewayRows=@()
foreach($address in $gatewaySet){
    $ping=@(& "$env:SystemRoot\System32\ping.exe" -n 1 -w 1000 $address 2>&1 | ForEach-Object {[string]$_})
    $ports=@(80,443,22,23,8080,8443 | ForEach-Object {Test-TcpPort $address $_})
    $pages=@(); if(($ports|Where-Object{$_.port -eq 80 -and $_.open}).Count){$pages+=Get-PageSummary "http://$address/"}; if(($ports|Where-Object{$_.port -eq 443 -and $_.open}).Count){$pages+=Get-PageSummary "https://$address/"}
    $gatewayRows += [pscustomobject]@{address=$address;ping_output=$ping;tcp_management_ports=$ports;landing_pages=$pages;possible_linksys=[bool](($pages|Where-Object{($_.server -match 'Linksys|Cisco') -or ($_.title -match 'Linksys|E2500|Smart Wi-Fi')}).Count -gt 0)}
}
$routes=@(Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Select-Object InterfaceAlias,InterfaceIndex,NextHop,RouteMetric,State)
$result=[ordered]@{
    report_type='Linksys E2500 direct-link read-only host audit'
    collected_at_utc=(Get-Date).ToUniversalTime().ToString('o')
    host=[ordered]@{computer_name=$env:COMPUTERNAME;windows_caption=$os.Caption;windows_version=$os.Version;powershell_version=$PSVersionTable.PSVersion.ToString();elevated=([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)}
    selected_interface_alias=$InterfaceAlias
    physical_adapters=$adapterRows
    default_routes=$routes
    gateway_probes=$gatewayRows
    scope=@('Read-only; no adapter, route, firewall, DNS, router, firmware, or credential changes.','Only configured default gateways probed; no LAN sweep or internet host checks.','Unauthenticated HTTP(S) root page only; response bodies, cookies, and credentials are not saved.')
    limitations=@('Runs on the Windows host computer, not on the Linksys router. Router USB storage does not autorun this program.','A router with no address reachable from current PC configuration needs a separately approved temporary host address or router-side access.','Does not establish firmware recovery capability or validate an image.')
}
$json=$result|ConvertTo-Json -Depth 9
[IO.File]::WriteAllText((Join-Path $outDir 'audit.json'),$json,(New-Object Text.UTF8Encoding($false)))
$lines=@('Linksys E2500 direct-link audit completed (read-only).',"UTC: $($result.collected_at_utc)","Host: $env:COMPUTERNAME / $($os.Caption)","Physical adapters recorded: $($adapterRows.Count)")
if(-not $adapterRows.Count){$lines+='No physical adapters matched. Check Ethernet and optional -InterfaceAlias.'}
foreach($a in $adapterRows){$lines += "Adapter: $($a.name); status=$($a.status); speed=$($a.link_speed); DHCP=$($a.dhcp_ipv4); IPv4=$(($a.ipv4|ForEach-Object{$_.address}) -join ','); gateway=$($a.default_gateways -join ',')"}
if(-not $gatewayRows.Count){$lines+='No configured IPv4 default gateway found; router may not have issued DHCP or this may not be the intended adapter.'}
foreach($g in $gatewayRows){$open=($g.tcp_management_ports|Where-Object open|ForEach-Object{$_.port}) -join ', ';$lines += "Gateway $($g.address): responding management TCP ports: $open; possible Linksys page: $($g.possible_linksys)";foreach($p in $g.landing_pages){$lines += "  $($p.url) status=$($p.status_code) title=$($p.title) server=$($p.server)"}}
$lines += ''; $lines += 'No settings changed. Review IP/MAC details before sharing.'
[IO.File]::WriteAllLines((Join-Path $outDir 'summary.txt'),$lines,(New-Object Text.UTF8Encoding($false)))
Write-Host "Audit saved to: $outDir" -ForegroundColor Green
Write-Host 'Read-only checks only; no settings or credentials were changed.'

