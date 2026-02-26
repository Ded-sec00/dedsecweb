# DedsecWeb Android App

DedsecWeb is a Flutter-based Android application that provides a modern User Interface to fully manage a local web development environment (PHP built-in server + MariaDB + phpMyAdmin) running inside Termux.

## Prerequisites

1. **Install Termux:** You must install Termux (preferably from F-Droid). Do *not* install Termux from the Google Play Store as it is deprecated and won't work correctly.
2. **Enable External Apps in Termux:** For DedsecWeb to send commands to Termux, you absolutely must configure Termux properties:
   - Open Termux.
   - Run: `echo "allow-external-apps = true" >> ~/.termux/termux.properties`
   - Restart Termux (ensure it is force closed or explicitly exited).

## How to Use

### 1. Setup Environment
On the app's Dashboard, click **Setup**. The app will automatically run a script in Termux to:
- Update and install necessary packages (`php`, `mariadb`, `wget`, `unzip`, `net-tools`).
- Check and install the MariaDB root database securely.
- Create the default Web Root directory at `~/htdocs` (or your chosen directory from Settings).
- Download and configure phpMyAdmin seamlessly, storing random hashes.

### 2. Controls
From the Dashboard:
- Click **Start All** to spin up both MariaDB and the PHP server. The web server binds **only** to `127.0.0.1` making it safe from external local network scans.
- Alternatively, you can manage Database and PHP services separately (simulated in UI currently, but fully separated in internal command scripts).

### 3. Open your sites
- Within the dashboard, you have an in-app WebView for immediate viewing.
- Click **Open Site** or **Open phpMyAdmin** to jump natively into your preferred Android Browser.

## Customization

Visit the **Settings** tab to change:
- **Document Root Path:** (Default: `/data/data/com.termux/files/home/htdocs`). Safe to change as long as it's within Termux HOME.
- **Port Number:** Default is `8001`.
- **phpMyAdmin subfolder:** Change it from `phpmyadmin` to disguise it or avoid conflicts.
- **Theme:** App supports Light and Dark Material 3 modes instantly without restarting.

## Troubleshooting

- **Logs:** Visit the **Logs** tab in DedsecWeb to see the complete verbatim output of the commands run. E.g if MariaDB failed to start, the logs tab will explain why.

Enjoy portable development!
