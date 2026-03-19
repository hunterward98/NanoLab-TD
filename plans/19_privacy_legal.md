# 19 — Privacy Policy & Legal — IMPLEMENTED

## Why This Plan Exists
Both App Stores require a privacy policy, especially with Firebase Analytics and ad SDKs. The user requested help drafting this. An E-rated game means children may play, triggering COPPA considerations.

## Privacy Policy Requirements

### What Data We Collect
| Data Type | Source | Purpose |
|-----------|--------|---------|
| Gameplay analytics | Firebase Analytics | Level design refinement, difficulty tuning |
| Tower usage stats | Firebase Analytics | Balance decisions |
| Session length | Firebase Analytics | Engagement metrics |
| Crash reports | Firebase Crashlytics (optional) | Bug fixing |
| Device info | Firebase (automatic) | Platform optimization |
| Purchase history | Google Play / Steam | Restore purchases |
| Ad interaction | AdMob (free tier only) | Ad revenue |

### What We Do NOT Collect
- No personal information (name, email, phone)
- No location data
- No contacts or photos
- No user-generated content uploads
- No social media connections
- No account creation required

## Legal Requirements by Platform

### Google Play Store
- Privacy policy URL required in Play Console
- Data safety section must declare all data types
- If targeting children (E rating): must comply with Families Policy
- Ad SDK must be Google Play certified for families if targeting under-13

### Apple App Store
- Privacy nutrition labels required
- App Tracking Transparency (ATT) prompt required if using IDFA
- Firebase Analytics without IDFA: no ATT prompt needed
- Privacy policy URL required

### Steam
- Privacy policy recommended but not strictly required
- GDPR compliance needed for EU players
- No age-gating requirements from Steam itself

## COPPA Considerations
- E rating means children under 13 may play
- COPPA requires verifiable parental consent for collecting personal data from children under 13
- **Our approach**: Don't collect personal data at all → COPPA doesn't apply
- Firebase Analytics collects device-level data (not personal) → likely safe
- AdMob: Must use "child-directed" ad serving (no personalized ads for children)
- **Recommendation**: Set AdMob to "child-directed treatment" to be safe

## GDPR Compliance
- EU players have right to data access, deletion, portability
- Since we don't collect personal data: minimal exposure
- Firebase Analytics: can be configured to anonymize IP addresses
- **Recommendation**: Enable IP anonymization in Firebase, include GDPR section in privacy policy

## Privacy Policy Draft

```
NanoLab TD Privacy Policy
Last Updated: [DATE]

NanoLab TD ("the Game") is developed by [DEVELOPER NAME].

1. DATA WE COLLECT
We collect anonymous gameplay analytics to improve game balance and performance:
- Level completion data (which levels you play, star ratings)
- Tower and ability usage statistics
- Session duration and frequency
- Device type and operating system version
- Crash reports (if the game crashes)

We do NOT collect personal information such as your name, email, location, or contacts.

2. HOW WE USE DATA
Analytics data is used solely to:
- Balance game difficulty
- Fix bugs and crashes
- Improve game performance
- Understand which features players enjoy

3. ADVERTISING (Free Version Only)
The free version of NanoLab TD shows ads provided by [Google AdMob].
Ads are served in child-directed mode (no personalized advertising).
Purchasing the full game removes all ads permanently.

4. CHILDREN'S PRIVACY
NanoLab TD is rated E for Everyone. We do not knowingly collect personal
information from children under 13. Our analytics are anonymous and
device-level only.

5. DATA SHARING
We do not sell or share your data with third parties, except:
- Google (Firebase Analytics, AdMob) under their privacy policies
- Apple/Google/Valve for purchase verification

6. YOUR RIGHTS
You may disable analytics in the game's Settings menu.
For data deletion requests, contact: [EMAIL]

7. CHANGES
We may update this policy. Changes will be posted in-game and on [WEBSITE].

Contact: [EMAIL]
```

## Questions

1. **Developer entity**: Are you publishing as an individual or a company (LLC, etc.)? This affects the privacy policy, store listings, and tax obligations.
A: I am planning on forming an LLC.

2. **Contact email**: Do you have a public-facing email for privacy inquiries? A dedicated email like privacy@[domain].com is recommended.
A: No, let's add placeholders for now.

3. **Website**: Do you plan to have a website for the game? Privacy policies typically link to one. A simple GitHub Pages site works.
A: We can make one.

4. **COPPA compliance approach**: Should we set the entire app as "child-directed" (safest, limits ad revenue) or use age-gating (ask age on first launch, show personalized ads to 13+)?
A: Whatever improves ad revenue.

5. **Analytics opt-out**: You said "reduce friction" for consent. Should analytics be on by default with an opt-out in settings, or require explicit opt-in on first launch?
A: Explicit opt-in on launch.

6. **Crash reporting**: Should we add Firebase Crashlytics? It's free and automatically reports crashes with stack traces. Very helpful for debugging mobile issues.
A: Yes.
