# Jaguars iPad app: App Store checklist

Status: the app builds on GitHub (simulator) with no signing. Everything below that needs the
Apple Developer Program waits for JAE's membership to be approved.

## Already done in this repo
- iPad-only app, iPadOS 16+, all orientations, dark JAE neon look
- Native features beyond the website (Guideline 4.2): workout interval timer, daily water tracker,
  game-day fuel reminders (local notifications), college checklist by grade, offline Train & Fuel
  and School Advisory content, native Contact / Follow / Support screens, Share sheet
- App icon 1024x1024, no transparency
- Privacy manifest (PrivacyInfo.xcprivacy): no tracking, no data collected, UserDefaults reason CA92.1
- Export compliance: ITSAppUsesNonExemptEncryption = NO (standard HTTPS only)
- Screenshots: GitHub build makes 13-inch iPad screenshots (2064x2752) for each tab
- Draft privacy policy: ios/PRIVACY.md (kept with the app, not on the website; review it first)

## When the Apple Developer membership is approved
1. In Apple Developer > Identifiers, register the bundle ID `com.jaguarshq.teamhub.ipad`.
2. Put JAE's Team ID in `ios/project.yml` (DEVELOPMENT_TEAM).
3. In App Store Connect, create the app:
   - Name: Jaguars Academy Elite Inc. (26 characters, limit is 30)
   - Subtitle idea: Bronx youth basketball hub
   - Category: Sports (secondary: Education)
   - Age rating questionnaire: no objectionable content
   - Privacy policy URL: https://github.com/mizterkewl/jaguarshq.com/blob/main/ios/PRIVACY.md
   - Support URL: https://jaguarshq.com/#contact
   - App Privacy answers: "Data not collected" by the app itself; disclose the team app sign-in
     if reviewers or Apple ask (it is Anthropic's sign-in, not ours)
4. Add a demo sign-in for App Review in "App Review Information" so they can see the Team tab,
   or note that Train & Fuel, School Advisory and More work without signing in.
5. Archive and upload (Xcode > Product > Archive, or an App Store Connect API key in GitHub secrets
   so the GitHub build can upload to TestFlight).
6. Test on your iPad Air through TestFlight, then submit for review.

## Review risks to know about
- Guideline 4.2 (minimum functionality): the native tabs are there to clear this. If Apple still
  says it is too close to the website, add more native features (push notifications for game
  results, offline roster, native schedule).
- Donations: the app sends donations to jaguarshq.com in Safari instead of collecting money in the
  app. Collecting donations inside an iPhone/iPad app requires Apple's nonprofit approval.
- Team store: selling physical gear with outside payment is allowed.
- The Team tab loads the team app from claude.ai. Reviewers will see its sign-in screen.
