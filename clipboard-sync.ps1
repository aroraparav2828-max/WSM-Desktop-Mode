Add-Type -AssemblyName System.Windows.Forms
$lastText = ""
$key = "$PSScriptRoot\runtime\config\guest\id_ed25519"

while ($true) {
    try {
        if ([System.Windows.Forms.Clipboard]::ContainsText()) {
            $curText = [System.Windows.Forms.Clipboard]::GetText()
            if ($curText -ne $lastText) {
                $lastText = $curText
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($curText)
                $b64 = [Convert]::ToBase64String($bytes)
                ssh -i $key -p 2222 -o StrictHostKeyChecking=no -o ConnectTimeout=1 wsm@127.0.0.1 "echo '$b64' | base64 -d | LANG=en_US.UTF-8 pbcopy" 2>$null
            }
        }
    } catch {}
    Start-Sleep -Milliseconds 500
}
