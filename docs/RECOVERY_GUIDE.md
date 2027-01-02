# Recovery Guide -- Protecting Your Business and Getting It Back

This guide is for the owner of an ErezAgent installation. It is written in plain language. It does not assume you know what a database or a bucket is.

**Before you rely on it, try it once.** Recovery has been tested end to end on Linux. The time a recovery takes depends on how much data you have, so the screen shows an estimate built from your own last restore test; run a restore test after you set up recovery and after any large change. If you use Windows, the web installer's recover screen, or a storage provider other than Cloudflare R2, do a recovery on a spare computer first. A review of the encryption by a cryptography specialist is planned. The Hebrew and Arabic text may read less naturally than the English; tell us what to improve.

---

## 1. What "protected" means

Your business lives on one computer. If that computer is stolen, burns, or its disk dies, everything on it goes: your customers, your missions, your documents, your settings, and the connections to your other tools. A copy kept on the same computer does not help, because it is lost too.

ErezAgent calls your business **protected** when all four of these are true:

1. You have a **recovery key**, and you confirmed that you saved it.
2. A copy of your business is kept **somewhere other than this computer** (a storage service or a drive that is not inside this computer).
3. That copy is **recent**.
4. A **restore test** of a recent copy has passed, which means the copy was really opened and checked, not only saved.

The Backup Center has a **Recovery** tab. It shows one of three statuses, with the first reason and the next step:

- **Protected** -- you could get your business back if this computer were lost.
- **At risk** -- you probably could, but something needs attention (the copy is old, the last test failed, the key is not confirmed).
- **Not protected** -- you could not get your business back today.

There is no percentage or score. Each check says what is known, what is not, and when it was last looked at. Since 5.3.0 the same status, the last off-device copy and the last restore test are also shown on the phone, under **More > Recovery**; every change is still made in the web app. A new installation shows **Not protected** until you finish the steps below.

The tab also shows how much work you would lose if the computer failed now. That is the time since the newest verified copy kept outside this computer. It shows an estimate of how long a recovery would take, built from your own last test, with the numbers it used. The two-hour figure you may see is a design target, not a promise.

## 2. The recovery key and the Recovery Sheet

The recovery key is a long code that opens your copies. **Only you hold it.** ErezAgent does not keep it and cannot reproduce it. Nobody, including the people who make ErezAgent, can open your copies without it.

- It is shown **once**, when you create it, together with a **Recovery Sheet** you can print.
- You confirm that you saved it by typing four characters of it that the page asks for.
- Keep the printed sheet **away from this computer**: a safe, a drawer at another address, or a password manager that is not stored only on this computer. Anyone who has the key and your copies can read your business.

**If you lose the recovery key, the copies made with it cannot be opened, by anyone, ever.** The product says this when you create the key, on the sheet, and in the alert shown while the key is unconfirmed. If the key is gone but this computer still works, use **Backup Center, Recovery, Recovery key, I lost my recovery key**. It asks for your password, an authenticator code if you use one, and that you type the words `I HAVE LOST MY RECOVERY KEY`. It creates a new key and shows it once, like the first time; print the new sheet and confirm the new key. The earlier copies are not deleted, but only the lost key opens them, so the tab lists them as sealed under a replaced key and does not count them as protection. As soon as you confirm the new key, a new copy is taken under it, and that is the first copy that protects you again. If the computer is gone as well as the key, nothing can be done: this is why the sheet must be kept away from the computer.

**The access key and secret key of the place where your copies are kept are not on the sheet, and you must keep them separately.** The sheet lists where the copies are (the address, the bucket, the folder inside it, the region, or the folder or drive), the folder `erezagent/<installation id>/` they sit in, and the date, but never an access key or secret key (see section 3). ErezAgent stores those keys encrypted on this computer and never shows them again. If the computer is gone, you will need them. If you lose them, your storage provider can issue new ones for the same bucket.

**Replacing the key on purpose (rotating it).** Use **Recovery key, Replace the key**. It needs your password, an authenticator code if you use one, and your **current** recovery key. It first takes a safety copy; if that fails, nothing changes. Then it shows you a new key once, like the first time. Replacing is **two steps**: the new key is only a candidate until you confirm it. Until then the tab says **"New key not confirmed yet - your current key still protects you"** and your current key keeps working, so closing the page or losing the connection loses nothing; the tab has a **Confirm the new key** button that asks you to type the whole new key. When you confirm it, the new key takes over and your existing copies switch to it where ErezAgent can reach them (any it cannot reach stay readable with the old key, so keep the old key too).

**Replacing the key does not make the old key useless.** The stored data is not encrypted again, so anyone who already has a copy of the old key **and** of your backup files can still read them. To cut that off, press **Re-seal** next to a copy in **Recovery, Recovery points** after you confirm the new key. Re-sealing needs the key that opens that copy; it encrypts the copy again under a fresh key and removes the old files where your storage allows deleting. If your storage does not allow deleting (an Object Lock bucket, a read-only folder), the old files stay and the result says so; re-sealing cannot reach them. A copy that a newer copy reuses files from is re-sealed after the newer one, and the tab tells you.

## 3. Setting up a destination

Open **Backup Center**, then the **Recovery** tab. Follow the checklist at the top. You need two things in place before the first copy: a **destination** and the **recovery key**.

Choose one of these destinations:

