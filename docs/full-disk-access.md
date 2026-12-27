# Allow Full Disk Access

Disbar doesn't need Full Disk Access anymore—during setup, you can grant access to just the two macOS settings files it changes (Control Center's menu bar list and `com.apple.universalaccess.plist`). Full Disk Access remains available as an optional fallback if you can't select a file, and existing installations that already granted it continue to work. Disbar uses the access for nothing else, and the contents of these settings files stay on your Mac. Disbar connects to GitHub to check for and download updates.

These steps are for macOS 27.3 and later. You can also expand **Can't select a file? Use Full Disk Access instead** in Disbar's Allow Access setup step.

1. **Click Open Full Disk Access Settings… in Disbar, then click Full Disk Access** in Privacy & Security.

   <picture>
     <source media="(prefers-color-scheme: dark)" srcset="../Assets/full-disk-access/step1-dark.png">
     <img src="../Assets/full-disk-access/step1-light.png" alt="Full Disk Access in Privacy & Security" width="470">
   </picture>

2. **Click + below the list, choose Disbar, then click Add.** Disbar is in your Applications folder.

   <picture>
     <source media="(prefers-color-scheme: dark)" srcset="../Assets/full-disk-access/step2-dark.png">
     <img src="../Assets/full-disk-access/step2-light.png" alt="The + button, then Disbar and Add in the file picker" width="470">
   </picture>

3. **Click Bypass System Protections.** The sheet is titled *Choose Folders for "Disbar" to Access Instead of Full Disk Access*. System Settings' **Choose Folders** refuses these two protected locations, so use **Bypass System Protections** if you're setting up Full Disk Access.

   <picture>
     <source media="(prefers-color-scheme: dark)" srcset="../Assets/full-disk-access/step3-dark.png">
     <img src="../Assets/full-disk-access/step3-light.png" alt="The Bypass System Protections button" width="540">
   </picture>

4. **Click OK next to each item, then click Turn On Full Disk Access.** The sheet, titled *Your Mac will not be able to protect your data from "Disbar"*, lists everything Full Disk Access covers: reading and changing all your data, hidden and recently deleted photos, and website history. **Turn On Full Disk Access** becomes available once every item says OK.

   <picture>
     <source media="(prefers-color-scheme: dark)" srcset="../Assets/full-disk-access/step4-dark.png">
     <img src="../Assets/full-disk-access/step4-light.png" alt="An OK button and Turn On Full Disk Access" width="540">
   </picture>

5. **Enter your password and click Modify Settings.**

   <picture>
     <source media="(prefers-color-scheme: dark)" srcset="../Assets/full-disk-access/step5-dark.png">
     <img src="../Assets/full-disk-access/step5-light.png" alt="The password prompt with Modify Settings" width="255">
   </picture>

Disbar notices within a few seconds, shows **Allowed**, and comes back to the front. If macOS quits Disbar to apply the change, Disbar opens again on the same step.

## If Disbar still says it's waiting

- **Disbar is listed but still waiting:** select Disbar in the Full Disk Access list, click **−**, then add it again with steps 2 to 5.
- **You chose Choose Folders by mistake:** remove Disbar from **Privacy & Security › Files & Folders**, then add it to Full Disk Access with steps 2 to 5.
- **Still stuck:** [report an issue](https://github.com/stuible/disbar/issues/new) with your macOS version and where Disbar is installed.
