$wsmRoot = $PSScriptRoot
Get-Process | Where-Object { $_.Name -match "WsmManager|wsmd|wsm|qemu" } | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 1

$qemuBin = "$wsmRoot\runtime\reims-ctl\qemu\current\bin"
$vmDir = "$wsmRoot\runtime\reims-ctl\vms\wsm-default"
$romFile = (Get-ChildItem -Path "$wsmRoot\runtime\reims-ctl\prebuilt" -Filter "ReimsGraphics-*.rom" | Select-Object -First 1).FullName

$env:PATH = "$qemuBin;" + $env:PATH
$env:REIMS_VGPU_LOG = "warn"
$env:REIMS_VGPU_WINDOW = "1"

$proc = Start-Process -FilePath "$qemuBin\qemu-system-x86_64.exe" `
  -WorkingDirectory $vmDir `
  -PassThru `
  -ArgumentList @(
    "-name", "wsm-default",
    "-machine", "q35,memory-backend=ram,max-ram-below-4g=1G",
    "-object", "memory-backend-ram,id=ram,size=8192M,share=on",
    "-accel", "whpx",
    "-m", "8192M",
    "-cpu", "Skylake-Client-noTSX-IBRS,kvm=on,vendor=GenuineIntel,+invtsc,vmware-cpuid-freq=on,+ssse3,+sse4.2,+popcnt,+avx,+aes,+xsave,+xsaveopt,check",
    "-smp", "4,sockets=1,cores=4,threads=1",
    "-global", "ICH9-LPC.acpi-pci-hotplug-with-bridge-support=off",
    "-global", "ICH9-LPC.disable_s3=1",
    "-device", "pcie-root-port,bus=pcie.0,addr=0x1,slot=1,speed=16,width=32",
    "-device", "isa-applesmc,osk=ourhardworkbythesewordsguardedpleasedontsteal(c)AppleComputerInc",
    "-drive", "if=pflash,format=raw,readonly=on,file=OVMF_CODE.fd",
    "-drive", "if=pflash,format=raw,file=OVMF_VARS.fd",
    "-smbios", "type=2",
    "-smbios", "type=17,speed=2666,memory_type=26",
    "-device", "ich9-ahci,id=sata,addr=0x2",
    "-drive", "id=opencore,if=none,format=qcow2,file=opencore.qcow2",
    "-device", "ide-hd,bus=sata.2,drive=opencore,bootindex=1",
    "-drive", "id=disk,if=none,format=qcow2,file=disk.qcow2,cache=writeback,discard=unmap,detect-zeroes=unmap,l2-cache-size=64M",
    "-device", "ide-hd,bus=sata.3,drive=disk,rotation_rate=1",
    "-netdev", "user,id=net0,hostfwd=tcp:127.0.0.1:2222-:22",
    "-device", "virtio-net-pci,netdev=net0,id=net0,mac=52:54:00:a0:a5:05,addr=0x3",
    "-vga", "none",
    "-device", "reims-graphics-pci,id=gfx,bus=pcie.0,addr=0x4,romfile=$romFile",
    "-device", "qemu-xhci,id=xhci,addr=0x5,conditional-intr-mapping=on,p2=7,p3=7",
    "-device", "usb-kbd,id=kbd,bus=xhci.0",
    "-device", "usb-tablet,id=tablet,bus=xhci.0",
    "-audiodev", "dsound,id=snd0",
    "-device", "virtio-sound-pci,id=audio,audiodev=snd0,addr=0x7,streams=1",
    "-device", "virtio-sound-pci,id=audioin,audiodev=snd0,addr=0x8,streams=1,input-streams=1",
    "-device", "ich9-intel-hda,id=hda,addr=0x1b",
    "-device", "hda-output,bus=hda.0,audiodev=snd0",
    "-vnc", "127.0.0.1:15,display=gfx",
    "-display", "none",
    "-serial", "none",
    "-monitor", "none"
  )

Start-Sleep -Seconds 2
if ($proc -and !$proc.HasExited) { $proc.PriorityClass = 'AboveNormal' }
if (Test-Path "$wsmRoot\clipboard-sync.ps1") {
    Start-Process powershell -WindowStyle Minimized -ArgumentList "-NoProfile -ExecutionPolicy Bypass -STA -File `"$wsmRoot\clipboard-sync.ps1`""
}
