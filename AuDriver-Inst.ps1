#!/usr/bin/env pwsh


param(
    [Parameter(Mandatory=$true)]
    [string]$Function,
    [Parameter(Mandatory=$true)]
    [string]$Driver
)

function PckInst() {
    bash -c "sudo apt update && sudo apt full-upgrade -y"
    $kernelVersion = (bash -c "uname -r").Trim()
    bash -c "sudo apt install -y linux-headers-$kernelVersion build-essential bc dkms git libelf-dev rfkill iw"
}

function ModInst() {

    switch($Driver) {
        "8812au" {
            $folderPath = "~/8812au-driver"
            $instPath = "8812au-20210820"
            $repo = "https://github.com/morrownr/8812au-20210820.git"
        }

        "8821au" {
            $folderPath = "~/8821au-driver"
            $instPath = "8821au-20210708"
            $repo = "https://github.com/morrownr/8821au-20210708"
        }

        default {
            exit
        }
    }


    $originalLocation = Get-Location

    if (Test-Path $folderPath) {
        Set-Location $folderPath
        Set-Location $instPath
        bash -c "sudo ./uninstall-driver.sh"
        Set-Location $originalLocation
        Remove-Item $folderPath -Recurse -Force
    }

    New-Item -Path $folderPath -ItemType Directory -Force
    Set-Location $folderPath
    bash -c "git clone $repo"
    Set-Location $instPath
    bash -c "sudo ./install-driver.sh"
    Set-Location $originalLocation


}

function LoadMod() {
        switch($Driver) {
        "8812au" {
            $module = "8812au"
        }

        "8821au" {
            $module = "8821au"
        }

        default {
            exit
        }
    }
    $moduleLoaded = lsmod | Select-String $module
    if($moduleLoaded) {
        Write-Output "Module loaded"
    } else {
        bash -c "sudo modprobe $module"
    }
}


switch($Function) {
    "PckInst" {
        PckInst
    }

    "ModInst" {
        ModInst
    }

    "LoadMod" {
        LoadMod
    }
}