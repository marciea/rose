---
authors: 
  - marciea
date: 2026-12-16

---

# Basic Windows Telemetry
<!-- more -->

## Environment

**Host**: `virt-home-clt-win-01`

**OS**: Windows 11 Pro (10.0.26300 N/A Build 26300)

## Enable process-creation auditing on the Windows VM

On virt-home-clt-win-11-01, in order to view process creation on a standalone machine

This will create event ID 4688 to help track user activity and understand generally how the device is being used.

**Environment:** virt-home-clt-win-11-01 - Windows 11 pro (10.0.26300 N/A Build 26300),  after snapshot of "pre-telemetry".

**Steps:**
1. `secpol.msc` -> Advanced Audit Policy Configuration -> System Audit Policies – Local Group Policy Object -> Detailed Tracking -> Audit Process Creation -> Success and Failure 

**Result / evidence:**
```xml
- <Event xmlns="http://schemas.microsoft.com/win/2004/08/events/event">
- <System>
  <Provider Name="Microsoft-Windows-Security-Auditing" Guid="{54849625-5478-4994-a5ba-3e3b0328c30d}" /> 
  <EventID>4688</EventID> 
  <Version>2</Version> 
  <Level>0</Level> 
  <Task>13312</Task> 
  <Opcode>0</Opcode> 
  <Keywords>0x8020000000000000</Keywords> 
  <TimeCreated SystemTime="2026-11-24T17:59:44.2831955Z" /> 
  <EventRecordID>81138</EventRecordID> 
  <Correlation /> 
  <Execution ProcessID="4" ThreadID="404" /> 
  <Channel>Security</Channel> 
  <Computer>virt-home-clt-win-01</Computer> 
  <Security /> 
  </System>
- <EventData>
  <Data Name="SubjectUserSid">S-1-5-21-1804324170-2255077997-3668351920-1000</Data> 
  <Data Name="SubjectUserName">Admin</Data> 
  <Data Name="SubjectDomainName">VIRT-HOME-CLT-W</Data> 
  <Data Name="SubjectLogonId">0x1cd13</Data> 
  <Data Name="NewProcessId">0x10d0</Data> 
  <Data Name="NewProcessName">C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe</Data> 
  <Data Name="TokenElevationType">%%1938</Data> 
  <Data Name="ProcessId">0x141c</Data> 
  <Data Name="CommandLine" /> 
  <Data Name="TargetUserSid">S-1-0-0</Data> 
  <Data Name="TargetUserName">-</Data> 
  <Data Name="TargetDomainName">-</Data> 
  <Data Name="TargetLogonId">0x0</Data> 
  <Data Name="ParentProcessName">C:\Windows\explorer.exe</Data> 
  <Data Name="MandatoryLabel">S-1-16-8192</Data> 
  </EventData>
  </Event>
```

**Problems and fixes:** None

---

## Include command line in EID 4688

Add more visibility into the 4688 event ID, by enabling the auditing of command line processes in the local group policy.

**Environment:** virt-home-clt-win-11-01 - Windows 11 pro (10.0.26300 N/A Build 26300),  after enabling process creation prior

**Steps:**
`gpedit.msc` -> Computer Configuration -> Administrative Templates -> System -> **Audit Process Creation** -> **Include command line in process creation events** -> Enabled.


**Result / evidence:**
```xml
- <Event xmlns="http://schemas.microsoft.com/win/2004/08/events/event">
- <System>
  <Provider Name="Microsoft-Windows-Security-Auditing" Guid="{54849625-5478-4994-a5ba-3e3b0328c30d}" /> 
  <EventID>4688</EventID> 
  <Version>2</Version> 
  <Level>0</Level> 
  <Task>13312</Task> 
  <Opcode>0</Opcode> 
  <Keywords>0x8020000000000000</Keywords> 
  <TimeCreated SystemTime="2026-11-25T19:25:58.2593922Z" /> 
  <EventRecordID>84168</EventRecordID> 
  <Correlation /> 
  <Execution ProcessID="4" ThreadID="144" /> 
  <Channel>Security</Channel> 
  <Computer>virt-home-clt-win-01</Computer> 
  <Security /> 
  </System>
- <EventData>
  <Data Name="SubjectUserSid">S-1-5-21-1804324170-2255077997-3668351920-1000</Data> 
  <Data Name="SubjectUserName">Admin</Data> 
  <Data Name="SubjectDomainName">VIRT-HOME-CLT-W</Data> 
  <Data Name="SubjectLogonId">0x18c3c</Data> 
  <Data Name="NewProcessId">0x23e8</Data> 
  <Data Name="NewProcessName">C:\Windows\System32\whoami.exe</Data> 
  <Data Name="TokenElevationType">%%1938</Data> 
  <Data Name="ProcessId">0x59c</Data> 
  <Data Name="CommandLine">"C:\WINDOWS\system32\whoami.exe"</Data> 
  <Data Name="TargetUserSid">S-1-0-0</Data> 
  <Data Name="TargetUserName">-</Data> 
  <Data Name="TargetDomainName">-</Data> 
  <Data Name="TargetLogonId">0x0</Data> 
  <Data Name="ParentProcessName">C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe</Data> 
  <Data Name="MandatoryLabel">S-1-16-8192</Data> 
  </EventData>
  </Event>
```

