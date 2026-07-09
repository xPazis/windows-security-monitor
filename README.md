Windows Security Log Monitor & Automated Email Alerter

A native PowerShell security tool that monitors Windows Event Logs for unauthorized access attempts (brute-force attacks) and sends real-time automated email alerts directly to the administrator using native .NET SMTP capabilities.
Features

    100% Native & Self-Hosted: Zero third-party software dependencies. Uses the native Windows .NET Security Framework.

    Automated XML Parsing: Extracts critical threat data (TargetUserName, IpAddress, TimeCreated) from complex Windows Event ID 4625 (Failed Logon).

    Secure Credential Handling: Utilizes Windows Data Protection API (DPAPI) to encrypt and store sensitive SMTP credentials locally (SecureString), ensuring zero hardcoded secrets in the source code.

    Background Automation: Deploys via Windows Task Scheduler to run silently every 1 hour under the user's administrative context.

Installation & Setup
1. Clone the Repository

```bash
git clone https://github.com/YOUR-USERNAME/windows-security-monitor.git
cd windows-security-monitor
```

2. Generate an App Password

Since modern email providers (Gmail, Outlook) block standard passwords, generate a secure 16-character App Password from your Email Provider's Security settings.

3. Securely Encrypt Your Credentials Locally

Run the following command in PowerShell to save your password securely using Windows DPAPI. Never commit this file to GitHub.

```powershell
"YOUR_16_CHAR_APP_PASSWORD" | ConvertTo-SecureString -AsPlainText -Force | ConvertFrom-SecureString | Out-File "C:\Users\YOUR_WINDOWS_USER\Desktop\password.txt"
```

4. Configure the Script

Open Logging_Script.ps1 and modify the variables to match your environment:

```powershell
$SmtpServer = "smtp.gmail.com"
$From       = "your-email@gmail.com"
$To         = "your-email@gmail.com"
```

5. Automate with Task Scheduler

Run the provided PowerShell trigger commands as an Administrator to register the persistent background task using a secure ScheduledTaskPrincipal.

Security Disclaimer

The password.txt file is encrypted using the Windows Data Protection API (DPAPI). It can only be decrypted by the exact user account on the exact machine where it was generated. It is safe from external extraction but should always be included in your .gitignore file.

License

This project is licensed under the Creative Commons Attribution-NonCommercial 4.0 International (CC BY-NC 4.0) License. See the LICENSE file for details.