**A storage service that speaks S3** (many providers offer one: Amazon S3, Backblaze B2, Wasabi, MinIO and others; **Cloudflare R2 has its own choice, described below**). You choose Amazon S3 or Other S3-compatible storage, then enter the endpoint address (not needed for Amazon), the region, the bucket, an optional folder inside the bucket, and an access key and secret that can write, read and list. The address must start with `https`. Use a bucket that is only for ErezAgent. If your provider offers **Object Lock** (copies that cannot be deleted for a set time), turn it on: the tab then shows "deletion-resistant" once it has read the setting back from the provider. Without it, the tab says the copies are not protected against deletion.

**Cloudflare R2.** Choose **Cloudflare R2** as the provider. You give your Cloudflare **account ID**, the bucket's **jurisdiction** and the bucket name; ErezAgent works out the address itself (you never type it) and uses the region `auto`. Step by step in section 3.1 below.

**An external folder.** A second disk, a USB drive, or a network share that your computer has mounted. Before you start ErezAgent, put the folder's path in `.env` as `RECOVERY_EXTERNAL_PATH` (the installer asks for it). ErezAgent cannot tell whether the folder is on another device, so it asks you to declare that it is, and it shows your declaration, not a proof. A folder inside the same disk does not protect you from that disk failing.

**The backup folder on this computer** can still be used, but it is always labeled "same device" and it never counts as protection.

When you add a destination, ErezAgent tests it: it writes, reads, lists and (if allowed) deletes a small test object and tells you what the access key is allowed to do. If it cannot delete, your old copies are cleaned up by a rule in the bucket, and the tab says so.

### 3.1 Cloudflare R2, step by step

This section follows Cloudflare's own documentation (November 2026) and ErezAgent's tests against a stand-in that behaves as the documentation describes. The first time you press **Save and test** with your own Cloudflare bucket is the real check, and the tab shows you exactly what it found.

1. **Create the bucket.** In the Cloudflare dashboard open **R2** and create a bucket used only for ErezAgent. If your data must stay in the European Union (or in a FedRAMP region), choose that **jurisdiction** when you create the bucket; a bucket in a jurisdiction can be reached only through its own address, so make the same choice in ErezAgent. A bucket name is 3 to 63 lowercase letters, digits and hyphens.
2. **Find your account ID.** It is 32 letters and digits (0-9, a-f), shown in the Cloudflare dashboard on the R2 overview page.
3. **Create an API token.** In **R2, Manage API tokens, Create API token** choose the permission **Object Read & Write** and limit it to this one bucket. Do not use an Admin token; ErezAgent does not need one. Cloudflare then shows an **Access Key ID** and a **Secret Access Key**. **The secret is shown only once**: copy both now.
4. **Add the destination.** In **Backup Center, Recovery, Add a destination** choose the kind **S3-compatible storage**, the provider **Cloudflare R2**, then enter the account ID, the jurisdiction, the bucket, an optional folder inside the bucket, and the two keys. The page shows the address it worked out. Press **Save and test**. The keys are sent once, stored encrypted, and never shown again.
5. **Read the test.** It tells you whether ErezAgent can write, read, list and delete. A token that cannot delete is allowed: your old copies are then removed by a rule you set in Cloudflare (an object lifecycle rule), and the tab says so. Cloudflare R2 does not have the S3 "Object Lock" feature, so the tab never shows "Object Lock is not enabled" for it; it shows **Bucket lock on the test object** instead (lock seen, or no lock seen).
6. **Recommended: a bucket lock rule, with a duration.** Set a **bucket lock rule** in Cloudflare (in the dashboard, or with Wrangler or the Cloudflare API) on the whole prefix `erezagent/`, with a **duration equal to your retention period (for example 30 days), never indefinite**. *Why:* a stolen token or ransomware then cannot delete or overwrite your recovery points. An indefinite rule would stop ErezAgent from pruning old points, and the storage would grow without limit. *The cost:* see step 7. *You may skip it* if you run two live machines and rely on ErezAgent's fencing (section 9). ErezAgent cannot set or read this rule; it can only **observe** it: the test tries to delete its own test object and, if Cloudflare refuses because of a lock, the tab says "Lock seen on the test object (rule not read; its length is unknown)". That is all it knows: it does not know what the rule covers or how long it lasts, so it never says "deletion resistant" for R2, and the readiness check calls it "configured, not verified". Press **Test connection** again after you set the rule. If no lock is seen, the tab says so.
7. **Know what a lock also does.** A bucket lock stops existing objects from being **overwritten**, not only deleted. Two things in ErezAgent write over existing objects: the small record that detects a second live copy of your business (the EPOCH marker, section 9), and the re-sealing of old copies after you replace the recovery key. While a lock covers them, those two are refused (the tab says so); new recovery points are not affected, and a recovery on a new computer still finishes, but it cannot tell the old computer, so its report tells you to switch the old computer off. When the lock ends, what it held is removed by itself; until then the tab shows "Pruning old recovery points is waiting behind a bucket lock", which is not a fault. The test objects ErezAgent writes to check the connection also stay until the lock ends; they are tiny.
8. **Keep the two keys apart from the Recovery Sheet.** The sheet prints your Cloudflare account ID, the jurisdiction and the bucket, never the keys. To recover on a new computer you need the account ID, the jurisdiction, the bucket and folder, the two keys of the token (or a new token for the same bucket), and the recovery key.

## 4. The first copy and how often it is taken

After the key is confirmed, take the first **recovery point** ("Take a recovery point now"). A recovery point is a complete copy of your installation (database, documents, project files, assets, licenses, the install settings and an encrypted bundle of the secrets the application needs), encrypted on this computer **before** it leaves it. A copy only counts as protection when the copy kept outside the computer has been written and read back correctly. If it could not be, the job says "degraded" with the reason; it is never reported as complete. While the point is being taken, and while a restore test runs, a progress bar shows the step in progress and how many steps are done.

