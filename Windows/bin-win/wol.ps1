# ================================================================================
# Wake On LAN マジックパケットを送信する
# ================================================================================

# 起動したい端末の MAC アドレスを設定する・未設定なら実行時に入力を求める
$macAddress = 'XX:XX:XX:XX:XX:XX';

$ErrorActionPreference = 'Stop';
$exitCode = 0;
try {
  if($macAddress -eq 'XX:XX:XX:XX:XX:XX') {
    $macAddress = Read-Host 'MAC アドレスを入力してください (例 : AA:BB:CC:DD:EE:FF) ';
  }
  
  $macAddress = $macAddress.Trim().Replace('-', ':');
  if($macAddress -notmatch '^([0-9A-F]{2}:){5}[0-9A-F]{2}$') {
    throw 'MAC アドレスをコロンまたはハイフン区切りの16進数で指定してください';
  }
  
  # 先頭の FF 6 バイトに続けて MAC アドレスを16回繰り返す
  [byte[]]$macBytes = $macAddress.Split(':') | ForEach-Object { [Convert]::ToByte($_, 16) };
  [byte[]]$magicPacket = @(0xFF) * 6 + $macBytes * 16;
  
  $client = New-Object System.Net.Sockets.UdpClient;
  try {
    $client.EnableBroadcast = $true;
    $client.Connect([System.Net.IPAddress]::Broadcast, 9);
    [void]$client.Send($magicPacket, $magicPacket.Length);
    Write-Host "Magic Packet を $macAddress 宛に送信しました";
  }
  finally {
    $client.Dispose();
  }
}
catch {
  Write-Host $_.Exception.Message -ForegroundColor Red;
  $exitCode = 1;
}

[void](Read-Host 'Enter キーで閉じます…');
exit $exitCode;