Without command line visibility we were only able to see if someone were to launch powershell, this can be for any number of reasons (accidental even) , it also does not let us understand what they did whilst the application was open. 

---
## Make the advanced policy win

This stops the older category-level settings from quietly overriding the subcategory settings you choose.

**Environment:** virt-home-clt-win 11-01 - Windows 11 pro (10.0.26300 N/A Build 26300),  after snapshot of "pre-telemetry"

**Steps:**
`secpol.msc` -> Local Policies -> Security Options -> **Audit: Force audit policy subcategory settings (Windows Vista or later) to override audit policy category settings** -> Enabled.

---
##  Other important subcategories

 Establish endpoint telemetry on the Windows 11 host by enabling advanced audit subcategories for authentication, account and group changes, service and scheduled task creation, share access, and audit policy tampering to provide visibility into lateral movement, persistence, privilege escalation, and defense evasion. With this, the security log also gets an increase in allocated maximum storage as to not overfill and overwrite data.

**Environment:** virt-home-clt-win-11-01 - Windows 11 pro (10.0.26300 N/A Build 26300),  after snapshot of "pre-telemetry"

**Steps:**
Open **`secpol.msc`** -> expand **Advanced Audit Policy Configuration** -> expand **System Audit Policies - Local Group Policy Object**, then configure each folder below:

1. **Account Logon**
    - **Audit Credential Validation:** `Success` and `Failure`

2. **Account Management**
    - **Audit Security Group Management:** `Success` and `Failure`
    - **Audit User Account Management:** `Success` and `Failure`
3. **Detailed Tracking**
    - **Audit Process Creation:** `Success` and `Failure`
4. **Logon/Logoff**
    - **Audit Logoff:** `Success`
    - **Audit Logon:** `Success` and `Failure`
    - **Audit Special Logon:** `Success` and `Failure`
5. **Object Access**
    - **Audit Other Object Access Events:** `Success` and `Failure`
6. **Policy Change**
    - **Audit Audit Policy Change:** `Success`
7. **System**
    - **Audit Security System Extension:** `Success`

Event Viewer  ->  Security -> Properties, set Maximum log size (KB), then select `Overwrite events as needed`

## Initialize sysmon with SwiftOnSecurity's config

 l am enabling Sysmon to capture activity that standard Windows logs miss, such as process creation, network connections, and file changes. Because a default sysmon install generates so much background noise, I am using SwiftOnSecurity's configuration as a baseline to suppress routine Windows activity. 

**Prediction:** I expect, like my other activities thus far, to increase the breathe of visibility on this host. 

**Steps**:
1.  Download Sysmon from Microsoft Sysinternals (`learn.microsoft.com/sysinternals/downloads/sysmon`) and unzip.
2. Download SwiftOnSecurity's `sysmonconfig-export.xml` from GitHub using the **Raw** button. 
```powershell
Invoke-WebRequest URL-GOES-HERE -OutFile PATH-TO-DOWNLOAD\sysmonconfig-export.xml
```
1. Install:
```powershell
.\Sysmon64.exe -accepteula -i sysmonconfig-export.xml
```


SwiftOnSecurity's Sysmon config file: 
In the config, Sysmon logs all launched process **unless** they match a specific exclusion rule, these exclusions are customized to be as specific as possible to prevent malware from hiding by masquerading as legitimate Windows programs or file paths. 

In the same conservative notion, their network connections section specifically talks about how their logging is limited to only extremely high-signal events.

As a side note they also specify that the `DestinationHostname` sysmon uses, uses an API which will often not have any info or may use a CDN so its not reliable for filtering. 

**NTP**:  From a privileged shell:
```powershell
tzutil /s "UTC"
w32tm /config /manualpeerlist:"<OPNsense LAB IP>" /syncfromflags:manual /update

w32tm /resync
```

## Disabling protections

Some protections need to be disabled in order to use less novel/basic attacks (like using meterpreter) and not be protected by Windows Defender so we may detect and take a look at alerts, this is the same reason we also disable protections from the Elastic Defend integration.

### First

Windows Security -> Virus and Threat Protection -> Turn off "Tamper protection"

### Second

Terminal -> `gpedit.msc` -> Administrative Templates -> Windows Components -> Microsoft Defender Antivirus -> Enable "Turn off Microsoft Defender Antivirus"

### Third
Administrative Templates -> Windows Components -> Microsoft Defender Antivirus -> Real-time protection -> Enable "Turn off real-time protection" -> Enable "Turn on behavior monitoring"