By default a new copy is taken every 6 hours (you can choose a shorter interval, never shorter than 1 hour). The unchanged parts (large document or project folders that did not change) are not uploaded again.

**Before a large upgrade, take a recovery point.** Some upgrades change stored data in a way that cannot be turned back by installing the older version again. The upgrade to v4.107.0 is one of them: it removes stored details of personal assistant requests and marks work that was in progress so that nothing is sent twice. Before you upgrade, open **Backup Center, Recovery**, choose **Take a recovery point now**, and wait for the copy to show as verified with its off-device copy. If you ever need the earlier version back, the way is to restore that recovery point, not to downgrade in place.

## 5. Testing that it works

A copy that was never opened is a hope, not a protection. Press **Test recovery now** and enter your recovery key. ErezAgent restores the newest copy into a scratch database that exists only for the test, checks the version, the tables, the tenant isolation, the saved secrets and a sample of files, and then deletes the scratch database. Your running business is not touched. The result shows each step, passed or failed or skipped, and how long it took.

**Where the test puts a readable copy.** Making a copy never writes your data unencrypted anywhere. The test is different: to replay the database it has to open it, so while the test runs a readable copy of the database exists in a folder called `.recovery-work` inside the backup folder of this computer, and it is deleted when the test ends. If that folder is captured by a backup or cloud-sync program that works on files, the readable copy can be captured with it. Keep the backup folder out of file-level backup, or put it on an encrypted disk.

**"This recovery point was not written by your installation".** Every copy is signed on this computer. A test, a restore or a recovery refuses a copy that is unsigned or whose signature does not belong to your installation or your key, and says exactly that. It then stops: it never quietly uses an older copy instead. Choose another copy. On the command line this stops with exit code 13. If you did not expect it, treat it as a sign that someone put a file into your storage.

A test also runs on a schedule, once a week. A scheduled test cannot use your key (you never gave it to the computer), so it checks what it can and **skips the rest, saying so**. If you want the computer to be able to run the whole test by itself, you can turn on the optional **verification key**. Understand the trade: with it, someone who gets hold of this computer can read your copies. It is off by default.

Run a test after every upgrade and after you change the key. Once a year, try the full recovery on a spare computer (section 7).

## 6. What to keep in your own records

Keep these together, **away from the computer that runs ErezAgent** (a safe, or a password manager that is not stored only on that computer):

1. **The recovery key**: the printed Recovery Sheet (section 2).
2. **The access details of your storage** (section 3): the address or account ID, the bucket, the folder inside it, and the **access key and secret key** of the place where the copies are kept. The Recovery Sheet says where the copies are, but never the keys.
3. **The password and the authenticator device of your owner account.** You sign in with them after a recovery.

Nothing else is needed. You do not need the old computer, its `.env` file, or any ErezAgent service.

## 7. Recovering on a new machine

You need two things from your own records (section 6): **where the copies are**, with the access keys of that storage, and **the recovery key**. You do not need the old computer, its `.env` file, or any ErezAgent service.

**Before you start:** a computer that can run ErezAgent (see the installation guide), Docker installed and running (on Windows the recovery sets it up for you), and free disk space for the copy you will download. If the old computer may still be running, switch it off first (section 9).

### Linux and macOS

