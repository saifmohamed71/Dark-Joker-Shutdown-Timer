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

Maintaining the countdown state when the application is closed and reopened. Application variables are stored in memory, meaning their values are lost when the application terminates.

**Solution:**

Implemented a state persistence mechanism using JSON to save the timer state and relevant information into a `shutdown-state.json` file.

When the application starts again, it reads the saved data and restores the previous timer session.

### 2. Countdown Display Calculation Bug

**Challenge:**

During testing, I discovered a discrepancy between the actual shutdown time and the countdown displayed in the GUI.

For example, selecting one hour correctly scheduled a 60-minute shutdown, but the interface displayed almost two hours.

**Root Cause:**

The issue was caused by converting `TimeSpan.TotalHours` directly to an integer using `[int]`.

PowerShell rounds the resulting value instead of simply truncating the decimal portion, causing the displayed hours to become incorrect.

**Solution:**

Replaced the `TotalHours` integer conversion with the `TimeSpan.Hours` component property.

This ensures that hours, minutes, and seconds are displayed correctly without unintended rounding.

### 3. Accurate Countdown Restoration

**Challenge:**

Saving only the remaining seconds would not account for the time elapsed while the application was closed.

**Solution:**

Used the stored shutdown deadline to recalculate the actual remaining time when the application restarts, ensuring accurate countdown restoration.

### 4. User Interface State Management

**Challenge:**

Managing different application states while keeping the interface consistent and preventing conflicting user actions.

**Solution:**

Implemented UI state management to control the availability of timer settings and actions depending on whether the timer is idle or active.

---

**Key Concepts Applied:**
- State Persistence
- JSON Serialization & Deserialization
- TimeSpan Calculations
- Numeric Type Conversion and Rounding
- Time-Based State Restoration
- Windows Forms UI State Management

## 👨‍💻 Author

**Saif Eldien Mohamed**

---

*Built as a personal project to explore PowerShell automation, GUI development, and application state persistence.*
