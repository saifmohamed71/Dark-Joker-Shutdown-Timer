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

## 🧠 Technical Challenges & Solutions

### 1. Countdown State Persistence

**Challenge:**

One of the main challenges was maintaining the countdown state when the application was closed and reopened. Normally, application variables are stored in memory, which means their values are lost once the application terminates.

**Solution:**

To solve this problem, I implemented a state persistence mechanism using JSON.

The application saves the timer state and relevant information to a `shutdown-state.json` file. When the application starts again, it reads the saved data and restores the previous timer session.

### 2. Accurate Countdown Restoration

**Challenge:**

Simply saving the remaining seconds would not be sufficient, because the application might remain closed for several minutes or hours.

**Solution:**

Instead of relying only on the previously saved countdown value, the application uses the stored shutdown target time to calculate the actual remaining time after reopening.

This ensures that the countdown remains accurate even while the application is not running.

### 3. User Interface State Management

**Challenge:**

Managing different application states while keeping the interface consistent and preventing conflicting user actions.

**Solution:**

Implemented UI state management to control the availability of timer settings and actions depending on whether the timer is idle or active.

---

**Key Concepts Applied:**
- State Persistence
- JSON Serialization & Deserialization
- Time-Based State Restoration
- Windows Forms UI State Management
- PowerShell Scripting

## 👨‍💻 Author

**Saif Eldien Mohamed**

---

*Built as a personal project to explore PowerShell automation, GUI development, and application state persistence.*