1. Download the installer folder for your version (the folder that contains `install.sh`).
2. In a terminal in that folder, run `bash install.sh --recover`.
3. It checks the machine first (processor type, curl, free ports, memory, processor cores, free disk including the size of the images, and names already used by other containers), and Docker. On Linux it offers to install Docker (`--install-docker`, or `--yes` to accept). The checks that can be overridden have switches: `--skip-hardware-check`, `--skip-port-check` and `--force` (for the disk). A recovery needs the Docker project name `erezagent`: if data of this installation is found under another name, it stops and says why. Then it asks where the copies are. Choose S3-compatible (address, bucket, region, folder, access key and secret), **Cloudflare R2** (account ID, jurisdiction, bucket, folder, and the token's Access Key ID and Secret Access Key; the address is worked out for you) or a folder path.
4. It lists the copies it finds, newest first, with their date and version. It does not need your key for this.
5. Enter the recovery key. It checks the key against the copy before downloading anything large. A wrong key stops here and changes nothing.
6. Choose a copy (the newest readable one is the default) and see how much work would be lost.
7. It installs the version the copy was made with, downloads and verifies every part, builds the settings file from the encrypted bundle, restores the database **before** the application starts, restores the files, starts everything and checks it.
8. It writes `recovery-summary.txt` in the install folder. Open the application and sign in with your own account (the password from the old installation still works; the sign-in sessions are reset, so everyone signs in again).

The copy it downloaded is decrypted while it works, so the folder `.recover-work` holds readable data; the recovery removes it whenever it stops, unless you added `--keep-work` (it then says so in a warning). The certificate e-mail is asked for as a real address (the default is the owner e-mail of the copy; leave it blank to set it later); `admin@example.com` is never written. Times are shown in UTC.

**When a recovery ends with steps still to do.** A recovery that worked but has something left (for example a bucket credential that was not given for the final step) ends as **recovered, with steps still to do**. It lists each step with the command that finishes it and exits with code 2 (on the web installer the log shows `PARTIAL` before `DONE`), and it keeps its state so `--resume` finishes it. Code 0 means nothing is left.

If it stops, it says which step and what to do. Run it again with `--resume` and it continues. If you choose another copy when you resume, the copy it had downloaded is removed and downloaded again (this is refused once the settings or the database came from the first copy). Use `--yes` to skip confirmations and `--non-interactive` with the `EREZAGENT_RECOVER_*` variables for an unattended run (the variables are listed in the Deployment Guide).

### Windows

You do not install Docker yourself. On Windows ErezAgent runs inside WSL 2, in a Linux distribution of its own named ErezAgent with Docker Engine inside it, and the recovery prepares this for you, as a new installation does. Docker Desktop is not needed.

1. Download the release folder for your version and extract it to a folder on a drive of the computer (not a network share).
2. Open PowerShell **as administrator** in that folder (Windows PowerShell 5.1 or PowerShell 7) and run `.\install.ps1 -Recover`. The switches are `-SkipHardwareCheck`, `-SkipPortCheck`, `-Force`, `-KeepWork`, `-Resume`, `-Point <id>`, `-UseInstallerVersion` and `-ReplaceExistingVolumes`; `-DataLocation D:\ErezAgent` chooses the drive that holds ErezAgent's data (at least 60 GB free).
3. It checks the computer first and shows its plan: turning on WSL 2 if needed, creating the distribution and installing Docker Engine in it. If Windows must restart, sign in again with the same account and the recovery continues by itself in a new window.
4. Then follow the same steps as for Linux above, in the same window: the recovery runs inside the distribution. An external folder for the copies can be a folder on a drive of this computer, such as `E:\ErezAgent-copies`; a network path starting with `\\` cannot be used.
5. At the end ErezAgent is set to start with Windows and, unless you ran it with `-NoExpose`, can be reached from other devices on your network. In PowerShell as administrator, `& "$env:ProgramData\ErezAgent\bin\erezagent-host.ps1" status` shows that everything runs.

Before it recovers anything, the recovery asks you to accept the License Agreement, as a new installation does (type `yes`). For an unattended recovery add `--accept-eula --accepted-by "<name>"` on Linux or `-AcceptEula -AcceptedBy "<name>"` on Windows; without them it stops before changing anything.

For an unattended recovery set the same `EREZAGENT_RECOVER_*` variables as on Linux in the PowerShell window and add `-NonInteractive -Yes`; a folder given as a Windows path is used through WSL.

Try a recovery once on a spare Windows computer before you rely on it. If it stops, it tells you at which step; send that to support rather than guessing.

### The web installer

1. Start the web installer on the new computer and open it in the browser. On Windows it first prepares the computer (WSL 2 and ErezAgent's distribution, as for a new installation); then select **Open the installer**. It has three modes. Choose **Recover an existing environment**.
2. Enter the install folder, then where the copies are (S3-compatible, Cloudflare R2 or a folder). It lists the copies.
3. Choose a copy and enter your recovery key. Then it shows its progress step by step, as in the command line version, and ends with the summary.
4. If something stops, press retry: it continues. Steps still to do end the log with `PARTIAL: <what> -- to finish it: <how>` before `DONE`. After the start the installer repairs the ownership of the data folders and the backup folder, so a new recovery point can be taken. When it is done, you can delete its work folder (it holds the unencrypted copy while it works). The web screen takes the same overrides (skip the hardware check, skip the port check, force) and the certificate e-mail.

If the recover screen of the web installer does not work for you, the command line recovery does the same steps; tell us what you saw.

### After the recovery

- Open **Backup Center, Recovery, Recovery Report**. It lists the copy used, how much work was lost, the checks that passed, files that the database mentions but that are missing, the things you must decide (section 8), the connections that need to be authorized again, and the next three actions.
- Your company's address (domain), certificates, connections to other services (they may ask you to sign in again), and the link to the provider (you enroll again) are tied to the machine and are **not** restored as they were. The report lists them.
- If you replaced your recovery key after the copy you used was taken, the restored installation still names the older key. The recovery tells you at the end (the report and the installer output); use **I lost my recovery key** to give the installation a key you hold, then take a new copy.

- **Your license keeps working (v4.120.0).** The installation's identity is part of the recovery point, so a license that names this installation is accepted on the new machine too, with no step in the customer portal. A connected installation checks its license again at its next daily check (or at once with **Check now** under Settings > License and installation) and receives the current license. A license file is restored with the rest. If the license ended while the business was down, the installation starts in limited mode: reading, exports, backups and recovery work, and full use returns once the license is renewed.
- **License time is kept (5.2.0).** Restoring an older recovery point inside the app keeps the license time the installation had already reached, so the days that had passed on a license or a free trial are not given back. A free trial that had ended stays ended after a restore.
- **Telegram links end on purpose (v4.107.0).** The restored data describes the past, so a chat that was linked at the recovery point is not trusted again by itself. After a recovery or a restore every Telegram link is ended, and a chat that the administrator had set for the installation is no longer used. Each owner links their chat again: Settings, Assistant, **Connect Telegram**, then `/link` and the code in the chat and the six-digit number back in Settings. Until then the bot acts on nothing from that chat.
- **Browser profiles ask to sign in again (v4.107.0).** The saved sign-in of every browser profile is cleared, and a browser task that was waiting for approval on such a profile is not run. Each profile shows *Sign in again*; its owner chooses **I signed in again** and approves a sign-in task when they next need it. Saved secrets (passwords and codes) are kept.
- **Routines do not catch up (v4.107.0).** No routine runs while the installation is on hold. Runs that were due while the business was down or on hold are recorded once as missed and are not made up; the next run happens at its normal time. A run that was waiting for your approval at the recovery point is listed for your decision (section 8).
- **Model choices and comparisons (v4.111.0).** The record of which model answered a step, and the results used to prefer one model over another, are part of the recovery point, so they come back with the rest. Nothing is sent or changed because of them. While the installation is on hold, the daily search for new models and the check for an approved model comparison wait. After a restore, a comparison you approved that had not finished is held for your decision: the review list shows it as **Approved model comparison that had not finished**, with the amount already spent and the spending limit that is left. The old system may have run it after the recovery point, and your model provider's usage page shows whether it did. Choose **Let it run once the hold is released, within its remaining spending limit** to continue it (what was already checked is kept, and it stops before the limit), or **Do not run it** to close it without spending anything more. It does not run before you decide, and the hold cannot be released while this decision is open.
- **Your own mailbox, calendar and files.** If an entry under Connectors, Only me (or Settings, My own mailbox, calendar and files) says the connection needs to be reconnected, choose **Reconnect**.
- **Reading mail for financial documents starts again from the beginning of its window (v4.110.0).** If you allowed a mailbox under Executive Office, Personal Finances, it reads its reading window again after a recovery. Documents already kept are recognized, so nothing is stored twice; no request to a supplier is sent again by itself. A request that was waiting for your approval at the recovery point appears in the review list (section 8), and one whose result was not known is shown as such. If the mailbox card says it needs to be connected again, choose **Reconnect** in Settings, My mailbox, calendar and Drive.
- **Design Studio files, including avatar videos (v4.121.0).** A recovery point holds them with your other stored files; an avatar video can be up to 200 MB, and the Avatar video panel shows their total size. The installation settings and connection keys saved in the app are in the recovery point too; after recovering on another machine, review the saved addresses (the voice server and the local AI server) under Settings > Installation. Linked WhatsApp numbers are unlinked by a restore and are linked again in Settings.
- **Financial documents removed under the retention setting (v4.115.0).** A recovery point holds the database and the stored files together. If you recover to a point taken before some documents were removed, they come back with their files, and the next daily run removes them again as before; mail reading does not store them a second time. Holds you placed are part of the recovery point too.

### If an upgrade cannot be rolled back

An upgrade takes a recovery point first, and a failed upgrade rolls back by itself. If the previous version cannot start either, return to that recovery point on the same computer:

1. Make sure the recovery point is stored outside the installation (another disk or your bucket), because the next step removes the installation's own storage.
2. Stop and remove the installation: in its folder run `docker compose down -v`. On Windows remove ErezAgent from the computer instead, as the Deployment Guide describes in "Removing ErezAgent from a Windows computer".
3. Unpack the release into a **new, empty folder** with no `.env`.
4. In that folder run `bash install.sh --recover` (Windows: `.\install.ps1 -Recover` in PowerShell as administrator) and follow the steps above.

It needs only the location of the copies and your recovery key, and it refuses to run while the old installation and its data still exist, so nothing is mixed.

## 8. The hold and what to review

A restored business is **older than the real world**. Between the copy and the loss, the old system may have sent an e-mail, charged a card, or deployed something, and the restored system has no record of it. So after a restore or a recovery, the installation starts **on hold**: it sends nothing, charges nothing, publishes nothing and deploys nothing, whatever you or an agent ask, until you release the hold. You can still look around and ask questions.

The Recovery tab lists **review items**: each is one record that may already have had its effect, with a plain description and your choices. For example an approved e-mail that was waiting to be sent: *it was already sent, mark it done* / *it was not sent, send it now* / *cancel it*. A card that was due for its monthly charge: *it was already charged* / *charge it now* / *skip this month*. You decide each one, or decide a whole kind at once by typing the confirmation shown (for example `outreach_email 12`). Items that carry little harm if repeated (billing notifications) are released with a notice instead of a decision. Appointment reminders are a decision: the old system may already have reminded every customer who has a meeting in the next day, so you choose between *do not remind again* (the reminders now due are marked as sent) and *remind them again* (the reminder job sends them).

Approved work that the restore leaves unfinished is not announced again either: the notices that tell the person who approved an action that it failed or that its outcome is not known are not sent for records of the restore. Nothing is sent just because you released the hold. What you chose to do "now" happens when you choose it, and the few items you marked "once the hold is released" (for example resuming a launch) start when you release it; nothing else does. The hold cannot be released while a decision is open or while the protection between customers' data is not back in force; the screen tells you which. Three more things you may see:

- **Decision in progress.** If you chose to send or charge something and the attempt failed in a way that leaves it unknown whether it went through, the item stays marked *decision in progress*. Nothing is repeated by itself and the hold cannot be released until it is settled. Check the outside system (your mail provider, the card processor) first; you can decide again after 30 minutes.
- **A check that did not complete.** If ErezAgent could not finish looking for one kind of record in doubt, it says so and adds an item for that kind. Run the check again, or confirm that you looked for those records yourself. It never skips a kind silently.
- **An approval that was not applied.** An approval you had already given is not carried out while the hold is on. It is listed under *Approved but not applied* in the Approvals page, and you retry it after the hold is released.

**Releasing the hold takes a typed confirmation.** Releasing switches everything back on at once: e-mails and replies to customers, card charges and subscription billing, writes to your customers' calendars (which also e-mail the people invited), publishing and deployments, agents and their AI calls, and changes through your connected apps. So the release window lists those effects, tells you how many records in doubt are still waiting for a decision (the release is refused while any is), and asks you to type `RELEASE THE HOLD` exactly (capitals as written, in English in every language; extra spaces are forgiven, a tab or a look-alike letter from another alphabet is not) before it asks for your password and authenticator code. A wrong phrase changes nothing, counts as a wrong attempt, and five wrong attempts lock the window for a minute. If the release would be refused anyway (a record still waits for your decision, or another copy is live) you are told before your authenticator code is used. Taking the business back after a fence works the same way with `TAKE OVER THIS BUSINESS`. Nobody and nothing else can release the hold: not an agent, not the chat or voice assistant, not a connected tool.

**Calendar bookings made during the hold.** While the installation is on hold, a booking, a cancellation or a move of a meeting is saved, but your customer's calendar is not touched (writing to it also e-mails the attendees). The appointment says so (*Calendar: waiting*), and the Recovery tab counts these. After you release the hold:

- After a **restore, a database that went backwards, or a fence** (another copy of your business was live), a booking, move or cancellation may describe something that only the other version of the business had: the other copy may have moved the same meeting and created its own event. So nothing is written by itself. Each one appears in the Recovery tab as *Calendar write waiting for your decision*, and you choose *write it to the calendar now* or *leave the calendar as it is*. Until you choose, the appointment says *Calendar: needs your decision*.
- Only after a restore that was **refused before it changed anything** (ErezAgent lifts its own temporary hold) are the held-back writes made by themselves, once each: a new event for a booking, the old event removed for a cancellation, the event moved for a new time. Nothing is written twice, even if it runs again, and a cancel you make in the meantime wins. If the calendar refuses, the appointment says *Calendar: not updated* with the reason and it is tried again every few minutes; if the calendar keeps refusing (or refuses for good, for example because Google Calendar was disconnected), the retries stop and the write appears in the Recovery tab for your decision, with the reason.

**More kinds of records to decide (v4.107.0).** The Recovery tab now also lists these, each with the same check-first choices:

| What you see | Your choices |
|---|---|
| *Approved action that sends, publishes or writes outside, not finished* (an e-mail, a post, a change in a connected app, a Canva design or export, a skill that acts outside) | *It already happened: mark it done, send nothing* / *I checked: it did not happen, carry it out now* / *It did not happen: leave it for my approval or retry after the release* / *Cancel it* |
| *Scheduled report that may not have been sent* (a report waiting or being sent when the copy was taken) | *Do not send it* / *Send it at the schedule's next run, once you resume the schedule* |
| *Customer document request or reminder that was being sent or held* | *It was already sent: mark it sent* / *I checked: it did not arrive, send it now* / *Do not send it* |
| *Refund that was waiting for approval, approved or being sent to the payment provider* | *The provider shows the refund: mark it succeeded* / *The provider shows no refund: leave it for my approval, or for a retry I confirm after the release* / *Do not refund it: cancel* |
| *People you had erased, found again in the restored data* | Acknowledge (see below) |
| *WhatsApp notices that may not have been sent* (v4.121.0; a notice to your own number that was being sent or held for your quiet hours) | *Do not send it: close this notice* / *Send it after the hold is released, if it is still waiting* |
| *Approved avatar video that had not been made* (v4.121.0) | *Look for it at HeyGen after the hold is released and keep it if it was made* (it is never sent a second time) / *Cancel it* |
| *Approved time correction that was not signed* (5.2.0; only on the installation that signs licenses) | *Sign it now: make the time correction for this installation* (it is signed once) / *Do not sign it: close the request* |

**Your business data after a restore (v4.117.0).** Every schedule of dashboards, metrics and reports is paused and every data source asks to be checked again before ErezAgent connects to your database, so nothing is refreshed or sent by itself. Open Data sources, test each source and approve it again where asked, then resume the schedules. The kept results are emptied and rebuilt on the next run; the history of metric values is kept.

For a refund, look in your payment provider's own dashboard first; ErezAgent never sends a refund again without your confirmation. A routine run that was waiting when the copy was taken is listed with the queued workflow runs: cancel it, or ask for it again after the release, which asks for your approval again.

**The hold and the emergency stop both hold back what you approved (v4.107.0).** While the installation is on hold, or while the emergency stop is on, nothing that reaches outside is carried out: not a new request, not something you approved a moment before, and not something approved from Telegram, the phone, a routine or an outside tool. Nothing is queued to go out later by itself either. What you approved stays listed (*Approved but not applied* on the Approvals page, or as a record to decide here) and you carry it out yourself after the release. A running browser task is stopped at once, reminders and notices wait and arrive afterwards as one message, and Telegram messages sent to the bot during the hold are answered after it. Alerts about the recovery itself still reach you.

**Old approvals are not carried out by themselves (v4.115.1).** A restored business can hold approvals that are weeks old. An approved cloud operation is taken up only if it was approved within the last 7 days; an older one is not run but cancelled, and you get a notice to request it again if it is still needed. When you choose in the Recovery tab to carry out an approved cloud operation once the hold is released, it is taken up, and the 7 days count from your choice. In the same way, an outreach e-mail approved more than 7 days ago is not sent by itself: it is listed under **Not sent** in Approvals, and you send it with **Send** if it is still wanted.

**A Board review or a plan that was in progress (v4.116.1).** Board reviews, plan generation and goal breakdown run in the background. One that was running when the recovery point was taken, or when the machine stopped, is not continued by itself. A goal brief that still says **The Board is reviewing** can be sent to the Board again after 20 minutes; for a plan or a Board discussion, check its page first and ask for it again if the result is not there.

**People you had erased.** If you erased a person's data (Data Policy, *erase a contact*) after the recovery point was taken, the restored data still holds them. ErezAgent remembers every erase without keeping the address itself (only a one-way fingerprint) and erases those people again during the restore, before anyone can open the restored data. The Recovery tab then shows *People you had erased, found again in the restored data*: acknowledge it, and check any outside system the restored data may have reached since the point (for example a mailing list that was synchronized). This also works when you recover on a **new machine** from an older copy: every erase is also kept, sealed with your recovery key, next to your recovery points, and the recovery reads it with your key. If a person you erased later came back to you as a customer (newer records), those newer records are kept and only the records from before the erase are erased again; the Recovery tab tells you so. If the recovery says some erasure records could not be checked, erase those people again after the recovery.

The same hold applies when ErezAgent finds that its database went backwards (a copied or restored disk) or when it finds that **another copy of your business was recovered somewhere else** (see section 9).

If your computer restarts or a service crashes, work that was in progress is not repeated automatically. It is moved to a safe state and listed under **Interrupted work** with Resume and Cancel.

**Interrupted work, in more detail (v4.107.0).** The list also shows work whose result an outside service never confirmed, not only work a restart interrupted. For each one, check the outside system first:

- **A run with an unknown outcome**: choose Resume only after you confirmed it did not happen; you are asked to confirm, and the run checks its conditions and safety gates again before it acts. A run that moves money is recorded as you found it and is not resumed from here.
- **A workflow or routine run** continues after the steps that already finished. If the routine was changed in the meantime, nothing resumes; ask for a new run, which asks for approval again.
- **A support reply** is never sent again from this list. Open the case and send a reply from there if the customer did not receive one.
- **A document request** is sent again only after you confirm that the customer did not receive it.
- **A refund** retry asks you to confirm that the provider shows no refund.
- **A browser task** that may have acted is shown as *may or may not have finished*; check the site, record what happened, then ask for a new task if needed.

## 9. Two copies of the same business

If the old computer is still running when you recover on a new one, you have two copies that could both send e-mail and take payments. To limit this, each recovery marks the storage with a newer number. The old copy sees it, **fences itself** (stops sending and stops writing new copies), and shows an alert. This works only if the old computer can reach the storage, and it is best effort. **The only complete protection is to switch the old computer off.** The Recovery Report tells you to do so. To make the old copy the live one again, you need your password, an authenticator code, and to type the phrase the screen asks for.

Both copies would also present the same license. The vendor sees two live copies of one installation in its records; nothing is blocked automatically. Switch the old computer off. Do not use **Deactivate this installation** on the old copy: both copies are the same installation, so it would disconnect the recovered one too.

## 10. Restoring on the same machine (going back in time)

To go back to an earlier copy on the computer you have, use **Backup Center, Recovery, Restore from this point**. The wizard shows exactly what would change: the records per area and per customer account, the users that would disappear, the files that would be replaced and how much time would be lost. It asks for your password and an authenticator code, and then asks for an approval in the Approvals page that is pinned to that exact copy. No agent, chat command or phone app can do this for you. A copy of the current state is taken first; if that fails, nothing is changed. The restored database is built next to the live one, checked, and then swapped in; the previous one is kept aside for 14 days. The restore runs in the background and the page follows it. The hold applies afterwards, as in section 8. The wizard also warns you when the storage looks like it has lost newer copies than this installation last stored (the newest copy it recorded is missing, was replaced, or is newer than the one you chose); nothing is refused on that evidence, you decide.

## 11. What is NOT protected

- **Anything done after the newest verified copy.** The potential data loss shown on the tab is that gap. There is no recovery to a time between two copies.
- **Anything encrypted with a recovery key that is lost.**
- **Some data of your customers' deployed projects.** The data a deployed project of your own workspace keeps in its named Docker volumes (for example the database of a website that ErezAgent built and deployed for a customer) **is** in the copy, unless you excluded the volume, it is bigger than a limit you can raise, or its copy failed. A project with a database is paused for a moment while its volumes are copied (up to the pause limit you set); the copy of one that was running is "crash-consistent", which is as good as the database's own recovery after a power cut, and is **not** a database export. **Not** in the copy: a project of another workspace, data inside a database container that has no volume, unnamed volumes, data on this computer outside Docker volumes, and a volume that was deleted before the copy was taken. The Recovery tab (Recovery points page), the Recovery Sheet, the Recovery Report and **Technical details** say, for each deployed project and volume, whether it is protected by the last recovery point (and when, and how it was copied), excluded by you, or not protected and why. You set the limits, the pause and the exclusions on the Recovery points page. Keep data you cannot afford to lose in a managed database, or export it regularly, as well.

**Putting project data back.** When you recover (on a new computer, or a restore in place) the data of each project volume goes back into a volume of the same name, but **no project is started**: you start each one yourself. A volume is written only if it does not exist or is empty. If a volume already holds data on this computer it is left as it is and listed under *records to review* (you may choose to replace it when you request an in-place restore, or with `--replace-existing-volumes` / `-ReplaceExistingVolumes` / the checkbox in the web installer). A volume that could not be restored also becomes a record to review, and that project stays stopped. So does a volume the recovery point does not hold at all (you excluded it, it was over a limit, its copy failed, or it was created after the point was taken): that project would start on an empty store, so it is listed too. When you choose to replace volumes in an in-place restore, ErezAgent replaces only a volume whose current data is in the recovery point it takes just before the restore; any other volume is left as it is and listed, because replacing it could not be undone. A replacement is checked in a temporary volume first and the volume in use is only emptied once the data is verified; Docker cannot swap two volumes, so if the very last step fails the checked data is kept in a Docker volume whose name the report gives. A restore that was stopped half-way (the computer was switched off, for example) leaves a volume marked as incomplete: ErezAgent says so, does not use it as data and does not put it into a recovery point; restore again with the replace choice. If the recovery step for project data fails, or its records to review cannot be made, the installer prints a loud warning and its summary says "NOT CONFIRMED": do not start any deployed project until you have looked at its data in the Recovery Report, then run the recovery again with `--resume` (`-Resume` on Windows).
- **Models you downloaded for a local AI**, the web certificates (they are re-issued), monitoring history, and the queue contents (the queue is rebuilt).
- **A per-customer, per-business or per-project restore.** Recovery restores the whole installation. A single customer's data cannot be restored on its own into a running installation.

### Protecting what the copy does not hold

ErezAgent gets back the files and Docker volumes of your own projects where the copy holds them (section 11). A project you deploy is a real application with its own data, though, and its protection is partly your decision. To close the gap:

1. **Read the list.** The Recovery tab (Recovery points page) names, for each project, the volumes that were copied and, for every one that was not, the reason: excluded, over the size limit, a project of another workspace, an unnamed volume, or data that lives inside a container. Look at it after the first copy and again after you deploy a new project.
2. **Give the project's data a named volume.** In the project's compose file, data that matters belongs in a volume with a name (`volumes:` at the top level of the file). An unnamed volume, or a folder inside the container, is not reachable by the copy and is lost with the container.
3. **Have a database export made on a schedule.** The copy of a running database's files is crash-consistent: good enough for the database to start again, but not an export. For a project with a database, add a scheduled dump (for example `pg_dump` or `mysqldump`) that writes to storage outside this computer, or use the backups your database provider keeps if the project uses a managed database. A dump is the form you can restore on any machine and check.
4. **Raise a limit or remove an exclusion** in the Recovery tab when a volume that should be in the copy was skipped for size or because you excluded it. A project that is paused while its volumes are copied is paused only for the pause limit you set.
5. **Protect the projects of another workspace yourself.** They are never in your copy, by design, because a customer's workspace data does not travel inside the owner's recovery point. The owner of that workspace needs the same steps.
6. **Try the restore.** Restore the dump, or a recovered volume, into a spare environment and start the project. ErezAgent puts the volumes back but never starts a project: you start each one and check that it works.

What this guide cannot protect you from, for any project, is the application's own mistakes: a bad deployment, a user who deleted records, or a provider outage at the service the project depends on. Those are covered by the project's own backups and by keeping a known-good version of it.

## 12. Questions you may have

**Does ErezAgent ever see my recovery key or my copies?** No. The copies are encrypted on your computer. The people who make ErezAgent do not run a service that holds your data, and no service of theirs is needed to recover.

**Can I ask the assistant if I am protected?** Yes: "Is my business backed up?" (also in Hebrew and Arabic) answers with the status, the first reason, how much work you would lose and what to do next. It cannot take a copy, restore or release a hold; those are done in the Backup Center only.

**The Recovery tab says the application is not allowed to write to its backup folder. What do I do?** On a Linux computer the folder that holds your copies (`./backups` unless you chose another place) must belong to the account the application runs as. The installer, the upgrade and the recovery do this for you, so the first thing to try is to upgrade to the current version, or to run the upgrade script again: `bash upgrade.sh <your version>`. The installer only takes over the folder it made itself (`./backups`). If you chose another folder that already holds your own files, or the folder is on a share that does not let the installer change its owner, the installer changes nothing and prints the exact command instead; it is one of `sudo chown 100:101 <your folder>` or `sudo setfacl -m u:100:rwx <your folder>`. Nothing inside the folder is changed or needs to be. On Windows and macOS this message does not appear in normal use. When it appears, no copy was taken: take one again after the fix and check that the Recovery tab turns Protected.

**What does "degraded" mean?** The copy was made, but the part kept outside the computer failed (or a file it should hold could not be read). It does not count as protection. The tab says why. "Completed" means the copy kept outside the computer was written and read back.

**Why was my storage address refused?** The address of your storage must be a public one. An address that points inside your own network, to this computer or to the cloud provider's internal services is refused, so that a setting cannot be used to reach them. A storage that uses a private certificate authority is reached on a new machine by giving the installer a certificate file (`EREZAGENT_RECOVER_CA_BUNDLE`).

**Why do some numbers (customer numbers, invoice or billing event numbers) jump after a recovery?** A number given to a customer or an outside system must never be given twice. After a recovery, ErezAgent does not know what the old system issued after the copy, so it continues far above it (about a million for event numbers, a small step for the fixed-width customer numbers and product codes). The Recovery Report lists each jump.

**Does the copy of my installation settings hold my passwords?** No. The saved copy of your `docker-compose.override.yml` keeps the structure and replaces every value in its `environment:` blocks with `<redacted>`; your `.env` is never copied into it (the secrets travel only in the encrypted bundle of a recovery point).

**What happens when I upgrade?** The upgrade takes a copy first and stops if it cannot. When no recovery key is set up yet, that copy is a local backup; on an installation with more than one workspace it is a copy of the database in your backup folder, and the upgrade prints the file name and the exact steps to restore it. Those steps create the database again before they restore the copy, so the data comes back exactly as it was when the copy was taken, and a later upgrade runs normally. You can decline that (`--skip-recovery-point`, or `-SkipRecoveryPoint` on Windows), but then you have nothing to go back to.

**Does a recovery need the license server?** No. A recovery needs only the location of your copies and your recovery key. The license comes back with the copy; a connected installation checks it with the license server afterwards, as it does every day, and a site without internet keeps using its license file.

**I am a company, not a single owner. Who can do this?** Only the owner of the main workspace of the installation. Owners of other workspaces on the same installation see a notice that recovery is managed by the installation owner.

**Is this certified?** No. Nothing here claims compliance with a standard. The design follows well-known practices (encrypted copies, a copy away from the computer, tested restores). The cryptography and key handling have not yet been reviewed by an independent, qualified cryptographer; until they are, treat the protection as strong practice and not as a certified guarantee.
