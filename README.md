# 🃏 Dark Joker Pro – Shutdown Timer

A customizable Windows shutdown timer built with PowerShell and Windows Forms, featuring a dark-themed graphical interface.

## 📸 Overview

Dark Joker Pro started as a simple PowerShell shutdown script and evolved into a Windows desktop application with a custom graphical interface.

## ✨ Features

- **Custom Dark UI:** Dark-themed interface inspired by the Joker.
- **Flexible Scheduling:** Schedule shutdowns in seconds, minutes, or hours.
- **Live Countdown:** Displays the remaining time in real time.
- **Shutdown Schedule:** Shows the exact date and time of the scheduled shutdown.
- **State Persistence:** Saves timer information locally using JSON.
- **Timer Restoration:** Restores the remaining countdown when reopening the application.
- **Cancel & Edit:** Cancel an active shutdown and configure a new one.
- **Input Validation:** Prevents invalid duration values.

## 🛠️ Technologies Used

- PowerShell
- Windows Forms
- .NET Framework
- JSON
- Windows Shutdown Utility

## 💻 Requirements

- Windows 10 / Windows 11
- Windows PowerShell 5.1
- .NET Framework / Windows Forms support

## 🚀 Getting Started

1. Download or clone this repository.
2. Keep `ShutdownTimer.ps1` and `joker-banner.png` in the same directory.
3. Open PowerShell in the project directory.
4. Run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\ShutdownTimer.ps1"
```

Review the script before running it. Execution Policy Bypass applies only to this PowerShell process.

## ⚙️ How It Works

The application uses Windows' built-in `shutdown.exe` utility to schedule or cancel system shutdowns.

It also stores the scheduled shutdown deadline in a local JSON file, allowing the application to restore the countdown after being closed and reopened.

Closing the application window does not cancel the scheduled shutdown.

## ⚠️ Disclaimer

This application schedules an actual Windows system shutdown.

Save your work before scheduling a shutdown.

## 👨‍💻 Author

**Saif Eldien Mohamed**

---

*Built as a personal project to explore PowerShell automation, GUI development, and application state persistence.*
